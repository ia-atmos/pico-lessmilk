# Run: Atmos and Phaser

A comparison of the game in Atmos (`main.atm`, `play.atm`, and `res.atm`, with the
tasks of `kit.atm`) with the original of [lessmilk.com](https://www.lessmilk.com/run/), in
Phaser 1.1.3.

How it was measured:

- The original is only available minified, together with Phaser: the game was
  taken out of it and indented again, so that tokens say more than lines.
- What the game has only in the original is taken out of it before the count: the
  loading screen (the images, the sounds, and the color of the window stay) and the
  volume of the sounds.
- Lines do not count comments and empty lines.
- Tokens are counted by a single rule for both languages, which knows nothing about
  their operators:
    - letters and digits in sequence are one (`this`, `300ms`, `1.1`), and so are
      names joined by dots (`this.cursor.up`)
    - each of `( ) [ ] { }` is one
    - other symbols in sequence are one (`+=`, `<--`), but a prefix (one of
      `: - & ! # @`), next to what comes after it, starts another
    - in a string, each quote is one, and so is each special character (`\n`,
      `$`, `{`, and `}`), and each text between them
    - `;`, spaces, and comments do not count

```
score += 10                         score  +=  10                                     3
if (this.cursor.up.isDown)          if ( this.cursor.up.isDown )                      4
await :key.dn &[key=:Arrow.Up]      await : key.dn & [ key = : Arrow.Up ]            10
"game over\n\nscore: " + score      "  game over  \n  \n  score:  "  +  score              8
```

- Not counted: Phaser, on one side, and `kit.atm`, on the other (93 lines, 468
  tokens).

## Size

| Part | Lines: js | atm | Tokens: js | atm | |
|---|--:|--:|--:|--:|--:|
| player     | 22 | 28 | 163 | 226 | +39% |
| enemies    | 44 | 20 | 304 | 271 | -11% |
| score      | 11 | 9 | 55 | 62 | +13% |
| hint       | 12 | 12 | 77 | 74 | -4% |
| collisions | 5 | 3 | 40 | 17 | -57% |
| game over  | 16 | 15 | 108 | 74 | -31% |
| **whole game** | **135** | **130** | **918** | **956** | **+4%** |

The whole game also has what is in no part, such as the window and the images.

### Where Atmos is shorter

| Excerpt | Lines: js | atm | Tokens: js | atm | |
|---|--:|--:|--:|--:|--:|
| change of screens         | 7 | 4 | 50 | 15 | -70% |
| pool and birth of enemies | 8 | 3 | 66 | 25 | -62% |
| wait in the game over     | 3 | 2 | 24 | 12 | -50% |
| hint that fades           | 7 | 2 | 36 | 24 | -33% |

They are about time, sequence, and lifetime. In the wait of the game over, Phaser
needs two functions, and a variable between them:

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
| walls of the player    | 1 | 5 | 3 | 39 | +1200% |
| side where an enemy is born | 22 | 8 | 142 | 156 | +10% |
| from arrows to speed   | 15 | 8 | 75 | 78 | +4% |

Phaser gives the walls ready: `collideWorldBounds = true`, against the limits of
each axis (`lim`). The sides are a table of rectangles, in fewer lines, but with
more symbols than the assignments of Phaser.

The texts of the game over are the same (55 tokens in both): `pico.get.lines`
places the lines as Phaser does with a string with `\n`.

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
