# Shared tasks, analogous to those of Phaser

Status: `Run/kit.atm` has `Sprite`, `Text`, `Texts`, `Tween`, `Move`, `Animate`, and
`Collisions`, with the minimum that `Run` needs. The other
games do not use them yet.
The name is `kit`, decided by the author: `val kit = import "kit.atm"`.
`Run/main.atm` uses it, with no `par :any`. Decided by the author.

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
| `overlap`                   | 10 | `Collisions` | a double loop with `pico.vs.rect.rect` |

## The set

```
lib/tween.atm    to(t, target, ms, ease)  from(t, start, target, ms, ease)  yoyo(t, a, b, ms)
lib/sprite.atm   Sprite(s)                Animate(s, frames, ms)
lib/move.atm     Move(t, v)               out(rect)
lib/emitter.atm  Emitter(x, y, cfg)
lib/collisions.atm  Collisions(as, bs, [filter])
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

Example: the body of `Enemy` in `Run`, decided by the author. What never ends goes
in a `spawn`, and what decides the end is the `await`, with no `par :any`:

```
spawn kit.Animate(pub, &[0, 1], 200ms)
spawn kit.Sprite(pub, kind.sprite)
await kit.Tween(pub.rect, dst, 3s)
```

So too `spawn kit.Sprite(pub, player_layers)` in `Player`, and
`spawn kit.Collisions([[player]], [enemies])` in `Play`.

## Sprite

Draws the one of `layers` at the index `obj.frame`, in `obj.rect`, rotated by
`obj.angle`, in degrees, if it has one (`add.sprite`). It only reads `obj`: the
other tasks change it (`Tween` and `Move` the `rect`, `Animate` the `frame`).

```
task Sprite (obj, layers) {
    loop on :draw {
        val layer = layers[obj.frame]
        if obj.angle {
            pico.set.layer(layer)
            pico.set.effect <- [rotate=[angle=obj.angle//1, anchor=:C]]
            pico.set.layer(pico.layer.world)
        }
        pico.output.draw.layer(layer, obj.rect)
    }
}
```

```
await kit.Sprite(pub, player_layers)             ;; the player of Run
await kit.Sprite(pub, kind.sprite)               ;; the enemy, with pub.angle
```

- Out, since `Run` does not use them in a sprite: `alpha`, `flip`, and a layer
  to draw on that is not the world. They come with the first game that needs
  them.
- Tried in a copy of `Run`: 400/400 frames equal.

## Text

Draws `obj.text` at `obj.rect`, with `obj.alpha`, if it has one (`add.text`).

```
task Text (obj) {
    loop {
        pin layer = pico.layer.text <- [
            dim  = ['%', h=obj.rect.h],
            text = obj.text,
        ]
        val _, _, text = watching :text {
            loop on :draw {
                if obj.alpha {
                    pico.set.layer(layer)
                    pico.set.effect <- [alpha=obj.alpha//1]
                    pico.set.layer(pico.layer.world)
                }
                pico.output.draw.layer(layer)
                    <-- ['%', x=obj.rect.x, y=obj.rect.y]
            }
        }
        set obj.text = text
    }
}
```

```
pin label = spawn kit.Text([text="score:0", rect=['%', x=0.2, y=0.1, h=0.074]])
emit @label :text, "score:" ++ to.string(score)     ;; label.content = ...
```

- The text changes by the event, and not by `set obj.text`: the layer of the
  old text is released, and a new one is made.
- `rect.h` is the height of the font, as in `pico.output.draw.text`, and not of
  the image, which is some 13% higher. So it draws with no `h`.
- `rect` is in `'%'`, and anchored at its center.
- Tried in a copy of `Run`: the score and the end are equal. The hint has 0.9% of
  the pixels different: its font has 20 pixels, as in the original, and not 25
  that shrink, as in the port.

## Texts

A `Text` for each of `objs`, a list, until it is aborted. In `Over` of `Run`, three
of the texts are constants (`&`), and the one of the score is not.

```
task Texts (objs) {
    pin texts = tasks()
    loop _, obj in objs {
        spawn @texts Text(obj)
    }
    await(false)
}
```

## Tween

Takes the fields of `obj` that `dst` has, from their current values to those of
`dst`, in `dur`. The names are decided by the author.

```
task Tween (obj, dst, dur) {
    pin src = [] <++ obj
    watching dur {
        var now = 0
        loop us on :clock {
            set now += us
            loop k, v in dst {
                set obj[k] = src[k] + (((v - src[k]) * now) / dur)
            }
        }
    }
    set obj ++= dst
}
```

```
await kit.Tween(fade, &[alpha=0], 800ms)         ;; the hint of Run
```

- `dur` is a time (`800ms`), not a number of ms as in `lib/tween.atm`.
- No `defer` for the last line: a tween that is aborted stays where it is, and
  does not jump to `dst`.
- `[] <++ obj` and `obj <++ dst` need 1B of `lang` (main 1825cf1f, 2026-12-22).
  The first is in. The second, as the last line, makes `obj` the value of the
  task, and `Run` fails with "invalid escape : table pinned" (`fade`): it is
  `set obj ++= dst`, which has no value. Decided by the author.
- Only what `Run` needs: linear, with no easing, `from`, or `yoyo`. They come
  with the first game that uses them.
- Tried in a copy of `Run`: 400/400 frames equal. It waits for the author to be
  applied.

## Move

Changes the fields of `obj` that `vel` has, by those of `vel` in each second,
until it is aborted (`body.velocity`). With `lim`, optional, each one stays in
its `[min, max]` (`collideWorldBounds`).

```
task Move (obj, vel, lim) {
    loop us on :clock {
        loop k, v in vel {
            set obj[k] += (v * us) / 1s
            if lim {
                set obj[k] = obj[k] -> math.clamp(lim[k][0], lim[k][1])
            }
        }
    }
}
```

```
watching :key.up [key=evt.key] {
    await kit.Move(pub.rect, &[x=-0.85], lim)    ;; the player of Run
}
```

- `lim` has a pair for each field of `vel`, as `[x=[0.03, 0.97], y=[...]]`: the
  players of 6 ports have limits, and they differ (the screen or the level, by
  the center or by the corner). It does not solve walls.
- No gravity: `Run` does not use it.
- Criterion of the author: a task is for a behavior that is abstract enough,
  not for fewer lines; except for code that is trivial and does not repeat.
- Tried in a copy of `Run`: 400/400 frames equal.

## Animate

Sets `obj.frame` to each of `frames`, a list of indexes, for `dur` each, again
and again, until it is aborted (`animations.play`, always with repetition in the
originals).

```
task Animate (obj, frames, dur) {
    loop {
        loop _, f in frames {
            set obj.frame = f
            await(dur)
        }
    }
}
```

```
await kit.Animate(pub, &[0, 1], 200ms)           ;; the enemy of Run
```

- `dur` is the time of each frame, not of the cycle.
- It does not depend on the velocity: in Phaser too the two are independent.
- The player of `Run` stays out: its frame changes at each key, not in time.
- Tried in a copy of `Run`: 400/400 frames equal.

## Collisions

Tests each object of a side against each one of the other. Each side is a list
of groups, and a group is a pool, or a list of tasks (decided by the author): so
a side may join tasks and pools. Each object that touches another receives
`:collided`, with the other as a value after the head. The reaction stays in
the game.

`filter(a, b)` is optional, and says if the two may collide: it is the
`processCallback` of `overlap` in Phaser. It comes before the test of the
rectangles, and serves for a condition on the state of the objects.

```
task Collisions (as, bs, filter) {
    loop on :clock {
        loop _, ga in as {
            loop _, gb in bs {
                loop a in iter.v(ga) {
                    loop b in iter.v(gb) {
                        if a != b && (filter == nil || filter(a, b)) && pico.vs.rect.rect(a.rect, b.rect) {
                            emit @a :collided, b
                            emit @b :collided, a
                        }
                    }
                }
            }
        }
    }
}
```

```
spawn Collisions([[player]], [enemies])                             ;; Run
spawn Collisions([[player]], [enemies1, enemies2, bonuses])         ;; pixel_war
spawn Collisions([shots], [enemies1])
spawn Collisions([boxes], [holes], \(_, h) { h ?? ::open:: })       ;; fill_the_holes

watching :collided { ... }                                          ;; with anything
watching :collided -> filter \(_, by) { by ?? :Shot } { ... }       ;; only with a shot
loop _, by on :collided { ... }                                     ;; and who it was
```

- The groups go through `iter.v`: a plain `loop` gives `x` in a pool, but
  `i, x` in a list.
- `Collisions([ts], [ts])` tests a group against itself: `a != b` skips an object
  against itself. Each pair is seen twice, `a, b` and `b, a`, so who does not
  die receives the event twice in a frame. No game needs it today.
- `by ?? :Shot` needs the type in the task: `task Shot :Shot (...)`.
- The event repeats in each frame while the two touch: who does not die has to
  deal with it.
- An object that dies in the first collision of a frame still counts for the
  others of the same frame, so one enemy may take two shots. Today's loops do
  the same.
- Tried in a copy of `Run`: 400/400 frames equal.
- It serves `Run`, `box_jump`, `dark_blue`, `pixel_war`, `i_hate_rabbits`,
  `man_penguins`, and `the_three_hearts`.
- It does not serve `princess_quest` (only when falling), `fill_the_holes`
  (awaits tweens in the reaction), and `save_the_city` (one letter at a time).
- `battle.atm`, of the example `rocks` of env-pico, already works like this.

## What stays out

The language already gives:

```
state.start          a sequence: await Menu() ; loop { Play ; End }
group, kill          a pool: tasks(n), and the end of the task
time.now + 500       loop on 500ms
isDown               :key.dn, and watching :key.up
```

And these stay in each game:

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

1. [x] The author reviews `Run`; its changes may change this plan.
2. [x] Pilot in `Run`: `Sprite`, `Move`, `Animate`, `out`, `Collisions`.
3. [x] Pilot in `pixel_war`: the same, plus `Out` and `Particles`
   (the `Emitter` of the sketches above).
   Each game has its own copy of `kit.atm`, with only what it uses. They become
   one file only after the last game.
4. [ ] Review of the pilot with the author: does the code get better?
5. [ ] The other 10 games, one at a time.
6. [ ] `tween.yoyo` in the place of `Swing` and `Pulse`; remove `lib/motion.atm`.
