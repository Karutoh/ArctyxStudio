#!/usr/bin/env python3
"""Bake Hack Regular grayscale glyphs into FontData.arc (+ assets/font_hack.bin).

Reads the existing native/linux/font_glyphs.h atlas (12x26, ASCII 32..126).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GLYPHS_H = ROOT / "native/linux/font_glyphs.h"
OUT_BIN = ROOT / "assets/font_hack.bin"
OUT_ARC = ROOT / "src/FontData_Linux.arc"
CELL_W, CELL_H, CELL_BYTES, COUNT = 12, 26, 312, 95
DATA_BYTES = COUNT * CELL_BYTES


def parse_glyphs(text: str) -> list[list[int]]:
    m = re.search(r"static const uint8_t kFontGlyphs\[95\]\[312\] = \{(.*)\};", text, re.S)
    if not m:
        raise SystemExit("failed to parse kFontGlyphs from font_glyphs.h")
    glyphs: list[list[int]] = []
    cur: list[int] = []
    for line in m.group(1).splitlines():
        line = line.strip()
        if not line:
            continue
        nums = re.findall(r"\d+", line.split("/*")[0])
        cur.extend(int(n) for n in nums)
        if "/*" in line and len(cur) >= CELL_BYTES:
            glyphs.append(cur[:CELL_BYTES])
            cur = cur[CELL_BYTES:]
    while len(cur) >= CELL_BYTES:
        glyphs.append(cur[:CELL_BYTES])
        cur = cur[CELL_BYTES:]
    if len(glyphs) != COUNT:
        raise SystemExit(f"expected {COUNT} glyphs, got {len(glyphs)}")
    return glyphs


def main() -> int:
    glyphs = parse_glyphs(GLYPHS_H.read_text())
    raw = bytes(b for g in glyphs for b in g)
    OUT_BIN.parent.mkdir(parents=True, exist_ok=True)
    OUT_BIN.write_bytes(raw)

    pad = raw + bytes((8 - (len(raw) % 8)) % 8)
    words = [int.from_bytes(pad[i : i + 8], "little") for i in range(0, len(pad), 8)]

    lines = [
        "/* Baked Hack Regular grayscale glyphs (12×26, ASCII 32..126). Auto-generated — do not edit. */",
        '#include "Libc.arc"',
        "",
        "Namespace ehs",
        "{",
        "\tNamespace FontData",
        "\t{",
        f"\t\tConst UInt_64 CELL_W = {CELL_W}",
        f"\t\tConst UInt_64 CELL_H = {CELL_H}",
        f"\t\tConst UInt_64 CELL_BYTES = {CELL_BYTES}",
        f"\t\tConst UInt_64 GLYPH_COUNT = {COUNT}",
        f"\t\tConst UInt_64 DATA_BYTES = {DATA_BYTES}",
        "",
        "\t\tUInt_64 g_font = 0",
        "\t\tUInt_64 g_font_ready = 0",
        "",
        "\t\tUInt_64 Load()",
        "\t\t{",
        "\t\t\tif (g_font_ready != 0)",
        "\t\t\t\tReturn 0",
        "\t\t\tUInt_64 p = Libc.Malloc(DATA_BYTES)",
        "\t\t\tif (p == 0)",
        "\t\t\t\tReturn 1",
        "\t\t\tUInt_64 *a = (UInt_64 *)p",
    ]
    for i, w in enumerate(words):
        if i * 8 >= DATA_BYTES:
            break
        lines.append(f"\t\t\ta[{i}] = {w}")
    lines += [
        "\t\t\tg_font = p",
        "\t\t\tg_font_ready = 1",
        "\t\t\tReturn 0",
        "\t\t}",
        "",
        "\t\tUInt_64 Ptr()",
        "\t\t{",
        "\t\t\tReturn g_font",
        "\t\t}",
        "",
        "\t\tUInt_64 IsReady()",
        "\t\t{",
        "\t\t\tReturn g_font_ready",
        "\t\t}",
        "",
        "\t\t/* Coverage bitmap pointer for ASCII ch (blank for controls). */",
        "\t\tUInt_64 GlyphPtr(UInt_64 ch)",
        "\t\t{",
        "\t\t\tUInt_64 c = ch & 255",
        "\t\t\tif (c == 9)",
        "\t\t\t\tc = 32",
        "\t\t\tif (c < 32)",
        "\t\t\t\tc = 32",
        "\t\t\tif (c > 126)",
        "\t\t\t\tc = 32",
        "\t\t\tUInt_64 idx = c - 32",
        "\t\t\tUInt_64 base = g_font",
        "\t\t\tUInt_64 off = idx * CELL_BYTES",
        "\t\t\tReturn base + off",
        "\t\t}",
        "\t}",
        "}",
        "",
    ]
    OUT_ARC.write_text("\n".join(lines))
    print(f"wrote {OUT_BIN} ({len(raw)} bytes)")
    print(f"wrote {OUT_ARC} ({len(lines)} lines)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
