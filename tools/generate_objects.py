#!/usr/bin/env python3
"""Generate the room-object atlas and its MADS include."""

from __future__ import annotations

import struct
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PNG = ROOT / "art" / "Objects.png"
ASM = ROOT / "src" / "objects.asm"
GLYPH_W, GLYPH_H = 4, 8
OBJECT_W, OBJECT_H = 12, 24
ATLAS_COLUMNS, ATLAS_ROWS = 5, 5
OBJECTS = (
    ("BRIDGE_WHEEL", "wheel"), ("BRIDGE_CONSOLE", "console"),
    ("CAFETERIA_TABLE", "table"), ("CAFETERIA_DISPENSER", "dispenser"),
    ("ENGINEERING_PIPE", "pipe"), ("ENGINEERING_TOOLBOX", "toolbox"),
    ("ARMORY_RACK", "rack"), ("ARMORY_CRATE", "crate"),
    ("ENGINE_NOZZLES", "nozzles"), ("ENGINE_BLOCK", "engine"),
    ("QUARTERS_BUNK", "bunk"), ("QUARTERS_LOCKER", "locker"),
    ("LAB_TABLE", "labtable"), ("LAB_APPARATUS", "apparatus"),
    ("INFIRMARY_BED", "bed"), ("INFIRMARY_CABINET", "cabinet"),
    ("STORAGE_CRATES", "crates"), ("STORAGE_SHELF", "shelf"),
    ("VENTILATION_FAN", "fan"), ("VENTILATION_DUCT", "duct"),
    ("REACTOR_CORE", "core"), ("REACTOR_CONSOLE", "console2"),
    ("CARGO_PALLET", "pallet"), ("CARGO_CRANE", "crane"),
)
ATLAS_OBJECTS = OBJECTS + (("ENGINE_NOZZLES_THRUST", "nozzles_thrust"),)

EGG = tuple(tuple(map(int, row)) for row in (
    "00011000",
    "00133100",
    "00132310",
    "01322210",
    "01332210",
    "01322321",
    "13222221",
    "13223221",
    "13222221",
    "12322221",
    "12322321",
    "12222221",
    "01222210",
    "01222110",
    "00111100",
    "00000000",
))

THRUST_LONG = (
    (0, 3, 3, 0), (3, 3, 3, 3), (0, 3, 3, 0),
    (0, 3, 3, 0), (0, 3, 3, 0), (0, 3, 0, 0),
)
THRUST_SHORT = (
    (0, 3, 3, 0), (0, 3, 3, 0), (0, 3, 0, 0),
    (0, 0, 0, 0), (0, 3, 0, 0), (0, 0, 0, 0),
)


def rect(p, x, y, w, h, color):
    for yy in range(max(0, y), min(OBJECT_H, y + h)):
        for xx in range(max(0, x), min(OBJECT_W, x + w)):
            p[yy][xx] = color


def line(p, x0, y0, x1, y1, color):
    dx, sx = abs(x1 - x0), 1 if x0 < x1 else -1
    dy, sy = -abs(y1 - y0), 1 if y0 < y1 else -1
    err = dx + dy
    while True:
        if 0 <= x0 < OBJECT_W and 0 <= y0 < OBJECT_H:
            p[y0][x0] = color
        if x0 == x1 and y0 == y1:
            return
        e2 = 2 * err
        if e2 >= dy:
            err += dy
            x0 += sx
        if e2 <= dx:
            err += dx
            y0 += sy


def circle(p, cx, cy, r, color):
    for y in range(cy - r, cy + r + 1):
        for x in range(cx - r, cx + r + 1):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r * r:
                if 0 <= x < OBJECT_W and 0 <= y < OBJECT_H:
                    p[y][x] = color


def frame(p, x, y, w, h):
    rect(p, x, y, w, h, 1)
    rect(p, x + 1, y + 1, max(0, w - 2), max(0, h - 2), 0)
    line(p, x, y, x + w - 1, y, 3)


def draw_object(kind):
    p = [[0] * OBJECT_W for _ in range(OBJECT_H)]
    if kind == "wheel":
        circle(p, 5, 9, 7, 1); circle(p, 5, 9, 5, 3); circle(p, 5, 9, 2, 1)
        for a, b in ((5, 2), (10, 9), (5, 16), (0, 9)):
            line(p, 5, 9, a, b, 1)
        rect(p, 1, 19, 10, 3, 1); rect(p, 2, 19, 8, 1, 2)
    elif kind in ("console", "console2"):
        rect(p, 0, 13, 12, 8, 1); rect(p, 1, 14, 10, 5, 2)
        rect(p, 2, 15, 5, 2, 0); rect(p, 8, 15, 1, 1, 3); rect(p, 10, 15, 1, 1, 3)
        rect(p, 2, 18, 8, 1, 3); line(p, 3, 4, 9, 12, 1); line(p, 9, 4, 3, 12, 1)
        rect(p, 5, 2, 2, 3, 3)
    elif kind in ("table", "labtable"):
        rect(p, 0, 6, 12, 4, 1); rect(p, 1, 7, 10, 2, 3)
        rect(p, 2, 10, 2, 12, 1); rect(p, 8, 10, 2, 12, 1)
        if kind == "labtable":
            rect(p, 4, 2, 4, 4, 1); rect(p, 5, 3, 2, 2, 3); line(p, 6, 1, 6, 2, 2)
    elif kind == "dispenser":
        frame(p, 2, 2, 8, 19); rect(p, 4, 4, 4, 7, 2); rect(p, 5, 5, 2, 4, 3)
        rect(p, 3, 14, 6, 2, 3); rect(p, 5, 17, 2, 2, 1)
    elif kind == "pipe":
        rect(p, 1, 2, 3, 20, 1); rect(p, 2, 3, 1, 18, 3); rect(p, 3, 5, 8, 3, 1)
        rect(p, 9, 7, 2, 13, 2); rect(p, 8, 18, 4, 3, 1); rect(p, 2, 10, 2, 2, 2)
    elif kind == "toolbox":
        rect(p, 1, 10, 10, 9, 1); rect(p, 2, 12, 8, 5, 3); line(p, 4, 10, 8, 10, 3)
        line(p, 4, 10, 4, 7, 2); line(p, 8, 10, 8, 7, 2); rect(p, 5, 14, 2, 1, 1)
    elif kind == "rack":
        rect(p, 1, 2, 2, 20, 1); rect(p, 9, 2, 2, 20, 1)
        for y in (4, 10, 16):
            rect(p, 2, y, 8, 2, 3); rect(p, 4, y - 2, 3, 2, 2)
    elif kind in ("crate", "crates"):
        frame(p, 1, 5, 10, 14); line(p, 2, 6, 9, 17, 2); line(p, 9, 6, 2, 17, 2)
        if kind == "crates":
            rect(p, 0, 18, 5, 5, 1); rect(p, 7, 17, 5, 6, 1); rect(p, 1, 19, 3, 2, 3); rect(p, 8, 18, 3, 3, 3)
    elif kind in ("nozzles", "nozzles_thrust"):
        for nozzle in range(3):
            x = nozzle * GLYPH_W
            rect(p, x, 3, 4, 13, 1); rect(p, x + 1, 4, 2, 7, 2)
            # The last glyph row uses COLPF3 for exhaust and COLPF2 for metal.
            p[16][x:x + 4] = (1, 2, 2, 1)
            p[17][x:x + 4] = (2, 2, 2, 2)
            # Alternate the long pulse between neighbouring nozzles.
            long_pulse = (nozzle % 2 == 0) == (kind == "nozzles")
            for y, row in enumerate(THRUST_LONG if long_pulse else THRUST_SHORT, start=18):
                p[y][x:x + 4] = row
        rect(p, 0, 1, 12, 2, 1); rect(p, 1, 1, 10, 1, 3)
    elif kind == "engine":
        rect(p, 1, 4, 10, 15, 1); rect(p, 3, 2, 6, 4, 2); rect(p, 4, 3, 4, 1, 3)
        rect(p, 3, 8, 6, 7, 2); rect(p, 5, 9, 2, 5, 3); rect(p, 0, 19, 12, 3, 1)
    elif kind == "bunk":
        rect(p, 1, 3, 10, 2, 1); rect(p, 2, 5, 8, 5, 3); rect(p, 1, 10, 10, 2, 1)
        rect(p, 1, 12, 2, 10, 1); rect(p, 9, 12, 2, 10, 1); rect(p, 3, 17, 6, 2, 2)
    elif kind == "locker":
        frame(p, 1, 1, 10, 21); rect(p, 3, 3, 6, 7, 2); rect(p, 3, 12, 6, 7, 2)
        rect(p, 8, 5, 1, 1, 3); rect(p, 8, 14, 1, 1, 3)
    elif kind == "apparatus":
        rect(p, 1, 16, 10, 3, 1); rect(p, 3, 4, 6, 12, 1); rect(p, 4, 6, 4, 8, 2)
        rect(p, 5, 7, 2, 6, 3); rect(p, 4, 2, 4, 3, 1); line(p, 6, 0, 6, 2, 3)
        line(p, 8, 8, 11, 8, 2); line(p, 11, 8, 11, 16, 2)
    elif kind == "bed":
        rect(p, 0, 8, 12, 8, 1); rect(p, 1, 9, 10, 5, 3); rect(p, 1, 9, 3, 3, 2)
        rect(p, 1, 16, 2, 6, 1); rect(p, 9, 16, 2, 6, 1); rect(p, 4, 6, 4, 2, 2)
    elif kind == "cabinet":
        frame(p, 1, 2, 10, 20); rect(p, 3, 4, 6, 6, 2); rect(p, 3, 12, 6, 7, 2)
        rect(p, 6, 7, 1, 1, 3); rect(p, 6, 15, 1, 1, 3); line(p, 2, 11, 9, 11, 1)
    elif kind == "shelf":
        rect(p, 1, 1, 2, 21, 1); rect(p, 9, 1, 2, 21, 1)
        for y in (5, 11, 17):
            rect(p, 2, y, 8, 2, 3); rect(p, 4, y - 3, 3, 3, 2)
    elif kind == "fan":
        circle(p, 6, 10, 8, 1); circle(p, 6, 10, 6, 2); circle(p, 6, 10, 2, 3)
        line(p, 6, 10, 6, 4, 1); line(p, 6, 10, 11, 13, 1); line(p, 6, 10, 1, 13, 1)
        rect(p, 4, 19, 4, 3, 1)
    elif kind == "duct":
        rect(p, 0, 5, 12, 8, 1); rect(p, 1, 6, 10, 6, 2); line(p, 3, 6, 3, 11, 1); line(p, 7, 6, 7, 11, 1)
        rect(p, 4, 13, 4, 8, 1); rect(p, 5, 14, 2, 7, 3)
    elif kind == "core":
        circle(p, 6, 10, 8, 1); circle(p, 6, 10, 6, 2); circle(p, 6, 10, 3, 3)
        line(p, 6, 2, 6, 4, 3); line(p, 6, 16, 6, 20, 3); line(p, 0, 10, 2, 10, 3); line(p, 10, 10, 12, 10, 3)
    elif kind == "pallet":
        rect(p, 1, 14, 10, 4, 1); rect(p, 2, 15, 8, 2, 3); rect(p, 2, 18, 2, 4, 1); rect(p, 5, 18, 2, 4, 1); rect(p, 8, 18, 2, 4, 1)
        rect(p, 3, 5, 6, 9, 2); line(p, 4, 6, 7, 12, 1); line(p, 7, 6, 4, 12, 1)
    elif kind == "crane":
        rect(p, 1, 3, 2, 19, 1); line(p, 2, 3, 11, 3, 3); line(p, 10, 3, 10, 14, 1); line(p, 10, 14, 8, 17, 1)
        rect(p, 7, 17, 3, 3, 1); rect(p, 8, 20, 1, 2, 3)
    return p


def png_chunk(kind, payload):
    return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)


def write_png(atlas):
    width, height = len(atlas[0]), len(atlas)
    # Four grayscale palette entries, packed as 2-bit indexed pixels.
    packed = bytearray()
    for y in range(height):
        packed.append(0)
        row = atlas[y]
        for x in range(0, width, 4):
            packed.append((row[x] << 6) | (row[x + 1] << 4) | (row[x + 2] << 2) | row[x + 3])
    ihdr = struct.pack(">IIBBBBB", width, height, 2, 3, 0, 0, 0)
    plte = bytes((0, 0, 0, 72, 72, 72, 168, 168, 168, 255, 255, 255))
    PNG.write_bytes(b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", ihdr) + png_chunk(b"PLTE", plte) + png_chunk(b"IDAT", zlib.compress(bytes(packed))) + png_chunk(b"IEND", b""))


def append_glyphs(lines, name, pixels):
    lines.append(f"Object{name}")
    for gy in range(len(pixels) // GLYPH_H):
        for gx in range(len(pixels[0]) // GLYPH_W):
            lines.append(f"        ; {name.lower()} tile {gx},{gy}")
            for y in range(GLYPH_H):
                value = 0
                for x in range(GLYPH_W):
                    value = (value << 2) | pixels[gy * GLYPH_H + y][gx * GLYPH_W + x]
                lines.append(f"        .byte ${value:02X}")


def write_asm():
    lines = [
        "; Generated by tools/generate_objects.py from art/Objects.png; do not edit by hand.",
        "; 24 room objects, an alternate nozzle frame, and a 2x2-glyph egg.",
        "ObjectGlyphData",
    ]
    for name, kind in ATLAS_OBJECTS:
        append_glyphs(lines, name, draw_object(kind))
    append_glyphs(lines, "EGG", EGG)
    lines.append("ObjectGlyphDataEnd")
    lines.append("ObjectPointers")
    for name, _ in OBJECTS:
        lines.append(f"        .word Object{name}")
    lines.append("        .word 0,0 ; CRYO installs its own capsule glyphs.")
    lines.append("        .word ObjectBRIDGE_CONSOLE,ObjectLAB_APPARATUS ; COMMS")
    ASM.write_text("\n".join(lines) + "\n", encoding="ascii")


def main():
    width = ATLAS_COLUMNS * OBJECT_W
    object_rows = ATLAS_ROWS * OBJECT_H
    atlas = [[0] * width for _ in range(object_rows + len(EGG))]
    for index, (_, kind) in enumerate(ATLAS_OBJECTS):
        ox = (index % ATLAS_COLUMNS) * OBJECT_W
        oy = (index // ATLAS_COLUMNS) * OBJECT_H
        pixels = draw_object(kind)
        for y in range(OBJECT_H):
            atlas[oy + y][ox : ox + OBJECT_W] = pixels[y]
    for y, row in enumerate(EGG, start=object_rows):
        atlas[y][:len(row)] = row
    write_png(atlas)
    write_asm()
    print(f"Wrote {PNG.relative_to(ROOT)} and {ASM.relative_to(ROOT)} ({width // GLYPH_W}x{len(atlas) // GLYPH_H} glyphs)")


if __name__ == "__main__":
    main()
