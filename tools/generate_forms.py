#!/usr/bin/env python3
"""Convert the four *_anim.png sprite sheets into Atari two-player PMG data."""

from __future__ import annotations

import struct
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
FORMS = (
    ("Vorak", 12),
    ("Tekton", 16),
    ("Ravager", 20),
    ("Gorath", 24),
)
FRAME_WIDTH = 8
FRAME_COUNT = 6
# PNG strips are ordered top-to-bottom as specified by the source-art layout.
SOURCE_DIRECTIONS = ("Left", "Right", "Up", "Down")
# Player tables in biomass.asm use Facing 0=right, 1=left, 2=up, 3=down.
TABLE_DIRECTIONS = ("Right", "Left", "Up", "Down")
TRANSPARENT_RGB = (255, 0, 255)


def paeth(a: int, b: int, c: int) -> int:
    p = a + b - c
    pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
    if pa <= pb and pa <= pc:
        return a
    if pb <= pc:
        return b
    return c


def read_indexed_png(path: Path, expected_height: int) -> tuple[list[list[int]], list[tuple[int, int, int, int]]]:
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError(f"{path}: not a PNG file")

    pos = 8
    compressed = bytearray()
    palette_data = b""
    transparency = b""
    width = height = depth = color_type = interlace = None
    while pos < len(data):
        length = struct.unpack_from(">I", data, pos)[0]
        kind = data[pos + 4 : pos + 8]
        payload = data[pos + 8 : pos + 8 + length]
        pos += length + 12
        if kind == b"IHDR":
            width, height, depth, color_type, compression, filtering, interlace = struct.unpack(
                ">IIBBBBB", payload
            )
            if compression != 0 or filtering != 0:
                raise ValueError(f"{path}: unsupported PNG compression/filter method")
        elif kind == b"PLTE":
            palette_data = payload
        elif kind == b"tRNS":
            transparency = payload
        elif kind == b"IDAT":
            compressed.extend(payload)
        elif kind == b"IEND":
            break

    if (width, height, color_type, interlace) != (48, expected_height * 4, 3, 0):
        raise ValueError(
            f"{path}: expected non-interlaced indexed 48x{expected_height * 4} PNG; "
            f"got {width}x{height}, color type={color_type}, interlace={interlace}"
        )
    if depth not in (2, 8):
        raise ValueError(f"{path}: expected 2-bit or 8-bit indexed pixels, got {depth}-bit")
    if not palette_data or len(palette_data) % 3:
        raise ValueError(f"{path}: missing or malformed PLTE palette")

    palette = []
    for i in range(0, len(palette_data), 3):
        alpha = transparency[i // 3] if i // 3 < len(transparency) else 255
        palette.append((*palette_data[i : i + 3], alpha))

    row_bytes = (width * depth + 7) // 8
    filter_bpp = 1  # indexed samples are packed but PNG filters operate on bytes
    raw = zlib.decompress(compressed)
    rows: list[list[int]] = []
    prior = bytearray(row_bytes)
    cursor = 0
    for _ in range(height):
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
                raise ValueError(f"{path}: unsupported PNG row filter {filter_kind}")
            row[i] = (value + predictor) & 0xFF

        if depth == 8:
            rows.append(list(row[:width]))
        else:
            rows.append([
                (row[x >> 2] >> (6 - 2 * (x & 3))) & 3
                for x in range(width)
            ])
        prior = row

    return rows, palette


def classify_palette(
    path: Path,
    palette: list[tuple[int, int, int, int]],
    pixels: list[list[int]],
) -> tuple[int, int, int, int]:
    used = {pixel for row in pixels for pixel in row}
    transparent = [
        i for i, (r, g, b, a) in enumerate(palette)
        if i in used and (a == 0 or (r, g, b) == TRANSPARENT_RGB)
    ]
    if len(transparent) != 1:
        raise ValueError(f"{path}: expected exactly one fuchsia/transparent palette entry, got {transparent}")
    opaque = sorted(used - set(transparent))
    if len(opaque) != 3:
        raise ValueError(f"{path}: expected exactly three opaque sprite colors, got {opaque}")
    # Source palettes are index ordered: black outline/body, light flesh/scale,
    # darker red body. Map those to P0, P0+P1, and P1 respectively.
    # Return transparent, P0-only, overlap, P1-only palette indices.
    return transparent[0], opaque[0], opaque[1], opaque[2]


def mask_bytes(
    pixels: list[list[int]], palette_map: tuple[int, int, int, int],
    x0: int, y0: int, height: int,
) -> tuple[list[int], list[int]]:
    transparent, p0_only, overlap, p1_only = palette_map
    p0_rows: list[int] = []
    p1_rows: list[int] = []
    for y in range(y0, y0 + height):
        p0 = p1 = 0
        for x in range(x0, x0 + FRAME_WIDTH):
            color = pixels[y][x]
            bit = 0x80 >> (x - x0)
            if color == transparent:
                continue
            if color == p0_only or color == overlap:
                p0 |= bit
            if color == p1_only or color == overlap:
                p1 |= bit
            if color not in (p0_only, overlap, p1_only):
                raise ValueError(f"unsupported palette index {color} at ({x},{y})")
        p0_rows.append(p0)
        p1_rows.append(p1)
    return p0_rows, p1_rows


def emit_frame(lines: list[str], label: str, values: list[int]) -> None:
    lines.append(label)
    lines.extend(f"        .byte ${value:02X}" for value in values)


def generate() -> None:
    lines = [
        "; Generated by tools/generate_forms.py from art/*_anim.png; do not edit.",
        "; Source rows: left, right, up, down. Each direction has six 8px frames.",
        "; Magenta is transparent; opaque indices map to P0, P0|P1, and P1.",
    ]
    total_frames = 0
    for name, height in FORMS:
        source = ROOT / "art" / f"{name}_anim.png"
        pixels, palette = read_indexed_png(source, height)
        palette_map = classify_palette(source, palette, pixels)
        for direction in TABLE_DIRECTIONS:
            strip = SOURCE_DIRECTIONS.index(direction)
            for frame in range(FRAME_COUNT):
                p0, p1 = mask_bytes(
                    pixels, palette_map,
                    frame * FRAME_WIDTH, strip * height, height,
                )
                emit_frame(lines, f"PlayerBody{name}{direction}Frame{frame}", p0)
            for frame in range(FRAME_COUNT):
                p0, p1 = mask_bytes(
                    pixels, palette_map,
                    frame * FRAME_WIDTH, strip * height, height,
                )
                del p0
                emit_frame(lines, f"PlayerHighlight{name}{direction}Frame{frame}", p1)
            total_frames += FRAME_COUNT

    (ROOT / "src" / "forms.asm").write_text("\n".join(lines) + "\n", encoding="ascii")
    print(f"Wrote src/forms.asm from {len(FORMS)} PNGs ({total_frames} directional frames)")


if __name__ == "__main__":
    generate()
