# Run: Atmos and Phaser

A comparison of the game in Atmos (`main.atm` and `play.atm`, with the tasks of
`kit.atm`) with the original of [lessmilk.com](https://www.lessmilk.com/run/), in
Phaser 1.1.3.

How it was measured:

- The original is only available minified, together with Phaser: the game was
  taken out of it and indented again, so that words say more than lines.
- Lines do not count comments and empty lines.
- Words are counted by a single rule for both languages: each name, number, and
  string is one word; comments, punctuation, and operators do not count. A string
  with special characters (`\`, `$`, `{`, and `}`) is one word for each piece
  between them:

```
if (this.cursor.up.isDown)          if this cursor up isDown        5 words
await :key.dn &[key=:Arrow.Up]      await key dn key Arrow Up       6 words
"score: " + score                   "score: " score                 2 words
"game over\n\nscore: " + score      "game over" "score: " score     3 words
await 250ms                         await 250ms                     2 words
```

- Not counted: Phaser, on one side, and `kit.atm`, on the other (93 lines, 274
  words).

## Size

| Part | Lines: js | atm | Words: js | atm | |
|---|--:|--:|--:|--:|--:|
| player     |  22 |  28 |  141 |  135 |  -4% |
| enemies    |  44 |  20 |  193 |  143 | -26% |
| score      |  11 |   9 |   37 |   31 | -16% |
| hint       |  12 |  12 |   51 |   34 | -33% |
| collisions |   5 |   3 |   30 |    7 | -77% |
| game over  |  16 |  22 |   67 |   57 | -15% |
| **whole game** | **149** | **133** | **654** | **507** | **-22%** |

The whole game also has what is in no part, such as the window and the images.

### Where Atmos is shorter

| Excerpt | Lines: js | atm | Words: js | atm | |
|---|--:|--:|--:|--:|--:|
| change of screens         |  9 | 4 | 42 |  8 | -81% |
| wait in the game over     |  3 | 2 | 28 |  8 | -71% |
| pool and birth of enemies |  8 | 3 | 47 | 16 | -66% |
| hint that fades           |  7 | 2 | 28 | 13 | -54% |
| from arrows to speed      | 15 | 8 | 84 | 48 | -43% |

They are all about time, sequence, and lifetime. In the wait of the game over,
Phaser needs two functions, and a variable between them:

```
// js
create: function() {
    ...
    this.cursor = game.input.keyboard.createCursorKeys();
    this.time = this.game.time.now + 800;
},
update: function() {
    if (this.game.time.now > this.time && this.cursor.up.isDown) game.state.start("Play")
}
```

```
;; atm
await 800ms
await :key.dn &[key=:Arrow.Up]
```

### Where Atmos is longer

| Excerpt | Lines: js | atm | Words: js | atm | |
|---|--:|--:|--:|--:|--:|
| texts of the game over | 6 | 18 | 24 | 46 |  +92% |
| walls of the player    | 1 |  5 |  5 | 23 | +360% |

They are about data, or about what Phaser gives ready:

- texts: a single string with `\n`, against four tables, each with its `rect`
- walls: `collideWorldBounds = true`, against the limits of each axis (`lim`)

## Control variables

Only those that exist for the code to know where it is:

| | js | atm |
|---|---|---|
| current screen     | `state` (Phaser)              | `loop { Play() ; Over() }`  |
| next enemy         | `enemyTime`                   | `loop on 500ms`             |
| next point         | `scoreTime`                   | `loop on 1s`                |
| wait in game over  | `Over.time`                   | `await 800ms`               |
| did the hint fade? | `firstKey`                    | `await :key.dn`, then `Tween` |
| is the enemy alive? | `exists` (Phaser), in 60 sprites | the task exists or not |
| arrows held        | `isDown` (Phaser)             | `keys` (pico)               |
| **written in the game** | **4**                    | **0**                       |

The other state is data: `score` in both, and, in Atmos, `vel` and `step` (the
speed and the image of the walk), which Phaser keeps in the sprite.

## Kit

| Phaser | kit | |
|---|---|---|
| `add.tween(o).to(...).start()` | `await Tween(o, dst, dur)` | same linear interpolation |
| `animations.add`, `play`       | `Animate(o, frames, dur)`  | |
| `body.velocity`                | `Move(o, vel, lim)`        | |
| `body.collideWorldBounds`      | `lim` of `Move`            | |
| `physics.overlap`, one per group | `Collisions(as, bs)`     | event `:collided` instead of a callback |

A tween of Phaser goes on by itself, and tells its end with a callback. `Tween`
is a task: the next line runs when it ends, and it is aborted with who called it.
In `Enemy`, it is the last line, and so the enemy ends with it, while Phaser needs
`outOfBoundsKill`. `Tween` has no easing, delay, yoyo, repeat, or chain: the last
four are sequences and loops.

## Behavior

The same: the sizes, the speeds (300 px/s, rounded to 0.85 of the screen: 297 px/s),
one direction at a time (left, right, up, and down, in this order), the walk at 10
images per second, the enemies each 500ms, and the hint that fades.

Different:

| | lessmilk.com | here |
|---|---|---|
| first enemy, first point | as the game starts | after 500ms, after 1s |
| arrow up, still held from the restart | is ignored, unless the browser repeats the key | moves the player |
| sound of the hit | volume at 10% | full volume |
| score | `score: 0`, smaller, closer to the corner | `score:0` |
