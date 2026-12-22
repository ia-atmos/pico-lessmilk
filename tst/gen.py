#!/usr/bin/env python3
"""Writes a random script of keys: `gen.py <seed> <from> <to> <min> <max> <key>...`"""
import random, sys
seed, f, to, lo, hi = map(int, sys.argv[1:6])
random.seed(seed)
ks = []
while f < to:
    k = random.choice(sys.argv[6:])
    n = random.randint(lo, hi)
    ks += [f"{f}:dn:{k}", f"{f+n}:up:{k}"]
    f += n + random.randint(3, 20)
print(",".join(ks))
