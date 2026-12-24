# Run: Atmos and Phaser

A comparison of the game in Atmos (`main.atm` and `play.atm`, with the tasks of
`kit.atm`) with the original of [lessmilk.com](https://www.lessmilk.com/run/), in
Phaser 1.1.3.

How it was measured:

- The original is only available minified, together with Phaser: the game was
  taken out of it and indented again, so that tokens say more than lines.
- Lines do not count comments and empty lines. Tokens do not count comments nor
  the `;` of JavaScript. `:key.dn` and `500ms` are one token each.
- Not counted: Phaser, on one side, and `kit.atm`, on the other (93 lines, 549
  tokens).

## Size

| Part | Lines: js | atm | Tokens: js | atm |
|---|--:|--:|--:|--:|
| player     |  22 |  29 |  291 |  277 |
| enemies    |  44 |  20 |  394 |  326 |
| score      |  11 |   9 |   73 |   59 |
| hint       |  12 |  10 |  111 |   65 |
| collisions |   5 |   3 |   62 |   19 |
| game over  |  16 |  22 |  142 |  135 |
| **whole game** | **149** | **133** (-11%) | **1365** | **1103** (-19%) |

The whole game also has what is in no part, such as the window and the images.

### Where Atmos is shorter

| Excerpt | Lines: js | atm | Tokens: js | atm | |
|---|--:|--:|--:|--:|--:|
| change of screens         |  9 | 4 |  90 | 15 | -83% |
| wait in the game over     |  3 | 2 |  56 | 10 | -82% |
| pool and birth of enemies |  8 | 3 |  94 | 29 | -69% |
| hint that fades           |  7 | 2 |  62 | 24 | -61% |
| from arrows to speed      | 15 | 8 | 169 | 94 | -44% |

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

| Excerpt | Lines: js | atm | Tokens: js | atm | |
|---|--:|--:|--:|--:|--:|
| texts of the game over | 6  | 18 |  46 | 119 | +159% |
| walls of the player    | 1  | 5  |   9 |  55 | +511% |
| sides of the enemies   | 22 | 8  | 158 | 180 | +14%  |

They are all about data, or about what Phaser gives ready:

- texts: a single string with `\n`, against four tables, each with its `rect`
- walls: `collideWorldBounds = true`, against the limits of each axis (`lim`)
- sides: `x = rand(w)`, against two pairs `[x=..., y=math.random()]` per side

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
