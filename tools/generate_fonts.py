#!/usr/bin/env python3
"""Convert art/Font.png's 6x8 grid of 8x8 glyphs into hires font bytes."""

from __future__ import annotations

import struct
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
FONT_PNG = ROOT / "art" / "Font.png"
FONT_ASM = ROOT / "src" / "font.asm"
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
GLYPH_WIDTH = GLYPH_HEIGHT = 8
GRID_COLUMNS = 6
GRID_ROWS = 8
FONT_WIDTH = GLYPH_WIDTH * GRID_COLUMNS
FONT_HEIGHT = GLYPH_HEIGHT * GRID_ROWS
GLYPH_NAMES = tuple("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789") + (
    "EXCLAMATION",
    "PERIOD",
    "COMMA",
    "QUESTION",
    "HEART",
    "BIOMASS_FULL",
    "BIOMASS_TICK",
    "SPACE",
)


def paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


def unpack_sample(row: bytearray, x: int, bit_depth: int) -> int:
    bit = x * bit_depth
    shift = 8 - bit_depth - (bit & 7)
    return (row[bit >> 3] >> shift) & ((1 << bit_depth) - 1)


def read_png_pixels(path: Path) -> list[list[int]]:
    """Read common non-interlaced PNG formats and threshold them to 1 bpp."""
    data = path.read_bytes()
    if not data.startswith(PNG_SIGNATURE):
        raise ValueError(f"{path}: not a PNG file")

    pos = len(PNG_SIGNATURE)
    compressed = bytearray()
    palette: list[tuple[int, int, int]] = []
    palette_alpha: bytes = b""
    transparent_gray: int | None = None
    transparent_rgb: tuple[int, int, int] | None = None
    width = height = bit_depth = color_type = None

    while pos < len(data):
        length = struct.unpack_from(">I", data, pos)[0]
        kind = data[pos + 4 : pos + 8]
        payload = data[pos + 8 : pos + 8 + length]
        pos += length + 12
        if kind == b"IHDR":
            width, height, bit_depth, color_type, compression, filtering, interlace = struct.unpack(
                ">IIBBBBB", payload
            )
            if compression != 0 or filtering != 0 or interlace != 0:
                raise ValueError(f"{path}: only standard, non-interlaced PNGs are supported")
        elif kind == b"IDAT":
            compressed.extend(payload)
        elif kind == b"PLTE":
            palette = [tuple(payload[i : i + 3]) for i in range(0, len(payload), 3)]
        elif kind == b"tRNS":
            if color_type == 0 and len(payload) >= 2:
                transparent_gray = struct.unpack(">H", payload[:2])[0]
            elif color_type == 2 and len(payload) >= 6:
                transparent_rgb = struct.unpack(">HHH", payload[:6])
            else:
                palette_alpha = payload
        elif kind == b"IEND":
            break

    if (width, height) != (FONT_WIDTH, FONT_HEIGHT):
        raise ValueError(
            f"{path}: expected {FONT_WIDTH}x{FONT_HEIGHT} PNG (6 columns × 8 rows of 8x8 glyphs), "
            f"got {width}x{height}"
        )
    channels_by_type = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}
    channels = channels_by_type.get(color_type)
    if channels is None:
        raise ValueError(f"{path}: unsupported PNG color type {color_type}")
    if bit_depth not in (1, 2, 4, 8) or (bit_depth != 8 and color_type not in (0, 3)):
        raise ValueError(f"{path}: unsupported bit depth {bit_depth} for color type {color_type}")
    if color_type == 3 and not palette:
        raise ValueError(f"{path}: indexed PNG is missing its palette")

    row_bytes = (width * channels * bit_depth + 7) // 8
    filter_bpp = max(1, (channels * bit_depth + 7) // 8)
    raw = zlib.decompress(compressed)
    expected_raw_size = height * (row_bytes + 1)
    if len(raw) != expected_raw_size:
        raise ValueError(f"{path}: invalid PNG image data size")

    pixels: list[list[int]] = []
    prior = bytearray(row_bytes)
    cursor = 0
    for _y in range(height):
        filter_kind = raw[cursor]
        cursor += 1
        filtered = raw[cursor : cursor + row_bytes]
        cursor += row_bytes
        row = bytearray(row_bytes)
        for i, value in enumerate(filtered):
            left = row[i - filter_bpp] if i >= filter_bpp else 0
            up = prior[i]
            upper_left = prior[i - filter_bpp] if i >= filter_bpp else 0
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

        output_row: list[int] = []
        for x in range(width):
            if bit_depth < 8:
                sample = unpack_sample(row, x, bit_depth)
                max_sample = (1 << bit_depth) - 1
                if color_type == 0:
                    gray = sample * 255 // max_sample
                    alpha = 0 if sample == transparent_gray else 255
                else:
                    if sample >= len(palette):
                        raise ValueError(f"{path}: palette index {sample} is out of range")
                    red, green, blue = palette[sample]
                    gray = (299 * red + 587 * green + 114 * blue) // 1000
                    alpha = palette_alpha[sample] if sample < len(palette_alpha) else 255
            else:
                base = x * channels
                if color_type == 0:
                    gray = row[base]
                    alpha = 0 if gray == transparent_gray else 255
                elif color_type == 2:
                    red, green, blue = row[base : base + 3]
                    gray = (299 * red + 587 * green + 114 * blue) // 1000
                    alpha = 0 if (red, green, blue) == transparent_rgb else 255
                elif color_type == 3:
                    sample = row[base]
                    if sample >= len(palette):
                        raise ValueError(f"{path}: palette index {sample} is out of range")
                    red, green, blue = palette[sample]
                    gray = (299 * red + 587 * green + 114 * blue) // 1000
                    alpha = palette_alpha[sample] if sample < len(palette_alpha) else 255
                elif color_type == 4:
                    gray, alpha = row[base : base + 2]
                else:
                    red, green, blue, alpha = row[base : base + 4]
                    gray = (299 * red + 587 * green + 114 * blue) // 1000
            output_row.append(int(alpha >= 128 and gray >= 128))
        pixels.append(output_row)
        prior = row
    return pixels


def make_glyph(pixels: list[list[int]], glyph_index: int) -> list[int]:
    tile_x = glyph_index % GRID_COLUMNS
    tile_y = glyph_index // GRID_COLUMNS
    result = []
    for y in range(GLYPH_HEIGHT):
        value = 0
        for x in range(GLYPH_WIDTH):
            if pixels[tile_y * GLYPH_HEIGHT + y][tile_x * GLYPH_WIDTH + x]:
                value |= 0x80 >> x
        result.append(value)
    return result


def generate() -> None:
    pixels = read_png_pixels(FONT_PNG)
    lines = [
        "; Generated by tools/generate_fonts.py from art/Font.png; do not edit by hand.",
        "; Glyph 0 is blank; remaining glyphs follow art/Font.png row-major order.",
        "MonoFontData",
        "MonoFontGlyph0",
    ]
    lines.extend("        .byte $00" for _ in range(GLYPH_HEIGHT))
    for index, name in enumerate(GLYPH_NAMES):
        lines.append(f"MonoFontGlyph{index + 1} ; {name}")
        lines.extend(f"        .byte ${value:02X}" for value in make_glyph(pixels, index))
    FONT_ASM.write_text("\n".join(lines) + "\n", encoding="ascii")
    print(f"Wrote {FONT_ASM.relative_to(ROOT)} from {FONT_PNG.relative_to(ROOT)} (A-Z, 0-9, symbols)")


if __name__ == "__main__":
    generate()
