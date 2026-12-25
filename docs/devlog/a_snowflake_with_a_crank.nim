## devlog: 25 Dec 2026 AR side.17 | A snowflake with a crank | A snow crystal that grows as you turn a crank, on a screen of black and white pixels. The same code runs in this page and on a Playdate, a small game console, and the crystal is NumPy's to the last bit.
## kind: side
import std/[json, math, strformat, strutils]
import nimib
import ../blocks
import data/a_snowflake_with_a_crank/[check, still]

nbInit
nb.usePost(toc = false)      # the crank comes first, then the contents
let measured = parseFile(docsDir / "devlog" / "data" / "how_small_can_nimarray_get" / "measured.json")["crystal"]
proc millions(dtype: string): string = formatFloat(measured[dtype]["instructions"].getFloat / 1e6, ffDecimal, 1)
nb.builtWith("docs/devlog/data/how_small_can_nimarray_get/start.c", "What an emulated processor needs before a program starts, and the counters this post reads.")

nbText: """
Turn the crank with your finger, or with the mouse. Each bit of a turn is a moment in the life of a snow crystal, and the crystal belongs to the name on the screen.
"""

nbInteractive("crank", still(grownTo("nimarray", 4000)), """
**The arrows** change the name, **A** makes one up, and **B** shows the water in the air: watch the dark ring grow around the ice, where the crystal has drunk it.
""")
nbAppScript("data/a_snowflake_with_a_crank/app.nim")

nbText: """
It is [nimarray](../../) that grows it, in this page. The code was written for a [Playdate](https://play.date): a small console by Panic with a black and white screen, two buttons and a real crank.
A crank is a good way to grow something. You feel that time passes because you make it pass.
"""

nbToc("Contents")

nbText: &"""
## A crystal in two rules

The model is Clifford Reiter's, from [a paper of 2005](https://webbox.lafayette.edu/~reiterc/mvp/sfn/index.html). The floor is made of six-sided tiles, each with a little water. A tile with one unit of water or more is ice, and one tile in the middle starts as ice.

1. **Ice, and every tile that touches ice, keeps its water** and gets a little more.
2. **All other water spreads**, each tile sharing with its six neighbours.

With arrays, a step is a sum over neighbours and a few choices:

""" & codeOf("crystal.nim", "around", "grow") & """

The name is a seed. nimarray's random numbers are NumPy's, so a name draws the same weather everywhere, and grows the same crystal here, on a console and in Python.

## A screen with no grey

The screen has 400 by 240 pixels, and each is black or white. That makes a problem. Ice that holds more water should look whiter, and there is no such thing as whiter.

The way out is old, from printed newspapers: **more white dots or fewer**. Take a square of four by four pixels and number them, in an order that spreads neighbours apart:

```text
 0  8  2 10
12  4 14  6
 3 11  1  9
15  7 13  5
```

To show a grey of 6 sixteenths, make a pixel white where its number is under 6. The square repeats over the whole screen. From a distance the eye sees grey. It is called ordered dithering, and the square carries the name of Bryce Bayer.

nimarray works out the shade of every tile, again with a choice and no loop:

""" & codeOf("screen.nim", "shadesOf") & """

And each pixel asks which tile it is in. A tile is 2 pixels wide, each row of tiles starts half a tile further right, and rows are the square root of 3 pixels apart, which is why six arms come out equal:

""" & codeOf("screen.nim", "paint")

nbSvg(still(grownTo("Pietro", 4000)), "The crystal of *Pietro*, pixel by pixel as the console shows it.")
nbSvg(still(grownTo("Nim", 700), air = true), "The crystal of *Nim* after 700 steps, with button B held: the dots are water in the air, and around the ice there is less of it.")

nbHowMade """
The pictures are the bits that go to the console's screen, turned into SVG with a dash for each run of white pixels:
""" & codeOf("still.nim", "still") & """

**References**: Clifford A. Reiter, *A Local Cellular Model for Snow Crystal Growth*, 2005, for the crystal. [Ordered dithering](https://en.wikipedia.org/wiki/Ordered_dithering) on Wikipedia, for the square.
"""

nbText: &"""
## Half the digits, the same crystal

The console's processor computes with `float32`, numbers of about seven digits. For a `float64`, with sixteen, it has to imitate the arithmetic in many small steps. On an emulated processor of the same kind, a step of the crystal takes {millions("float32")} million
instructions in `float32` and {millions("float64")} million in `float64`.

So the crystal here is grown in `float32`. Is it still the same one? A tile turns to ice when it reaches 1, and a small error could make it do so a step earlier, change its neighbours, and grow another crystal. We asked NumPy to grow six names in both dtypes. For each name, the two have the same number of steps and
of tiles of ice; only the sum of all the water differs, after the sixth digit. nimarray agrees with NumPy in both, to the last bit. The page checks two of the names now, in both dtypes, as it is built:
"""

nbCode:
  echo checkCrystals(4)

nbText: """
## On the console

[playdate-nim](https://github.com/samdze/playdate-nim), by Samuele Zolfanelli, lets a Nim program talk to the console: its screen, its buttons, its crank. nimarray needed no change. This is all that happens thirty times a second:

""" & codeOf("console/src/snowflake.nim", "turn") & """

The crank says how many degrees it has moved since the last time, and six degrees are a step. If the hand is quicker than the processor, the steps wait their turn. With the crank folded in, the crystal grows by itself.

The whole program, nimarray included, is a file of 231 KB as a Mac made it with Nim 2.4.2 and the SDK's own C compiler. In the Simulator a step takes 5 ms, on a Mac. How long a step takes on a real console is not known yet: the program writes it on the screen, under the
number of steps.

The Simulator taught us one thing. The first time it said *The game "Snowflake" could not be loaded*, and nothing more. For the Simulator, playdate-nim turns every check of Nim on, also the two that stop a program at an infinity or a NaN. nimarray starts from an infinity
on purpose, to look for the largest number, so the program stopped before its first step. Two lines in the settings turn those two checks off. The build for the console never had them.

### Put it on yours

You need the [Playdate SDK](https://play.date/dev/), which is free and has its own licence, [Nim](https://nim-lang.org) 2.4 or later, and a Mac (on Linux, change `dylib` to `so` in the script).

```sh
git clone https://github.com/pietroppeter/nimarray
git clone https://github.com/samdze/playdate-nim
sh nimarray/docs/devlog/data/a_snowflake_with_a_crank/console/build.sh "$PWD/playdate-nim"
```

That makes `Snowflake.pdx` in the folder of the script. Open it with the Playdate Simulator. To move it to the console, connect it with its cable, unlock it, and choose *Upload Game to Device*: on a Mac under the Playdate button that appears in the lower right corner of the Simulator, on Linux in the *Device* menu.
Without a cable, [play.date takes a zip of it](https://help.play.date/games/sideloading/) for a console registered to your account, and sends it over Wi-Fi.

## Why the page is not the console

The figure at the top is the same Nim, compiled to JavaScript: the crystal and the screen are the same two files, and a third one draws a crank for the finger. It is not the console's program running in a page. For that a page needs an emulator of the processor and of everything the console offers,
and we found none ready for a program of ours. [One site](https://emulators.org/emulator/playdate-arm/) describes an emulator of its own that runs in a page, with its own three games.

## What this taught nimarray

- **A program written for a computer runs on a console as it is.** What had to be chosen was the dtype, and that is one argument.
- **`float32` is worth keeping good.** It was the dtype for large data; it is also the one for small machines. That it agrees with NumPy to the last bit, over hundreds of steps, was not a given.
- **It cannot run under Nim's checks for infinities and NaNs** (`--infChecks:on`, `--nanChecks:on`). They are off unless a program asks, and an array library needs both numbers. The [user guide](../../guide/) now says so.
- **It is large for what it does**, and why is in [How small can nimarray get?](../how-small-can-nimarray-get/), which also has the step that would make it smaller.

**Next quests it suggests**: Life on the console, where the board is `uint8` and the crank goes *back* in time too, with the generations kept in an array; and the microphone as a picture of sound, once there are Fourier transforms.

## Sources

- Clifford A. Reiter, [*A Local Cellular Model for Snow Crystal Growth*](https://webbox.lafayette.edu/~reiterc/mvp/sfn/index.html), 2005.
- [Inside Playdate with C](https://sdk.play.date/inside-playdate-with-c), Panic's guide, read in the version that comes with their SDK 2.5.0.
- Panic's help on [the Simulator](https://help.play.date/manual/simulator/) and on [putting your own games on a console](https://help.play.date/games/sideloading/).
- [playdate-nim](https://github.com/samdze/playdate-nim), read at commit `bd99c51`.
- [Ordered dithering](https://en.wikipedia.org/wiki/Ordered_dithering), Wikipedia.
- `numpy_crystals.py`, below, grows the crystals with NumPy 2.5.5.

This is an independent program: Playdate is Panic's, and Panic has nothing to do with this page.
"""

nbSave
