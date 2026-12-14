#!/usr/bin/env python3
"""Generate a hires landing image and an XOR/RLE delta for the other one."""

import struct
import zlib
from pathlib import Path

from generate_level import SIGNATURE, paeth


ROOT = Path(__file__).resolve().parents[1]
HUMAN = ROOT / "art" / "Landing_human.png"
ALIEN = ROOT / "art" / "Landing_alien.png"
OUTPUT = ROOT / "build" / "landing_graphics.asm"
WIDTH = HEIGHT = 100
SCREEN_BYTES = 40
IMAGE_BASE = "$3000"
CODE_BASE = "$7398"
DELTA_BASE = "$7D80"
DELTA_SCRATCH = "$2000"
HUMAN_COMPRESSED_BASE = "$2800"
EPILOGUE_DISPLAY_LIST = 0x4B80
EPILOGUE_IMAGE_ADDRESS = EPILOGUE_DISPLAY_LIST + 2
EPILOGUE_TEXT_ADDRESS = EPILOGUE_DISPLAY_LIST + 0x68


def read_png(path: Path) -> list[list[int]]:
    data = path.read_bytes()
    if not data.startswith(SIGNATURE):
        raise ValueError(f"{path}: invalid PNG signature")
    offset = len(SIGNATURE)
    compressed = bytearray()
    width = height = depth = color = 0
    while offset < len(data):
        size, kind = struct.unpack_from(">I4s", data, offset)
        payload = data[offset + 8 : offset + 8 + size]
        offset += size + 12
        if kind == b"IHDR":
            width, height, depth, color, compression, filtering, interlace = struct.unpack(
                ">IIBBBBB", payload
            )
            if (width, height) != (WIDTH, HEIGHT) or depth != 8 or color not in (0, 4):
                raise ValueError(f"{path}: expected a 100x100 grayscale PNG")
            if (compression, filtering, interlace) != (0, 0, 0):
                raise ValueError(f"{path}: unsupported PNG encoding")
        elif kind == b"IDAT":
            compressed.extend(payload)
        elif kind == b"IEND":
            break

    channels = 1 if color == 0 else 2
    row_bytes = WIDTH * channels
    scanlines = zlib.decompress(compressed)
    if len(scanlines) != HEIGHT * (row_bytes + 1):
        raise ValueError(f"{path}: incorrect scanline size")

    previous = bytearray(row_bytes)
    rows = []
    for offset in range(0, len(scanlines), row_bytes + 1):
        filter_kind = scanlines[offset]
        row = bytearray(scanlines[offset + 1 : offset + 1 + row_bytes])
        for index, value in enumerate(row):
            left = row[index - channels] if index >= channels else 0
            up = previous[index]
            upper_left = previous[index - channels] if index >= channels else 0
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
            row[index] = (value + predictor) & 0xFF
        previous = row
        rows.append([row[x * channels] for x in range(WIDTH)])
    return rows


def hires(rows: list[list[int]]) -> bytes:
    """Place the 100-pixel image centered in a 320-pixel ANTIC mode F row."""
    output = []
    left_margin = (320 - WIDTH + 1) // 2
    for row in rows:
        pixels = sum((1 if value >= 128 else 0) << (WIDTH - 1 - index) for index, value in enumerate(row))
        output.extend((pixels << left_margin).to_bytes(SCREEN_BYTES, "big"))
    return bytes(output)


def xor_rle(base: bytes, variant: bytes) -> bytes:
    """Encode zero gaps and non-zero XOR runs as skip,count,data records."""
    delta = bytes(left ^ right for left, right in zip(base, variant))
    output = bytearray()
    offset = 0
    while offset < len(delta):
        skip = 0
        while offset < len(delta) and delta[offset] == 0:
            skip += 1
            offset += 1
            if skip == 255:
                output.extend((255, 0))
                skip = 0
        if offset == len(delta):
            break
        start = offset
        while offset < len(delta) and delta[offset] != 0 and offset - start < 255:
            offset += 1
        output.extend((skip, offset - start))
        output.extend(delta[start:offset])
    output.extend((0, 0))
    return bytes(output)


def zero_rle(data: bytes) -> bytes:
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


def asm_bytes(data: bytes) -> list[str]:
    return ["        .byte " + ",".join(f"${byte:02X}" for byte in data[offset : offset + 8]) for offset in range(0, len(data), 8)]


def main() -> None:
    base = hires(read_png(HUMAN))
    variant = hires(read_png(ALIEN))
    compressed_base = zero_rle(base)
    delta = xor_rle(base, variant)
    if len(delta) > 0x300:
        raise ValueError(f"landing XOR/RLE delta is too large: {len(delta)} bytes")
    padded_delta = delta

    lines = ["; Generated by tools/generate_landing.py; do not edit by hand."]
    lines.extend([f"LandingHumanImage = {IMAGE_BASE}", f"        org {HUMAN_COMPRESSED_BASE}", "LandingHumanCompressed"])
    lines.extend(asm_bytes(compressed_base))
    lines.extend(["LandingHumanCompressedEnd", "LandingHumanCompressedLength = LandingHumanCompressedEnd-LandingHumanCompressed"])
    lines.extend(
        [
            f"EpilogueDisplayList = ${EPILOGUE_DISPLAY_LIST:04X}",
            f"EpilogueImageAddress = ${EPILOGUE_IMAGE_ADDRESS:04X}",
            f"EpilogueTextAddress = ${EPILOGUE_TEXT_ADDRESS:04X}",
            "        org $3FA0",
            "LandingHumanCode",
            "        lda #2",
            "        bne LandingGraphicsAction",
            "LandingDeltaCode",
            "        lda #1",
            "        bne LandingGraphicsAction",
            "PrepareEpilogueDisplay",
            "        lda #0",
            "LandingGraphicsAction",
            "        sta Tmp",
            "        jmp LandingDeltaBankedCode",
            f"        org {CODE_BASE}",
            "LandingDeltaBankedCode",
            "        lda #$30",
            f"        sta ${EPILOGUE_DISPLAY_LIST:04X}",
            "        lda #$4F",
            f"        sta ${EPILOGUE_DISPLAY_LIST + 1:04X}",
            "        lda #<LandingHumanImage",
            f"        sta ${EPILOGUE_IMAGE_ADDRESS:04X}",
            "        lda #>LandingHumanImage",
            f"        sta ${EPILOGUE_IMAGE_ADDRESS + 1:04X}",
            "        ldy #98",
            "        lda #$0F",
            "BuildLandingImageRows",
            f"        sta ${EPILOGUE_IMAGE_ADDRESS + 2:04X},y",
            "        dey",
            "        bpl BuildLandingImageRows",
            "        lda #$E2",
            f"        sta ${EPILOGUE_TEXT_ADDRESS - 1:04X}",
            "        lda #<SCREEN",
            f"        sta ${EPILOGUE_TEXT_ADDRESS:04X}",
            "        lda #>SCREEN",
            f"        sta ${EPILOGUE_TEXT_ADDRESS + 1:04X}",
            "        ldy #9",
            "        lda #$A2",
            "BuildLandingTextRows",
            f"        sta ${EPILOGUE_TEXT_ADDRESS + 2:04X},y",
            "        dey",
            "        bpl BuildLandingTextRows",
            "        lda #$30",
            f"        sta ${EPILOGUE_TEXT_ADDRESS + 0x0C:04X}",
            "        lda #$41",
            f"        sta ${EPILOGUE_TEXT_ADDRESS + 0x0D:04X}",
            "        lda #<EpilogueDisplayList",
            f"        sta ${EPILOGUE_TEXT_ADDRESS + 0x0E:04X}",
            "        lda #>EpilogueDisplayList",
            f"        sta ${EPILOGUE_TEXT_ADDRESS + 0x0F:04X}",
            "        lda Tmp",
            "        cmp #2",
            "        bne CheckLandingDeltaAction",
            "        jmp LandingHumanUnpack",
            "CheckLandingDeltaAction",
            "        cmp #1",
            "        bne LandingGraphicsDone",
            "        jmp ApplyLandingXor",
            "LandingGraphicsDone",
            "        rts",
            "LandingHumanUnpack",
            "        lda #<LandingHumanCompressed",
            "        sta SrcPtr",
            "        lda #>LandingHumanCompressed",
            "        sta SrcPtr+1",
            "        lda #<LandingHumanImage",
            "        sta Ptr",
            "        lda #>LandingHumanImage",
            "        sta Ptr+1",
            "LandingHumanRecord",
            "        ldy #0",
            "        lda (SrcPtr),y",
            "        sta LandingDeltaSkip",
            "        jsr AdvanceLandingSource",
            "        lda (SrcPtr),y",
            "        sta LandingDeltaCount",
            "        jsr AdvanceLandingSource",
            "        lda LandingDeltaSkip",
            "        beq LandingHumanLiterals",
            "        tax",
            "        lda #0",
            "LandingHumanClearByte",
            "        ldy #0",
            "        sta (Ptr),y",
            "        jsr AdvanceLandingDestination",
            "        dex",
            "        bne LandingHumanClearByte",
            "LandingHumanLiterals",
            "        lda LandingDeltaCount",
            "        bne LandingHumanLiteralBytes",
            "        lda LandingDeltaSkip",
            "        bne LandingHumanRecord",
            "        rts",
            "LandingHumanLiteralBytes",
            "        tax",
            "LandingHumanLiteralByte",
            "        ldy #0",
            "        lda (SrcPtr),y",
            "        sta (Ptr),y",
            "        jsr AdvanceLandingSource",
            "        jsr AdvanceLandingDestination",
            "        dex",
            "        bne LandingHumanLiteralByte",
            "        jmp LandingHumanRecord",
            "ApplyLandingXor",
        ]
    )
    lines.extend(
        [
            "        lda #<LandingDelta",
            "        sta SrcPtr",
            "        lda #>LandingDelta",
            "        sta SrcPtr+1",
            "        lda #<LandingHumanImage",
            "        sta Ptr",
            "        lda #>LandingHumanImage",
            "        sta Ptr+1",
            "LandingDeltaRecord",
            "        ldy #0",
            "        lda (SrcPtr),y",
            "        sta LandingDeltaSkip",
            "        jsr AdvanceLandingSource",
            "        lda (SrcPtr),y",
            "        sta LandingDeltaCount",
            "        jsr AdvanceLandingSource",
            "        lda LandingDeltaSkip",
            "        beq LandingDeltaRun",
            "        clc",
            "        adc Ptr",
            "        sta Ptr",
            "        bcc LandingDeltaRun",
            "        inc Ptr+1",
            "LandingDeltaRun",
            "        lda LandingDeltaCount",
            "        bne LandingDeltaBytesReady",
            "        lda LandingDeltaSkip",
            "        beq LandingDeltaDone",
            "        jmp LandingDeltaRecord",
            "LandingDeltaBytesReady",
            "        ldy #0",
            "LandingDeltaByte",
            "        lda (SrcPtr),y",
            "        eor (Ptr),y",
            "        sta (Ptr),y",
            "        jsr AdvanceLandingSource",
            "        jsr AdvanceLandingDestination",
            "        dec LandingDeltaCount",
            "        bne LandingDeltaByte",
            "        jmp LandingDeltaRecord",
            "LandingDeltaDone",
            "        rts",
            "AdvanceLandingSource",
            "        inc SrcPtr",
            "        bne LandingSourceReady",
            "        inc SrcPtr+1",
            "LandingSourceReady",
            "        rts",
            "AdvanceLandingDestination",
            "        inc Ptr",
            "        bne LandingDestinationReady",
            "        inc Ptr+1",
            "LandingDestinationReady",
            "        rts",
            "LandingDeltaSkip .byte 0",
            "LandingDeltaCount .byte 0",
        ]
    )
    lines.extend([f"        org {DELTA_BASE}", "LandingDelta"])
    lines.extend(asm_bytes(padded_delta))
    lines.extend(["LandingDeltaEnd", f"LandingDeltaLength = LandingDeltaEnd-LandingDelta"])
    OUTPUT.write_text("\n".join(lines) + "\n", encoding="ascii")
    print(
        f"Wrote {OUTPUT.relative_to(ROOT)}: base={len(base)} compressed={len(compressed_base)} "
        f"delta={len(delta)} padded={len(padded_delta)}"
    )


if __name__ == "__main__":
    main()
