#!/usr/bin/env python3
"""Compares two directories of screenshots `<frame>.png` and two sound logs.

    diff.py <ref dir> <new dir>

Prints, per frame, the pixels that differ by more than TOL in some channel.
"""
import sys, os
import numpy as np
from PIL import Image

TOL = 8
ref, new = sys.argv[1:3]
verbose = "-v" in sys.argv

def sounds (d):
    ls = [l.split(None, 1) for l in open(os.path.join(d, "sound.log"))]
    end = int(ls[-1][0])
    # frames counted from the end: the presents before the first differ
    return [(end - int(n), os.path.basename(p.strip())) for n, p in ls[:-1]]

fs = sorted(int(f[:-4]) for f in os.listdir(ref) if f.endswith(".png"))
same, worst, tot, first, shown = 0, (0, None), 0, None, 0
for f in fs:
    a = Image.open(f"{ref}/{f}.png").convert("RGB")
    p = f"{new}/{f}.png"
    if not os.path.exists(p):
        print("missing", p); continue
    b = Image.open(p).convert("RGB")
    if a.size != b.size:
        print("size", a.size, b.size); sys.exit(1)
    d = np.abs(np.asarray(a, int) - np.asarray(b, int)).max(axis=2) > TOL
    pct = 100 * d.mean()
    tot += pct
    if pct == 0:
        same += 1
    else:
        first = first or f
        if verbose and shown < 8:
            shown += 1
            ys, xs = np.nonzero(d)
            print(f"  frame {f}: {pct:.3f}%  x {xs.min()}-{xs.max()}  y {ys.min()}-{ys.max()}")
    if pct > worst[0]:
        worst = (pct, f)

sa, sb = sounds(ref), sounds(new)
names = [s for _, s in sa] == [s for _, s in sb]
dt = max([abs(x[0]-y[0]) for x, y in zip(sa, sb)] or [0])
print(f"shots {same}/{len(fs)} equal, mean {tot/max(1,len(fs)):.3f}%, "
      f"worst {worst[0]:.3f}% (frame {worst[1]}), first {first}; "
      f"sounds {len(sa)}/{len(sb)} {'same order' if names else 'DIFFER'}, max shift {dt} frames")
if verbose and (not names or dt):
    N = int(os.environ.get("PICO_ATM_FRAMES", "0:0").split(":")[0])
    print("  ref", [(N-n, s) for n, s in sa][:40]); print("  new", [(N-n, s) for n, s in sb][:40])
