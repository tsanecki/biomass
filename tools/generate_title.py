#!/usr/bin/env python3
"""Convert the monochrome title PNG to an ANTIC mode F bitmap and display list."""

import struct
import zlib
from pathlib import Path

from generate_level import SIGNATURE, paeth


ROOT = Path(__file__).resolve().parents[1]
PNG = ROOT / "art" / "Title.png"
ALIEN_MASK = ROOT / "art" / "TitleAlienMask.png"
ASM = ROOT / "build" / "title.asm"
SCREEN_WIDTH = 320
SCREEN_HEIGHT = 192
MENU_GAP = 10
MENU_HEIGHT = 16
TITLE_MAX_HEIGHT = SCREEN_HEIGHT - MENU_GAP - MENU_HEIGHT
ROW_BYTES = SCREEN_WIDTH // 8
ROWS_PER_BANK = 0x1000 // ROW_BYTES
TITLE_IMAGE_TOP = 40
ALIEN_MASK_X = (SCREEN_WIDTH - 100) // 2 + 2
ALIEN_MASK_Y = TITLE_IMAGE_TOP + 38
PMG_PLAYER_POSITIONS = (112, 120, 128, 136)
PMG_PLAYER_WIDTH = 2


def read_monochrome_bitmap(path):
    data = path.read_bytes()
    if not data.startswith(SIGNATURE):
        raise ValueError(f"{path}: invalid PNG signature")
    offset = len(SIGNATURE)
    compressed = bytearray()
    width = height = 0
    while offset < len(data):
        size, kind = struct.unpack_from(">I4s", data, offset)
        payload = data[offset + 8 : offset + 8 + size]
        offset += size + 12
        if kind == b"IHDR":
            width, height, depth, color, compression, filtering, interlace = struct.unpack(
                ">IIBBBBB", payload
            )
            if (depth, color, compression, filtering, interlace) != (1, 0, 0, 0, 0):
                raise ValueError(f"{path}: expected a non-interlaced 1-bit grayscale PNG")
            if not (1 <= width and 1 <= height):
                raise ValueError(f"{path}: image must have non-zero dimensions")
        elif kind == b"IDAT":
            compressed.extend(payload)
        elif kind == b"IEND":
            break
    row_bytes = (width + 7) // 8
    scanlines = zlib.decompress(compressed)
    if len(scanlines) != height * (row_bytes + 1):
        raise ValueError(f"{path}: incorrect PNG scanline size")

    previous = bytearray(row_bytes)
    rows = []
    for offset in range(0, len(scanlines), row_bytes + 1):
        filter_kind = scanlines[offset]
        row = bytearray(scanlines[offset + 1 : offset + 1 + row_bytes])
        for i, value in enumerate(row):
            left = row[i - 1] if i else 0
            up = previous[i]
            upper_left = previous[i - 1] if i else 0
            if filter_kind == 0:
                predictor = 0
            elif filter_kind == 1:
                predictor = left
            elif filter_kind == 2:
                predictor = up
            elif filter_kind == 3:
                predictor = (left + up) // 2
            elif filter_kind == 4:
                predictor = paeth(left, up, upper_left)
            else:
                raise ValueError(f"{path}: unsupported PNG filter {filter_kind}")
            row[i] = (value + predictor) & 0xFF
        previous = row
        rows.append(row)
    return width, rows


def read_monochrome_png(path):
    width, rows = read_monochrome_bitmap(path)
    if width > SCREEN_WIDTH or len(rows) > TITLE_MAX_HEIGHT:
        raise ValueError(f"{path}: image must fit in {SCREEN_WIDTH}x{TITLE_MAX_HEIGHT} above the menu")
    right_margin = (SCREEN_WIDTH - width + 1) // 2
    screen_rows = []
    for row in rows:
        pixels = int.from_bytes(row, "big") >> (len(row) * 8 - width)
        screen_rows.append((pixels << right_margin).to_bytes(ROW_BYTES, "big"))
    return width, screen_rows


def rle_encode(data):
    """Encode zero runs and non-zero literal runs as skip/count/data records."""
    output = bytearray()
    offset = 0
    while offset < len(data):
        skip = 0
        while offset < len(data) and data[offset] == 0:
            skip += 1
            offset += 1
            if skip == 255:
                output.extend((255, 0))
                skip = 0
        if offset == len(data):
            if skip:
                output.extend((skip, 0))
            break
        start = offset
        while offset < len(data) and data[offset] != 0 and offset - start < 255:
            offset += 1
        output.extend((skip, offset - start))
        output.extend(data[start:offset])
    output.extend((0, 0))
    return bytes(output)


def append_blank_lines(lines, count):
    groups, remainder = divmod(count, 8)
    if groups:
        lines.extend([f"        .rept {groups}", "        .byte $70", "        .endr"])
    if remainder:
        lines.append(f"        .byte ${(remainder - 1) << 4:02X}")


def title_pmg_players(mask_width, mask_rows):
    """Build four double-width PMG masks from the extracted alien mask."""
    players = [[0] * 256 for _ in PMG_PLAYER_POSITIONS]
    for mask_y, row in enumerate(mask_rows):
        screen_y = ALIEN_MASK_Y + mask_y
        mask_bits = int.from_bytes(row, "big") >> (len(row) * 8 - mask_width)
        for player_index, left in enumerate(PMG_PLAYER_POSITIONS):
            value = 0
            for bit in range(8):
                first_x = left + bit * PMG_PLAYER_WIDTH
                pixels = []
                for x in range(first_x, first_x + PMG_PLAYER_WIDTH):
                    mask_x = x - ALIEN_MASK_X
                    if 0 <= mask_x < mask_width:
                        pixels.append((mask_bits >> (mask_width - 1 - mask_x)) & 1)
                if any(pixels):
                    value |= 1 << (7 - bit)
            if 0 <= screen_y < 256:
                players[player_index][screen_y] = value
    return players


def write_asm(rows, mask_width, mask_rows):
    compressed = rle_encode(b"".join(rows))
    lines = ["; Generated by tools/generate_title.py from art/Title.png and art/TitleAlienMask.png."]
    lines.extend(["        org TITLE_BITMAP_BASE", "TitleCompressed"])
    for offset in range(0, len(compressed), 16):
        chunk = compressed[offset : offset + 16]
        lines.append("        .byte " + ",".join(f"${byte:02X}" for byte in chunk))
    lines.extend(["TitleCompressedEnd", "TitleCompressedLength = TitleCompressedEnd-TitleCompressed"])
    banks = []
    for first in range(0, len(rows), ROWS_PER_BANK):
        bank = len(banks)
        name = f"TitleBitmap{bank}"
        lines.extend([f"        org TITLE_IMAGE_BASE+${bank * 0x1000:04X}", name])
        part = rows[first : first + ROWS_PER_BANK]
        banks.append((name, len(part)))

    lines.extend(["        org PMBASE+$0400"])
    for player_index, data in enumerate(title_pmg_players(mask_width, mask_rows)):
        lines.append(f"TitleAlienPlayer{player_index}")
        for offset in range(0, len(data), 16):
            chunk = data[offset : offset + 16]
            lines.append("        .byte " + ",".join(f"${byte:02X}" for byte in chunk))

    lines.extend(["        org TITLE_DISPLAY_LIST_BASE", "TitleDisplayList"])
    blank_height = SCREEN_HEIGHT - len(rows) - MENU_GAP - MENU_HEIGHT
    top = blank_height // 2
    append_blank_lines(lines, top)
    for name, count in banks:
        lines.extend(["        .byte $4F", f"        .word {name}"])
        if count > 1:
            lines.extend([f"        .rept {count - 1}", "        .byte $0F", "        .endr"])
    append_blank_lines(lines, MENU_GAP)
    lines.extend(["        .byte $42", "        .word SCREEN", "        .byte $02"])
    append_blank_lines(lines, blank_height - top)
    lines.extend(["        .byte $41", "        .word TitleDisplayList"])
    ASM.parent.mkdir(exist_ok=True)
    ASM.write_text("\n".join(lines) + "\n", encoding="ascii")


if __name__ == "__main__":
    width, scanlines = read_monochrome_png(PNG)
    mask_width, mask_rows = read_monochrome_bitmap(ALIEN_MASK)
    write_asm(scanlines, mask_width, mask_rows)
    print(f"Wrote {ASM.relative_to(ROOT)} from {width}x{len(scanlines)} title")
