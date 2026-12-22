#!/usr/bin/env python3
"""Puts the three versions side by side (lessmilk.com, atmos-lessmilk, and this
one), a row per frame, into `build/cmp/<game>/side.png`.

    side.py <game> <frame>[/<frame in lessmilk.com>]...
"""
import sys, os
from PIL import Image
g, fs = sys.argv[1], sys.argv[2:]
d = f"{os.path.dirname(os.path.abspath(__file__))}/../build/cmp/{g}"
rows = []
for f in fs:
    a, _, b = f.partition("/")
    rows.append([Image.open(p).convert("RGB") for p in (f"{d}/web/{b or a}.png", f"{d}/ref/{a}.png", f"{d}/new/{a}.png")])
w, h = rows[0][2].size
out = Image.new("RGB", (3*w+20, len(rows)*(h+10)-10), "white")
for i, r in enumerate(rows):
    for j, im in enumerate(r):
        out.paste(im, (j*(w+10), i*(h+10)))
out.save(f"{d}/side.png")
