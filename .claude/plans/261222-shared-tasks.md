# Shared tasks, analogous to those of Phaser

Status: **plan only, nothing is implemented**.
Waits for the author to finish the review of `Run`.

## Goal

A small set of tasks for what the 12 games repeat, analogous to what the
originals use from Phaser. Not an engine: no registry of objects, no central
step, no physics.

In Phaser, a `Sprite` accumulates body, animation, and tweens. Here, each task
does one of these things over a table that it shares with the others, and the
game composes them with `par`, as it already does with `tween.to(rect, ...)`.

## What repeats

Games (of 12) whose original uses each feature, by a search in the code:

| Phaser | Games | Task | Today in the ports |
|---|--:|---|---|
| `add.tween().to()`          | 12 | `tween.to`, `tween.from` | already in `lib/` |
| `.to().to().loop()`         |  8 | `tween.yoyo` | `Swing` (4 copies), `Pulse` |
| `add.sprite`                | 12 | `Sprite`  | `set.layer`, `set.effect`, and draw |
| `body.velocity`, `gravity`  |  9 | `Move`    | `loop us on :clock { x += vx*dt }` |
| `animations.play`           |  4 | `Animate` | `set frame = (frame+1) % 2` |
| `add.emitter`               |  6 | `Emitter` | `Particle` (5 copies), `Bubble` |

## The set

```
lib/tween.atm    to(t, target, ms, ease)  from(t, start, target, ms, ease)  yoyo(t, a, b, ms)
lib/sprite.atm   Sprite(s)                Animate(s, frames, ms)
lib/move.atm     Move(t, v)               out(rect)
lib/emitter.atm  Emitter(x, y, cfg)
lib/ui.atm       over(evt, rect)          play(path)
removed          lib/motion.atm
```

```
s   = [ rect, layer, angle, alpha, flip, on ]     ;; on: the layer to draw on (world, actors, board)
v   = [ x, y, gy, spin ]                          ;; velocity, gravity, rotation
cfg = [ layer, n, every, life, speed, gy, spin ]  ;; every=0: explosion; every=250: fountain
```

`motion.linear`, `accelerate`, and `decelerate` are `tween.to` with `Linear`,
`Quadratic.In`, and `Quadratic.Out`.

Example: the body of `Enemy` in `Run` (a sketch, not compiled):

```
set pub.rect = ['%', x=x0, y=y0, w=kind.w, h=kind.h]
pin s = [rect=pub.rect, layer=kind.layers[0], angle=ang]

watching :clock until out(pub.rect) {               ;; outOfBoundsKill
    par {
        await Move(pub.rect, [x=vx, y=vy])          ;; body.velocity
    } with {
        await Animate(s, kind.layers, ENEMY.anim)   ;; animations.play
    } with {
        await Sprite(s)                             ;; add.sprite
    }
}
```

## What stays out

The language already gives:

```
state.start          a sequence: await Menu() ; loop { Play ; End }
group, kill          a pool: tasks(n), and the end of the task
time.now + 500       loop on 500ms
isDown               :key.dn, and watching :key.up
```

And these stay in each game:

- Collision (decided by the author): what repeats is only the double loop with
  `pico.vs.rect.rect`. The reaction is the rule of the game, and in
  `fill_the_holes` it even awaits two tweens inside the loop.
- Camera: 3 games, with 3 different rules.
- Platforms (gravity, ground, and jump): `box_jump`, `dark_blue`, and
  `man_penguins` have in common only the 120ms of tolerance in the jump.

## Open questions

1. `spin` turns `angle`, which is in `s`, but `Move` receives the `rect`.
   Either `Move` receives `s`, or the rotation is another task.
2. The particles spin in 4 games, but point to where they go in `pixel_war` and
   `box_jump`: `cfg` has to tell these cases apart.
3. `play` depends on `SOUND`, which 5 games switch with a button: where does
   this variable live?

## Steps

One commit per step. `tst/compare.sh <game>` after each one has to give the
same result as before (see the table in `README.md`).

1. [ ] The author reviews `Run`; its changes may change this plan.
2. [ ] Pilot in `Run`: `Sprite`, `Move`, `Animate`, `out`.
3. [ ] Pilot in `pixel_war`: the same, plus `Emitter`.
4. [ ] Review of the pilot with the author: does the code get better?
5. [ ] The other 10 games, one at a time.
6. [ ] `tween.yoyo` in the place of `Swing` and `Pulse`; remove `lib/motion.atm`.
