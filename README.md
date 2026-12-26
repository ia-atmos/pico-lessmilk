# pico-lessmilk

The 12 mini games of [atmos-lessmilk](https://github.com/jessicacoliveira/atmos-lessmilk),
by Jéssica Oliveira, ported to the new [Atmos](https://github.com/ia-atmos/lang)
with [env-pico](https://github.com/ia-atmos/env-pico).
The games were originally created by Thomas Palef, in Phaser, for
[lessmilk.com](https://www.lessmilk.com/).

| Game | lessmilk.com |
|---|---|
| `Run`              | [Run](https://www.lessmilk.com/run/) |
| `War`              | [Pixel War](https://www.lessmilk.com/pixel-war-1/) |
| `Jump`             | [Box Jump](https://www.lessmilk.com/box-jump/) |
| `Penguins`         | [Man vs Penguins](https://www.lessmilk.com/man-vs-penguins/) |
| `Holes`            | [Fill the Holes](https://www.lessmilk.com/fill-the-holes/) |
| `Princess`         | [Princess Quest](https://www.lessmilk.com/princess-quest/) |
| `Connected`        | [Connected](https://www.lessmilk.com/connected/) |
| `City`             | [Save the City](https://www.lessmilk.com/save-the-city/) |
| `Rabbits`          | [I Hate Rabbits](https://www.lessmilk.com/i-hate-rabbits/) |
| `Blue`             | [Dark Blue](https://www.lessmilk.com/dark-blue/) |
| `Hearts`           | [The Three Hearts](https://www.lessmilk.com/the-three-hearts/) |
| `Snake`            | [Crazy Snake](https://www.lessmilk.com/crazy-snake/) |

Each game is a single `main.atm`, plus the maps in some of them, but in
`Run`, `War`, `Jump`, `Rabbits`, and `City` the match, with its tasks, is in
`play.atm`, which `main.atm` imports as a task. In `City`, so is the final screen
(`over.atm`). The window, the images, the sounds, and the levels of those five
are in `res.atm`.
`lib/` has the auxiliary modules `motion`, `tween`, and `easing`, and those
five games have their own, `kit`, with tasks analogous to those of Phaser.
`js/` has the originals of the same five in JavaScript, adapted for the comparison;
they are not under the license of this repository (see `js/README.md`).

## Run

Clone `ia-atmos/lang` and `ia-atmos/env-pico` into `../ia-atmos/` (see
`main.cfg`), build `lang`, and then:

```
cd Run
../../ia-atmos/lang/atmos main
```

## Comparison with atmos-lessmilk

`tst/compare.sh` runs the original (unchanged, in the old Atmos) and the port
with the same script of keys and mouse, the same clock, and the same random
numbers. It compares the screenshots and the sounds:

| Game | Frames | Equal shots | Mean diff | Worst diff | Sounds |
|---|--:|--:|--:|--:|--:|
| `Run`              |  4000 | 294/400 | 0.51% | 8.34% | 3/3     |
| `War`              |  6000 | 320/600 | 0.05% | 7.00% | 84/84   |
| `Jump`             |  7600 | 169/380 | 0.02% | 0.52% | 55/55   |
| `Penguins`         | 12000 |   8/120 | 0.01% | 0.21% | 13/13   |
| `Holes`            |  2530 |   0/253 | 0.67% | 1.84% | 18/18   |
| `Princess`         |  5000 | 418/500 | 0.11% | 0.98% | 24/24   |
| `Connected`        | 11400 | 529/570 | 0.04% | 1.89% | 270/270 |
| `City`             |  4000 | 351/400 | 0.02% | 1.62% | 110/110 |
| `Rabbits`          |  5200 | 444/520 | 0.03% | 2.88% | 113/113 |
| `Blue` (5 levels) | 13000 | 1300/1300 | 0 | 0   | 133/133 |
| `Hearts`           |  9000 | 448/450 | 0.01% | 1.13% | 9/9     |
| `Snake`            | 14950 | 727/747 | 0.02% | 1.29% | 55/55   |

A frame is 10ms, but 1ms in `Penguins`. *Diff* is the percentage of pixels
that differ. All sounds are the same, in the same order, and at most 1 frame
apart, but in `Run` (see below).

Most scripts press random keys, but `Snake` and `Hearts` are
played by a program (`tst/snake.py` and `tst/hearts.py`), up to all the effects
of the first, and to the exit of the second. Some variants change both sides in
the same way to reach what the scripts do not (`tst/scripts/<game>-<variant>.sh`):

| Variant | What | Equal shots | Worst diff | Sounds |
|---|---|--:|--:|--:|
| `Blue-end`      | no coins: up to the end | 150/160 | 0.01% | 12/12 |
| `Holes-end`          | levels that end alone: up to the end | 0/280 | 11.19% | 16/16 |
| `War-2`       | starts with two shots, and more bonuses, up to three | 125/300 | 0.20% | 47/47 |
| `Princess-heart`       | the flight with the hearts | 62/300 | 1.02% | 7/7 |
| `Princess-spike`       | the death on a spike | 83/100 | 0.98% | 10/10 |

The differences that remain:

- `Holes`, `Princess`: texts that are 1 pixel
  apart, or slightly different in size.
- `Penguins`: 1 pixel, due to rounding.
- `Run`: the hint has another font size (that of lessmilk.com). The enemies come
  from out of the screen and leave it, as in lessmilk.com, and not from border to
  border: `tst/scripts/Run.sh` changes the original in the same way.
  With two arrows held, one prevails, as in lessmilk.com: left, right, up, and
  down, in this order; the original ignores the second one.
  The player alternates its two images 10 times per second while it moves, as in
  lessmilk.com; the original changes the image only at each key.
  The arrow up that restarts the game also moves the new player while it is held,
  so that the second match differs, and its end comes 114 frames apart.
- `War`: as in lessmilk.com, what falls comes from out of the screen, the
  final screen waits 800ms before it accepts the key, a hit on the ship does not
  end its shots, an enemy takes only one shot, and the ship always returns to its
  line. The ship also shoots while the key is held, moves at 360 px/s (350 there),
  has kicks close to those of lessmilk.com, and the bullets change their image each
  250ms.
  The original does not:
  `tst/scripts/War.sh` changes it in the same way. The particles born above
  the screen may fall into it; in the original they end at once.
  With both arrows held, left prevails; the original ignores the second one. The
  ship moves 1 frame after the key, which may turn into a hit, or not, during a
  kick; the script has a seed with no such case. The final screen comes 1 frame
  later: the 7.00% are from a screenshot in that frame.
  From 2000 points on, the original hangs, as the wait between two bullets gets
  to 0; the port creates one per frame, up to 25 at a time, as lessmilk.com.
- `Jump`: as in lessmilk.com, a key that is held jumps again at the ground. In
  the original, each jump takes a new press, up to 120ms before the ground.
  The player also lands exactly at the ground, and the final screen says "and died
  2 times", and not "and died #2'times". The cubes use `cube.png`; they and the
  particles have the size of their image. `tst/scripts/Jump.sh` changes the
  original in the same way; its keys clear the 20 levels.
- Rotated or flipped images that cross the borders of the screen: env-pico now
  clips them after the rotation, while the original shows the wrong part.
- `Run`, `War`, `Jump`, `Rabbits`, `City`: the texts have smooth edges, as in a browser; the
  comparison is without them.
- `Run`, `War`: the sizes are those of the images, as in lessmilk.com, and
  the other numbers are round, such as the heights of the texts. The scripts put
  them in the original too.
- `Run`, `War`, `Jump`: the lines of the final screen are one right below
  the other, around the center, as in lessmilk.com. The scripts put them so in the
  original too.
- `Rabbits`: as in lessmilk.com, the distances of the rabbits and of the enemy,
  the circle over their feet, the places and sizes of the texts, the fade of the
  hint, and a final screen that waits 500ms before it accepts the key.
  `tst/scripts/Rabbits.sh` changes the original in the same way. A key pressed
  while the rabbits arrive is ignored; in the original it wastes the turn of a
  rabbit, so that the script presses none. The 2.88% are from the frame in which
  the rabbits of a turn are born, when the original shows them already in place.
- `City`: as in lessmilk.com, the sentences are centered; the bomb starts out of the
  screen; a letter that leaves the screen is lost, and one that arrives waits for the
  bomb; the explosion grows from 30%, on the ground of the city; and the shake, the
  places of the texts, and the times of the final screen.
  `tst/scripts/City.sh` changes the original in the same way. It also restores the
  scene after the explosion, which the original leaves 1 pixel off. The 1.62% are
  from the explosion, which is now behind the city, as in lessmilk.com.
- `Connected`, `Holes`: the particles of the final screen, and the tiles
  that slide away at the end of a level, are 1 frame
  ahead.
- `Snake`, `Hearts`: the texts of the menus as they appear.

The original `Holes` breaks at level 8, whose hint is empty; the port
does not.

## Comparison with lessmilk.com

`tst/web.sh` runs the originals in Phaser with the same scripts, in Chromium,
with a virtual clock. `tst/side.py` puts the three versions side by side.
A comparison by pixels makes no sense here, since the physics and the use of
random numbers differ, so that the games diverge after some seconds.
[Run/README.md](Run/README.md) compares the code of `Run` in both: size, control
variables, `kit`, and behavior.

The ports follow atmos-lessmilk, whose rules differ from the Phaser ones in:

| Game | lessmilk.com | here |
|---|---|---|
| `War`              | each hit counts; the enemies are hit in half of their height | no hits in the 200ms of the kick; in the whole height |
| `Holes`            | boxes at 300 px/s | 400 px/s |
| `Princess`         | walks at 300 px/s; platforms at 120 px/s | 281 px/s; 112 px/s |
| `Penguins`         | 200 px/s on the ground, 150 px/s in the air | 160 px/s |
| `Blue`             | 250 px/s on the ground, 200 px/s in the air | 300 px/s |
| `Hearts`           | the player slows down as the camera moves | same speed |
| `Snake`            | spins with no end from 50 points on | from 45 on |
| `Rabbits`          | buttons to share the score | none |

To reproduce both comparisons:

```
tst/setup.sh                # gets the originals into build/ref
tst/compare.sh -v Run       # results in build/cmp/Run
tst/web.sh Run
tst/side.py Run 100 300     # build/cmp/Run/side.png
```

## The code: JavaScript and Atmos

The originals of `js/`, adapted, against the versions in Atmos (js / atm).
Neither Phaser nor `kit.atm` counts.

### Summary

| Metric | js | atm | |
|---|--:|--:|--:|
| **Size** | | | |
| tokens, without `res` | 4588 | 4509 | -2% |
| tokens, only `res` | 2149 | 2190 | +2% |
| tokens, with `res` | 6737 | 6699 | -1% |
| lines, without `res` | 625 | 666 | +7% |
| lines, only `res` | 188 | 179 | -5% |
| lines, with `res` | 813 | 845 | +4% |
| **State** | | | |
| control variables | 21 | 1 | -95% |
| functions that use each one, on average | 2.3 | - | |
| names seen in the whole match | 64 | 22 | -66% |
| **Conditions** | | | |
| without `until` | 46 | 15 | -67% |
| with `until` | 46 | 29 | -37% |
| that read the state of the screen | 29 | 8 | -72% |
| that read only local state | 8 | 13 | +63% |
| that read the keyboard | 9 | 8 | -11% |
| **Behavior** | | | |
| variables used by more than one function | 75 of 165 (45%) | 33 of 128 (26%) | -43% |
| functions per variable, on average | 1.7 | 1.4 | -18% |
| operations of lifetime by hand | 30 | 0 | -100% |
| callbacks | 23 | 2 | -91% |

Each group is explained below.

### Size

`res` is `res.js` and `res.atm`, which hold the same: the window, the colors, the font,
the images, the sounds, the sentences, and the levels.
The rule for the tokens is in [Run/README.md](Run/README.md), which compares `Run`
with the original as it was published, and so has other numbers.

| Tokens | without `res` | | only `res` | | with `res` | |
|---|--:|--:|--:|--:|--:|--:|
| `Run` | 803 / 786 | -2% | 125 / 170 | +36% | 928 / 956 | +3% |
| `War` | 1017 / 1157 | +14% | 197 / 207 | +5% | 1214 / 1364 | +12% |
| `Jump` | 757 / 715 | -6% | 1117 / 1126 | +1% | 1874 / 1841 | -2% |
| `Rabbits` | 1125 / 970 | -14% | 503 / 466 | -7% | 1628 / 1436 | -12% |
| `City` | 886 / 881 | -1% | 207 / 221 | +7% | 1093 / 1102 | +1% |
| **total** | **4588 / 4509** | **-2%** | **2149 / 2190** | **+2%** | **6737 / 6699** | **-1%** |

| Lines | without `res` | | only `res` | | with `res` | |
|---|--:|--:|--:|--:|--:|--:|
| `Run` | 103 / 102 | -1% | 22 / 28 | +27% | 125 / 130 | +4% |
| `War` | 149 / 188 | +26% | 30 / 28 | -7% | 179 / 216 | +21% |
| `Jump` | 112 / 108 | -4% | 54 / 50 | -7% | 166 / 158 | -5% |
| `Rabbits` | 148 / 145 | -2% | 41 / 34 | -17% | 189 / 179 | -5% |
| `City` | 113 / 123 | +9% | 41 / 39 | -5% | 154 / 162 | +5% |
| **total** | **625 / 666** | **+7%** | **188 / 179** | **-5%** | **813 / 845** | **+4%** |

#### Examples

Tokens, where Atmos is shorter: the wait in the final screen of `Run`
(19 tokens / 12).

```
// js
this.readyTime = this.time.now + 800;                                       // create
if (this.time.now > this.readyTime && this.cursor.up.isDown) this.game.state.start("Play");     // update
```

```
;; atm
await 800ms
await :key.dn &[key=:Arrow.Up]
```

Tokens, where Atmos is longer: the walls of `Run`, which Phaser has ready
(3 / 46).

```
// js
this.player.body.collideWorldBounds = true;
```

```
;; atm
val lim = [
    x = [pub.rect.w/2, 1 - (pub.rect.w/2)],
    y = [pub.rect.h/2, 1 - (pub.rect.h/2)],
]
spawn kit.Move(pub.rect, vel, lim)
```

Lines: the score of `War` (5 lines / 8). The tables with one field per line
are what makes Atmos longer.

```
// js
this.scoreLabel = this.add.text(10, 10, "0", style(30));     // create
...
addScore: function(n) {
    score += n;
    this.scoreLabel.content = score;
}
```

```
;; atm
pin label = spawn kit.Text <- [
    text = "0",
    rect = &['%', x=0.1, y=0.05, h=0.07],
]
loop _, n on :score {
    set score += n
    emit @label :text, to.string(score)
}
```

`res`: an image with many frames and a sound, in `Run` (2 lines / 7).

```
// js
this.load.spritesheet("player", "images/player.png", 20, 24);
this.load.audio("hit", "sounds/hit.wav");
```

```
;; atm
player = pico.layer.images &[
    path  = "media/player.png",
    sheet = ['#', w=2, h=4],
],
...
sounds = &[
    hit = "media/hit.wav",
],
```

### Control variables

Only those that exist for the code to know where it is: clocks, flags, and
indexes. The data of the game (`score`, `lives`, `evolution`) does not count.

| | js | atm |
|---|---|---|
| `Run`     | 3: `enemyTime`, `scoreTime`, `readyTime` | 0 |
| `War`     | 5: `fireTime`, `enemyTime`, `bulletTime`, `bonusTime`, `readyTime` | 0 |
| `Jump`    | 4: `started`, `alive`, `rotation`, `level` | 1: `init` |
| `Rabbits` | 5: `turned`, `level`, `jumped`, `enter`, `readyTime` | 0 |
| `City`    | 4: `held`, `dead`, `i`, `level` | 0 |
| **total** | **21** | **1** |

In Atmos, this state is the point of the code where the task is. The time between
two shots of `War`, for instance, is a variable in three functions, or an `await`:

```
// js
this.fireTime = 0;                                                         // create
if (this.cursor.up.isDown && this.time.now > this.fireTime) this.fire();   // update
this.fireTime = this.time.now + 300;                                       // fire
```

```
;; atm
loop {
    ::ready::
    await :clock until pico.get.keyboard().keys[:Arrow.Up]
    ...                                     ;; shoots
    await Kick(pub.rect, 0.86, 50ms)        ;; 100ms
    await 200ms
}
```

- In `Rabbits`, the label `::ready::`, which `r ?? ::ready::` tests, has the role of
  `jumped` and `enter`, but nothing has to update it.
- The index of a loop (`loop i, level in R.levels`) does not count, since only the
  loop updates it.

### Structure

| | js | atm |
|---|--:|--:|
| functions that use each control variable, on average | 2.3 | - |
| names seen in the whole match | 64 | 22 |
| conditions | 46 | 15 |
| conditions, with each `until` | 46 | 29 |

- Names: the fields of `Play`, 11 of which are sounds, and the variables of the
  outermost block of `play.atm`. Tasks and functions do not count.
- Conditions: each `if`, and each branch of `ifs` with a condition.

By game:

| | names: js | atm | conditions: js | atm | with `until` |
|---|--:|--:|--:|--:|--:|
| `Run`     | 7  | 3 | 7  | 5 | 5 |
| `War`     | 20 | 9 | 11 | 3 | 7 |
| `Jump`    | 13 | 4 | 9  | 4 | 9 |
| `Rabbits` | 10 | 3 | 8  | 2 | 4 |
| `City`    | 14 | 3 | 11 | 1 | 4 |

#### Examples

Names seen in the whole match: the text of the lives, in `War`. In Phaser, it is a
field, since one function creates it and another one changes it. In Atmos, it is only
seen in the branch of the `par` that shows it.

```
// js
this.livesLabel = this.add.text(w - 25, 10, this.lives, style(30));     // create
this.livesLabel.content = this.lives;                                   // playerHit
```

```
;; atm
} with {
    ;; the lives
    pin label = spawn kit.Text <- [
        text = to.string(lives),
        rect = &['%', x=0.9, y=0.05, h=0.07],
    ]
    loop on :hit {
        set lives -= 1
        emit @label :text, to.string(lives)
    }
```

Conditions, without `until`: some are the same in both, as the empty places of a level
of `Jump`:

```
// js
if (k == 0) return;
```

```
;; atm
if k != 0 {
    spawn @cubes Cube(j, R.kinds[k])
}
```

and others are not needed in Atmos, as the time for the next enemy of `War`:

```
// js
if (this.time.now > this.enemyTime) this.newEnemy();
```

```
;; atm
loop on 250ms {
    spawn @enemies Enemy()
}
```

Conditions, with `until`: the end of the match in `War`, which is an `if` in Phaser and
an `until` in Atmos.

```
// js
if (this.lives == 0) this.game.state.start("Over");
```

```
;; atm
await :hit until (lives == 0)
```

### What the conditions read

The same conditions, with each `until`, by the widest scope of what they read:

- screen: the state of the whole screen (a field of `this`, or a variable of the
  outermost block of a file), which any function or task may change
- local: only of the task, the function, or the loop, or an object received
- keyboard: comes from the library

| | js: screen | local | keyboard | atm: screen | local | keyboard |
|---|--:|--:|--:|--:|--:|--:|
| `Run`     | 3 | 0 | 4 | 0 | 1 | 4 |
| `War`     | 6 | 2 | 3 | 1 | 3 | 3 |
| `Jump`    | 6 | 2 | 1 | 2 | 6 | 1 |
| `Rabbits` | 5 | 3 | 0 | 2 | 2 | 0 |
| `City`    | 9 | 1 | 1 | 3 | 1 | 0 |
| **total** | **29** | **8** | **9** | **8** | **13** | **8** |
| | 63% | 17% | 20% | 28% | 45% | 28% |

#### Examples

Screen in both: the first jump of `Jump`.

```
// js
if (!this.started) {
    this.started = true;
```

```
;; atm
if init {
    set init = false
```

Screen in Phaser, and local in Atmos: the end of a level of `Jump`.

```
// js: this.player, in update
if (this.player.x >= w - 60) this.nextLevel();
```

```
;; atm: the rectangle of the task Player itself
await :clock until pub.rect.x >= 0.95
```

Keyboard: the arrows of `War`, which are much the same.

```
// js
if (this.cursor.left.isDown) this.player.body.velocity.x = -350;
else if (this.cursor.right.isDown) this.player.body.velocity.x = 350;
```

```
;; atm
set vel.x = ifs {
    keys[:Arrow.Left]  => -1.2
    keys[:Arrow.Right] =>  1.2
    else => 0
}
```

In `Rabbits`, `r ?? ::ready::` counts as local, since `r` is of the loop, but it
reads the state of another task.

### Functions per variable

In how many functions each variable is used: to understand a variable, one has to
read all of them. In Atmos, each task, each `spawn { }`, and each branch of `par`
counts as a function. The number of the level of `Jump`, for instance, is a field in
three functions, or the index of a loop:

```
// js
this.level = 0;                                         // create
this.level += 1;                                        // nextLevel
levels[this.level].forEach(function(k, i) {             // newLevel
```

```
;; atm
loop i, level in R.levels {
```

| | js: variables | in 2 or more | in 3 or more | atm: variables | in 2 or more | in 3 or more |
|---|--:|--:|--:|--:|--:|--:|
| `Run`     | 22 | 10 | 4  | 23 | 2  | 0 |
| `War`     | 44 | 25 | 11 | 35 | 15 | 5 |
| `Jump`    | 27 | 15 | 5  | 20 | 4  | 1 |
| `Rabbits` | 44 | 11 | 3  | 23 | 5  | 2 |
| `City`    | 28 | 14 | 5  | 27 | 7  | 3 |
| **total** | **165** | **75** | **28** | **128** | **33** | **11** |

They are the fields of `this`, the globals, the local variables, and the parameters,
and, in Atmos, `pub` as one variable per task. `res` and what belongs to the
libraries do not count.

The distance in lines from the first to the last use of each variable is not here,
since it depends on the order of the functions: the best one found for the
JavaScript takes the average from 27 to 18 lines, against 21 in Atmos, as it is.

### Lifetime by hand

The operations that make an object of the game start or end: `getFirstExists`,
`getFirstDead`, `reset`, `kill`, `outOfBoundsKill`, `stop` (of a tween), and the
fields `alive` and `visible`. A shot of `War`, for instance, takes a dead sprite of
the group, revives it, and dies in two other places:

```
// js
group.setAll("outOfBoundsKill", true);                  // newGroup: dies out of the screen
var fire = this.fires.getFirstExists(false);            // fire: takes a dead one
fire.reset(this.player.x + this.player.width * dx - fire.width / 2, this.player.y - fire.height);    // fire: revives it
fire.kill();                                            // enemyHit: dies with a hit
```

In Atmos, the shot is a task, whose body has its whole life. It dies as the body
ends, and what it started (the image and the movement) dies with it:

```
;; atm
val task Shot :Shot (x, y) {
    ...
    spawn kit.Sprite(pub, R.fire)
    spawn kit.Move(pub.rect, &[y=-1])
    par :any {
        await kit.Out(pub.rect)
    } with {
        await :collided
    }
}
```

| | js | atm |
|---|--:|--:|
| `Run`     | 3  | 0 |
| `War`     | 13 | 0 |
| `Jump`    | 7  | 0 |
| `Rabbits` | 4  | 0 |
| `City`    | 3  | 0 |
| **total** | **30** | **0** |

What only creates a group (`createMultiple`, `tasks`) does not count, nor does the
change of screens.

### Callbacks

The functions handed over to be called later, or by a loop, with the object that is
their `this`: 3 in `Run`, 5 in `War`, 3 in `Jump`, 8 in `Rabbits`, and 4 in `City`.
In Atmos, they are the 2 filters of events of `War`
(`loop on :collided until \(_, obj) { obj ?? :Bonus }`).

What happens as a bonus of `War` is taken, for instance, is a function handed over to
Phaser, or the next lines of the task of the bonus:

```
// js
this.physics.overlap(this.player, this.bonuses, this.takeBonus, null, this);     // update
...
takeBonus: function(player, bonus) {
    bonus.kill();
    this.bonusSound.play();
```

```
;; atm
await :collided
pico.output.sound(R.sounds.bonus)
emit @game :score, 100
```
