# The originals, adapted

The JavaScript of five games of [lessmilk.com](https://www.lessmilk.com/), in
Phaser 1.1.3, adapted for the comparison with the versions in Atmos.

**These files are not under the MIT license of this repository.**
They derive from the games below, whose author is that of lessmilk.com, and all
the rights over the original code are of the author. The files of the originals
come with no license.

| Directory | Original |
|---|---|
| `Run`     | [Run](https://www.lessmilk.com/run/) |
| `War`     | [Pixel War](https://www.lessmilk.com/pixel-war-1/) |
| `Jump`    | [Box Jump](https://www.lessmilk.com/box-jump/) |
| `Rabbits` | [I Hate Rabbits](https://www.lessmilk.com/i-hate-rabbits/) |
| `City`    | [Save the City](https://www.lessmilk.com/save-the-city/) |

Each game has two files, as in Atmos:

- `res.js`: the window, the color, the images, the sounds, the texts, and the
  levels (`res.atm`)
- `game.js`: the game (`main.atm`, `play.atm`, and `over.atm`)

What changes from the originals:

- The loading screens, the buttons of Twitter, the volumes of the sounds, and the
  images with no use are out.
- The code with no use or repeated is out, and it follows the idioms of Phaser.

The games play the same: with the same keys and the same random numbers, the
screens and the sounds are those of the originals, except for the fade of the
hints and the phase of some animations.

To run them, a page loads Phaser 1.1.3, `res.js`, and `game.js`, in this order,
next to the directories `images/` and `sounds/` of the original, which are not
here.
