#!/usr/bin/env python3
"""Plans the KEYS that finish `the_three_hearts`: simulates the game, and goes
to the closest key or heart that it can reach alive, and then to the exit."""
import re, os, sys
from collections import deque
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../the_three_hearts/map.atm")).read()
MAP = [[int(x) for x in r.split(",") if x.strip()] for r in re.findall(r"^        \[([ \d,]+)\],$", src, re.M)]
def objs (n):
    s = re.search(n + r" = \[\n(.*?)\n    \]", src, re.S).group(1)
    return [dict(re.findall(r"(\w+)=:?(\w+)", l)) for l in s.split("\n")]
P = lambda o: (int(o["x"]), int(o["y"]))
T, V, N = 40, 2.3, 17                   # tile, pixels per frame, frames per move
hit = lambda a, b, m=0: abs(a[0]-b[0]) < T+m and abs(a[1]-b[1]) < T+m
walls = [P(w) for w in objs("walls")]
END = 20000
enemies = []
for e in objs("enemies"):
    p, d, ps = list(map(float, P(e))), 1, []
    k = 0 if e["axis"] == "h" else 1
    for _ in range(END):
        q = p[:]; q[k] += 2*d
        if any(hit(q, w, .001) for w in walls): d = -d
        else: p = q
        ps.append(tuple(p))
    enemies.append(ps)
def solid (x, y):
    return any(MAP[int(py//T)][int(px//T)] <= 6 for px in (x, x+20, x+39) for py in (y, y+20, y+39))
def move (p, d, t, doors):
    x, y = p
    for i in range(N):
        nx = x + d[0]*V
        if not solid(nx, y) and not any(hit((nx, y), o, .1) for o in doors): x = nx
        ny = y + d[1]*V
        if not solid(x, ny) and not any(hit((x, ny), o, .1) for o in doors): y = ny
        if any(hit((x, y), e[t+i], 12) for e in enemies): return None
    return (x, y)
DIRS = {"Up": (0,-1), "Down": (0,1), "Left": (-1,0), "Right": (1,0), "Wait": (0,0)}
START = 200
p, t, out = (240., 80.), 0, []
doors = [(P(o), o["id"]) for o in objs("doors")]
goals = [(P(o), o["id"]) for o in objs("keys")] + [(P(o), None) for o in objs("hearts")]
while True:
    ds = [d for d, _ in doors]
    todo, seen, found = deque([(p, t, ())]), set(), None
    while todo and not found:
        q, u, path = todo.popleft()
        for k, d in DIRS.items():
            r = move(q, d, u, ds)
            c = r and (r[0]//10, r[1]//10, (u//N) % 9)
            if not r or c in seen: continue
            seen.add(c)
            way = path + (k,)
            g = next((g for g in goals if hit(r, g[0], -4)), None)
            if g or (not goals and r[1] > 1225 and r[0] > 1600):
                found = (r, u+N, way, g); break
            todo.append((r, u+N, way))
    if not found: sys.exit(f"no way from {p}, to {goals}")
    p, u, way, g = found
    for k in way:
        if k == "Wait": t += N; continue
        out += [f"{START+t}:dn:Arrow.{k}", f"{START+t+N}:up:Arrow.{k}"]; t += N
    print("#", g, "at frame", START+t, file=sys.stderr)
    if not g: break
    goals.remove(g)
    if g[1]: doors = [d for d in doors if d[1] != g[1]]
    if not goals: doors = [d for d in doors if d[1] != "exit"]
    t += N*3                            # the doors take a while to open
print(START+t, ",".join(out))
