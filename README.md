# pico-lessmilk

The 12 mini games of [atmos-lessmilk](https://github.com/jessicacoliveira/atmos-lessmilk),
by Jéssica Oliveira, ported to the new [Atmos](https://github.com/ia-atmos/lang)
with [env-pico](https://github.com/ia-atmos/env-pico).
The games were originally created by Thomas Palef, in Phaser, for
[lessmilk.com](https://www.lessmilk.com/).

| Game | lessmilk.com |
|---|---|
| `Run`              | [Run](https://www.lessmilk.com/run/) |
| `pixel_war`        | [Pixel War](https://www.lessmilk.com/pixel-war-1/) |
| `box_jump`         | [Box Jump](https://www.lessmilk.com/box-jump/) |
| `man_penguins`     | [Man vs Penguins](https://www.lessmilk.com/man-vs-penguins/) |
| `fill_the_holes`   | [Fill the Holes](https://www.lessmilk.com/fill-the-holes/) |
| `princess_quest`   | [Princess Quest](https://www.lessmilk.com/princess-quest/) |
| `connected`        | [Connected](https://www.lessmilk.com/connected/) |
| `save_the_city`    | [Save the City](https://www.lessmilk.com/save-the-city/) |
| `i_hate_rabbits`   | [I Hate Rabbits](https://www.lessmilk.com/i-hate-rabbits/) |
| `dark_blue`        | [Dark Blue](https://www.lessmilk.com/dark-blue/) |
| `the_three_hearts` | [The Three Hearts](https://www.lessmilk.com/the-three-hearts/) |
| `crazy_snake`      | [Crazy Snake](https://www.lessmilk.com/crazy-snake/) |

Each game is a single `main.atm`, plus the maps in some of them, but in
`Run`, `pixel_war`, and `box_jump` the match, with its tasks, is in `play.atm`,
which `main.atm` imports as a task.
`lib/` has the auxiliary modules `motion`, `tween`, and `easing`, and those
three games have their own, `kit`, with tasks analogous to those of Phaser.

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
| `pixel_war`        |  6000 | 410/600 | 0.05% | 7.00% | 84/84   |
| `box_jump`         |  7600 | 169/380 | 0.02% | 0.52% | 55/55   |
| `man_penguins`     | 12000 |   8/120 | 0.01% | 0.21% | 13/13   |
| `fill_the_holes`   |  2530 |   0/253 | 0.67% | 1.84% | 18/18   |
| `princess_quest`   |  5000 | 418/500 | 0.11% | 0.98% | 24/24   |
| `connected`        | 11400 | 529/570 | 0.04% | 1.89% | 270/270 |
| `save_the_city`    |  4000 | 284/400 | 0.24% | 1.53% | 121/121 |
| `i_hate_rabbits`   |  5200 | 452/520 | 0.03% | 1.02% | 123/123 |
| `dark_blue` (5 levels) | 13000 | 1300/1300 | 0 | 0   | 133/133 |
| `the_three_hearts` |  9000 | 448/450 | 0.01% | 1.13% | 9/9     |
| `crazy_snake`      | 14950 | 727/747 | 0.02% | 1.29% | 55/55   |

A frame is 10ms, but 1ms in `man_penguins`. *Diff* is the percentage of pixels
that differ. All sounds are the same, in the same order, and at most 1 frame
apart, but in `Run` (see below).

Most scripts press random keys, but `crazy_snake` and `the_three_hearts` are
played by a program (`tst/snake.py` and `tst/hearts.py`), up to all the effects
of the first, and to the exit of the second. Some variants change both sides in
the same way to reach what the scripts do not (`tst/scripts/<game>-<variant>.sh`):

| Variant | What | Equal shots | Worst diff | Sounds |
|---|---|--:|--:|--:|
| `dark_blue-end` | no coins: up to the end | 150/160 | 0.01% | 12/12 |
| `fill_the_holes-end` | levels that end alone: up to the end | 0/280 | 11.19% | 16/16 |
| `pixel_war-2` | starts with two shots, and more bonuses, up to three | 173/300 | 0.20% | 47/47 |
| `princess_quest-heart` | the flight with the hearts | 62/300 | 1.02% | 7/7 |
| `princess_quest-spike` | the death on a spike | 83/100 | 0.98% | 10/10 |

The differences that remain:

- `fill_the_holes`, `princess_quest`: texts that are 1 pixel
  apart, or slightly different in size.
- `man_penguins`: 1 pixel, due to rounding.
- `Run`: the hint has another font size (that of lessmilk.com). The enemies come
  from out of the screen and leave it, as in lessmilk.com, and not from border to
  border: `tst/scripts/Run.sh` changes the original in the same way.
  With two arrows held, one prevails, as in lessmilk.com: left, right, up, and
  down, in this order; the original ignores the second one.
  The player alternates its two images 10 times per second while it moves, as in
  lessmilk.com; the original changes the image only at each key.
  The arrow up that restarts the game also moves the new player while it is held,
  so that the second match differs, and its end comes 114 frames apart.
- `pixel_war`: as in lessmilk.com, what falls comes from out of the screen, the
  final screen waits 800ms before it accepts the key, a hit on the ship does not
  end its shots, an enemy takes only one shot, and the ship always returns to its
  line. The ship also shoots while the key is held, moves at 360 px/s (350 there),
  has kicks close to those of lessmilk.com, and the bullets change their image each
  250ms.
  The original does not:
  `tst/scripts/pixel_war.sh` changes it in the same way. The particles born above
  the screen may fall into it; in the original they end at once.
  With both arrows held, left prevails; the original ignores the second one. The
  ship moves 1 frame after the key, which may turn into a hit, or not, during a
  kick; the script has a seed with no such case. The final screen comes 1 frame
  later: the 7.00% are from a screenshot in that frame.
  From 2000 points on, the original hangs, as the wait between two bullets gets
  to 0; the port creates one per frame, up to 25 at a time, as lessmilk.com.
- `box_jump`: as in lessmilk.com, a key that is held jumps again at the ground. In
  the original, each jump takes a new press, up to 120ms before the ground.
  The player also lands exactly at the ground, and the final screen says "and died
  2 times", and not "and died #2'times". The cubes use `cube.png`; they and the
  particles have the size of their image. `tst/scripts/box_jump.sh` changes the
  original in the same way; its keys clear the 20 levels.
- Rotated or flipped images that cross the borders of the screen: env-pico now
  clips them after the rotation, while the original shows the wrong part.
- `Run`, `pixel_war`, `box_jump`: the texts have smooth edges, as in a browser; the
  comparison is without them.
- `Run`, `pixel_war`: the sizes are those of the images, as in lessmilk.com, and
  the other numbers are round, such as the heights of the texts. The scripts put
  them in the original too.
- `Run`, `pixel_war`, `box_jump`: the lines of the final screen are one right below
  the other, around the center, as in lessmilk.com. The scripts put them so in the
  original too.
- `save_the_city`: after the first explosion, the original leaves the scene 1
  pixel off; the port restores it.
- `connected`, `fill_the_holes`: the particles of the final screen, and the tiles
  that slide away at the end of a level, are 1 frame
  ahead.
- `crazy_snake`, `the_three_hearts`: the texts of the menus as they appear.

The original `fill_the_holes` breaks at level 8, whose hint is empty; the port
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
| `pixel_war`        | each hit counts; the enemies are hit in half of their height | no hits in the 200ms of the kick; in the whole height |
| `fill_the_holes`   | boxes at 300 px/s | 400 px/s |
| `princess_quest`   | walks at 300 px/s; platforms at 120 px/s | 281 px/s; 112 px/s |
| `man_penguins`     | 200 px/s on the ground, 150 px/s in the air | 160 px/s |
| `dark_blue`        | 250 px/s on the ground, 200 px/s in the air | 300 px/s |
| `the_three_hearts` | the player slows down as the camera moves | same speed |
| `crazy_snake`      | spins with no end from 50 points on | from 45 on |
| `i_hate_rabbits`   | buttons to share the score | none |

To reproduce both comparisons:

```
tst/setup.sh                # gets the originals into build/ref
tst/compare.sh -v Run       # results in build/cmp/Run
tst/web.sh Run
tst/side.py Run 100 300     # build/cmp/Run/side.png
```
