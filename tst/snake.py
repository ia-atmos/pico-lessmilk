#!/usr/bin/env python3
"""Plans the KEYS that play `crazy_snake`: simulates the game, with the same
random numbers, up to <n> coins, and then dies on the wall; then it restarts,
gets 4 coins, and dies on its own body.

    snake.py <seed> <n>
"""
import sys
from collections import deque
seed, goal = int(sys.argv[1]), int(sys.argv[2])
M, N, START, TICK = 0xFFFFFFFF, 17, 150, 20
x = (seed + 0x9E3779B9) & M
x ^= x >> 16; x = (x * 0x85EBCA6B) & M
x ^= x >> 13; x = (x * 0xC2B2AE35) & M
x ^= x >> 16
def random ():
    global x
    x ^= (x << 13) & M; x ^= x >> 17; x ^= (x << 5) & M
    return 1 + int(x / 4294967296.0 * N)
DIRS = {"Up": (0,-1), "Down": (0,1), "Left": (-1,0), "Right": (1,0)}
keys = []
def key (f, k): keys.extend([f"{f}:dn:Arrow.{k}", f"{f+3}:up:Arrow.{k}"])
def near (p):
    for k, d in DIRS.items():
        q = (p[0]+d[0], p[1]+d[1])
        if 1 <= q[0] <= N and 1 <= q[1] <= N: yield k, q
def way (body, to):
    """The shortest way of the head, as the tail leaves."""
    seen, todo = {body[-1]}, deque([(body[-1], ())])
    while todo:
        p, path = todo.popleft()
        if p == to: return path
        left = set(body[len(path)+1:])
        for k, q in near(p):
            if q not in seen and q not in left:
                seen.add(q); todo.append((q, path+(k,)))
def step (body, k, eat):
    d = DIRS[k]; q = (body[-1][0]+d[0], body[-1][1]+d[1])
    return (body if eat else body[1:]) + [q]
def game (f, goal, last):
    body, cur, score = [(9,11), (9,10), (9,9)], "Up", 0
    coin = (random(), random())
    def go (k):
        nonlocal f, body, cur, coin, score
        if k != cur: key(f + TICK//2, k); cur = k
        f += TICK
        eat = step(body, k, True)[-1] == coin
        body = step(body, k, eat)
        if eat:
            score += 1
            while True:
                coin = (random(), random())
                if coin not in body: break
    back = {"Up": "Down", "Down": "Up", "Left": "Right", "Right": "Left"}
    while score < goal:
        path, n = way(body, coin), score
        if path and path[0] != back[cur]:
            b = body
            for i, k in enumerate(path): b = step(b, k, i == len(path)-1)
            if way(b, b[0]) is None: path = None        # it would be trapped
        else: path = None
        if path is None:                                # follows the tail
            path = [k for k in (way(body, body[1]) or ()) ][:1]
            if not path or path[0] == back[cur]:
                path = [k for k, q in near(body[-1]) if q not in body and k != back[cur]][:1]
        for k in path: go(k)
    print("#", score, "coins at frame", f, file=sys.stderr)
    if last:                                            # over itself
        for k in ("Right", "Down", "Left", "Up")*2:
            if k != back[cur] and k != cur: go(k)
            if body[-1] in body[:-1]: break
    else:                                               # over the wall
        k = "Left" if cur != "Right" else "Up"
        go(k)
        while 1 <= body[-1][0] <= N and 1 <= body[-1][1] <= N: go(k)
    return f
key(START, "Up")
f = game(START, goal, False) + 200
key(f, "Up")
f = game(f, 4, True) + 200
print(f"ROCKS=0.7\nFRAMES={f}\nSTEP=20\n# by `tst/snake.py {seed} {goal}`\nKEYS={','.join(keys)}")
