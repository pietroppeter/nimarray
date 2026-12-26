## devlog: 25 Dec 2026 N side.10 | A sound as a picture | Two seconds of music as an array of time by pitch, to see and to hear. A Fourier transform in a few lines of nimarray, from scratch; what a picture of a sound cannot show; and how to erase the bass.
## kind: side
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import nimarray
import data/a_sound_as_a_picture/[sound, tune, picture, panels, check]
import data/what_does_a_plus_b_times_c_cost/chart

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/why_many_dimensions/scenes.nim", "The tune, among the arrays of the post Why so many dimensions?")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/chart.nim", "The bar chart, from the post What does a + b * c cost?")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/browser.cjs", "How measure.sh runs a script in a headless Chromium, from the same post.")

let here = docsDir / "devlog" / "data" / "a_sound_as_a_picture"
let ways = parseFile(here / "measured.json")["ways"]
let machine = parseFile(here / "measured.json")["machine"].getStr

proc part(file, start: string): string =
  ## The declaration of `file` that starts with `start`, up to the next blank line that is
  ## followed by a line without indentation: the code as it is in the repository.
  let lines = readFile(here / file).splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(start): inc i
  doAssert i < lines.len, file & " has no line starting with " & start
  var j = i + 1
  while j < lines.len:
    if lines[j].len == 0 and (j + 1 >= lines.len or not lines[j + 1].startsWith(" ")): break
    inc j
  lines[i ..< j].join("\n")

proc code(starts: varargs[string]): string =
  var parts: seq[string]
  for s in starts: parts.add part("sound.nim", "proc " & s & "*(")
  "```nim\n" & parts.join("\n\n") & "\n```\n"

proc took(target: string; signals, n: int; what: string): float =
  ## Nanoseconds for one number of one signal.
  for way in ways:
    if way["target"].getStr.startsWith(target):
      for s in way["sizes"]:
        if s["signals"].getInt == signals and s["n"].getInt == n: return s[what].getFloat
  doAssert false, "no " & what & " for " & target

proc ns(x: float): string = (if x >= 9.95: insertSep($int(round(x)), ',') else: formatFloat(x, ffDecimal, 1))
proc times(slow, fast: float): string = ns(slow / fast)

const n = 512
let
  definitionC = took("C", 125, n, "definition")
  halvesC = took("C", 125, n, "halves")
  togetherC = took("C", 125, n, "together")
  loopsC = took("C", 125, n, "loops")
  numpyOwn = took("NumPy", 125, n, "own")
  numpyTogether = took("NumPy", 125, n, "together")
  aloneC = took("C", 1, n, "together")
  aloneNumpy = took("NumPy", 1, n, "together")
  togetherJs = took("JavaScript", 125, n, "together")
  loopsJs = took("JavaScript", 125, n, "loops")
  numpyName = ways[2]["target"].getStr
  turnsOf512 = 9
  byDefinition = n * n
  byHalves = n div 2 * turnsOf512
  tape = readFile(here / "tape.txt").strip.splitLines
  tapeLast = tape[^1].splitWhitespace
  tapeGrows = parseFloat(tapeLast[1]) / parseFloat(tape[^2].splitWhitespace[1])
let targetsTable = block:
  var rows: seq[string]
  for line in readFile(here / "targets.txt").strip.splitLines:
    doAssert "sound: ok" in line, line
    let f = line.split(" | ")
    rows.add "| " & f[0] & " | ok |"
  rows.join("\n")

nbNote(&"""
- **A sound becomes a picture in thirteen lines of array code**: cut it into pieces, ask each piece how
  much of each pitch is in it, and stand the answers side by side.
- **The question is asked by a Fourier transform**, and a fast one is a loop of four lines when it
  works on all the pieces at once. It agrees with NumPy, and the picture with SciPy.
- **On C it costs {times(togetherC, numpyTogether)} times the same lines in NumPy**, and {times(togetherC, loopsC)} times
  loops written by hand. In a browser it is {times(togetherJs, loopsJs)} times the loops.
- **No picture shows everything.** Short pieces know *when* and blur the pitch; long pieces
  know the pitch and blur *when*.
- **The way back works too**, so a part of the picture can be erased and the rest played.
""", nkDone, "What was found")

nbText: """
## See it, and hear it

This is the tune of [Why so many dimensions?](../why-many-dimensions/), two seconds long: eight
short notes over two long ones. Time runs to the right and pitch goes up. The more a mark stands out from the page, the stronger the sound. Press
**play it**, and a line follows the sound.
"""

nbInteractive("lens", lensPanel(theTune(), false, 1), """
**A spectrogram.** Nothing plays until you press. Then try the other lengths, and the climbing tone:
the text under the picture says what to look for.
""")

nbHowMade """
**1. The sound.** An array of 16,000 numbers. The tune is the one of an earlier post; the climbing tone is one line:
""" & codeOf("sound.nim", "climb") & """

**2. The strengths.** `spectrogram`, explained further down, gives an array: a row for each piece, a column for each pitch.

**3. From strengths to greys.** The strengths go from very weak to very strong, so a grey says how many times a strength must be doubled to reach the strongest. That is a logarithm on the whole array. When there are more pitches than fit, pairs of rows keep the stronger one. Then the
array is turned, so that time runs to the right, and equal neighbours become one rectangle:
""" & codeOf("picture.nim", "levels", "picture") & """

**4. The sound you hear** is the same array, written as a WAV file in memory and handed to the browser. The line over the picture asks the sound how far it is:
""" & codeOf("loudspeaker.nim", "wav", "playSamples") & """

The picture with names and the equalizer, further down, are made by the same `picture`.

**References**

- The recipe with whole arrays: Jake VanderPlas, [*Understanding the FFT Algorithm*](https://jakevdp.github.io/blog/2013/08/28/understanding-the-fft/).
- The first such pictures: W. Koenig, H. K. Dunn and L. Y. Lacy, [*The Sound Spectrograph*](https://languagelog.ldc.upenn.edu/myl/koenig1946.pdf), 1946.
- The hill: [Hann function](https://en.wikipedia.org/wiki/Hann_function).
- The loudspeaker: the [audio element](https://html.spec.whatwg.org/multipage/media.html) of HTML.
- The tune: [Why so many dimensions?](../why-many-dimensions/), file `scenes.nim`.
"""

nbText: """
Every picture here is computed in your browser, by nimarray, when you press.

## What the picture is

A recording is one long row of numbers: where the cone of the loudspeaker is, 8000 times a
second. All of the music is in it, and none of it can be read there. A musician writes the same
two seconds another way: time to the right, pitch upwards, a mark where a note sounds. A
**spectrogram** is that sheet, computed.

*Pitch* is how many times a second the sound repeats itself, counted in hertz. The first short
note repeats 523 times a second, and it is a C.

The recipe has three steps:

1. Cut the sound into short pieces.
2. For each piece, find how strong each pitch is in it.
3. Make each piece a column of the picture.

Step 1 is one line, and step 3 is what an array with two axes is. Step 2 is the Fourier transform.

## How much of one pitch?

Take a short sound, and suspect that it goes up and down 3 times. Here is a way to test it.
Go for a walk. Each sample is one step, as long as the sample says. The direction of the steps
turns steadily, like the hand of a clock, and makes 3 full turns by the end of the sound.
**How far from the start do you end up?**
"""

nbFigure "**The same wave, walked twice.** The wave goes up and down 3 times. Left: the steps turn 2 times, every step is undone by a later one, and the end is on the start. Right: they turn 3 times, in time with the wave, and the walk gets away.":
  let wave = cos(2.0 * pi * 3 * arange(64) / 64)
  walks(wave, @[2, 3], @["turning 2 times", "turning 3 times"], "Two walks: one comes back to its start, one goes far to the right")

nbText: """
The distance says how much of that pitch there is. If the wave is not in time with the turning, its steps
point everywhere and cancel. If it is, they add up.

"A step with a length and a direction" is a complex number, and `exp(-2'j * pi * t)` is a step of
length 1 that has turned `t` times. So the walk is a product and a sum. Trying **every** number of turns, from
0 up, is the Fourier transform, and the products and sums for all of them are one matrix product:
"""
nbText: code("fourierByDefinition")

nbCode:
  let wave = cos(2.0 * pi * 3 * arange(16) / 16)
  let ends = fourierByDefinition(wave[newaxis, _])
  echo round(abs(ends) * 100) / 100

nbText: &"""
Sixteen samples, sixteen walks. The one that turned 3 times got away. So did the one that turned 13 times: on
16 samples, 13 turns forward and 3 turns backward pass through the same directions. For a sound the second half always
mirrors the first, and the picture leaves it out.

## Half the work, again and again

A piece of {n} samples needs {n} walks of {n} steps: {insertSep($byDefinition, ',')} products, for one column of the
picture. There is a famous way out.

Take the samples at even places as a sound of their own, and those at odd places as another. If somebody gave us
the transforms of these two half sounds, we could put together the whole one with a single turn and a sum
for each number. The walk of the whole sound is the walk over the even places plus the walk over the odd ones, which starts one
step later and so needs a small turn. For the second half of the answers the small turn points the other way,
and the sum becomes a difference:
"""
nbText: code("fourierInHalves")

nbText: &"""
And who gives us the transforms of the halves? The same procedure, on halves of halves, down to one sample, which is its own
transform. {n} is halved {turnsOf512} times, and each level costs {n div 2} products: {insertSep($byHalves, ',')} instead of
{insertSep($byDefinition, ',')}. This is the **fast Fourier transform**, published in 1965 by James Cooley and John Tukey.

Carl Friedrich Gauss had it before them, most likely in the autumn of 1805, two years before Fourier presented the work on waves that carries
his name. He tried it on the orbit of the asteroid Pallas, with twelve numbers split into smaller groups. His treatise was printed only in 1866, after his death,
and hardly anybody noticed. The method, he wrote, greatly reduces the tediousness of mechanical calculations, and "success will teach
the one who tries it".

`x[_, 0 .. _|2]` is a pleasure here: every signal, from place 0 to the end, by twos. It is a view, so taking the halves
copies nothing.

## All at once

The procedure above goes down to every single sample one by one, with a small array for each, and
[a small array is dear](../the-price-of-a-small-array/). It can be turned around. Start from the single samples, all of them, and join: ones into
twos, twos into fours. Then every join of the same size, in every piece of the sound, is one operation on one array:
"""
nbText: code("fourier")

nbText: """
Three axes keep the count: the signals, the answers found so far, and the short sounds still to be joined. Each turn doubles
the second and halves the third:
"""
nbCode:
  var shape = @[126, 1, 512]
  while true:
    stdout.write shape, " "
    if shape[2] == 1: break
    shape = @[shape[0], shape[1] * 2, shape[2] div 2]

nbText: """
The idea of joining from the bottom with whole arrays is from Jake VanderPlas, who wrote it for NumPy in 2013.
His code transforms one signal, and starts from pieces of 32 by the definition.

## From the sound to the picture

With `fourier`, the recipe is short:
"""
nbText: code("hann", "framesOf", "spectrogram")

nbText: """
`framesOf` cuts the pieces with an array between the brackets. A column of starting places plus a row 0, 1, 2 ... is a
table of places, a row for each piece, and `sound[table]` reads them all.

`hann` is a hill. A piece cut with a knife begins and ends suddenly, and a sudden edge sounds like a click, which has a little of every pitch.
So each piece is faded in and out. Here is a tone of 507 hertz, and how much of it shows up at 1562 hertz, where there is nothing:
"""
nbCode:
  let tone = sin(2.0 * pi * 507 * arange(512) / 8000)
  let knife = abs(fourier(tone[newaxis, _])) * 2 / 512
  let faded = spectrogram(tone, 512, 512)
  echo "cut with a knife: ", knife[0, 100]
  echo "faded in and out: ", faded[0, 100]

nbText: """
The hill is named after [Julius von Hann](https://en.wikipedia.org/wiki/Hann_function), a meteorologist who smoothed weather records with
weights like these.

## Reading it
"""

nbSvg(picture(spectrogram(padded(theTune(), 512), 512, hop), 2000, seconds, rate, "Spectrogram of the tune with its parts named",
    marks = @[Mark(low: 240, high: 410, name: "2 long|notes"), Mark(low: 500, high: 1350, name: "8 short|notes")]),
  "**The tune, named.** The short notes climb for five steps and come back for three. The faint lines are not notes.")

nbText: """
The faint lines are the surprise. The first long note, at 262 hertz, has a faint copy at 786 and another at 1310. Nobody
put them there on purpose. The notes of this tune are *triangle waves*, straight lines up and down, and a straight
line is not one pure wave. It is a sum of them, at 3, 5, 7 times the pitch, each weaker:
"""
nbCode:
  let t = arange(512) / 8000
  let triangle = 2 / pi * asin(sin(2.0 * pi * 250 * t))
  let strength = spectrogram(triangle, 512, 512)[0, _]
  let at = 16 * asarray(@[1, 2, 3, 4, 5])          # the rows are 15.625 hertz apart: 250, 500, 750 ...
  echo round(strength[at] / strength[16] * 10000) / 10000

nbText: """
None at 2 and at 4, about a ninth at 3 and a twenty-fifth at 5. Your ear hears one note with a certain colour, and the
colour is these lines. A flute and a violin that play the same note differ here.

The thin vertical lines are the clicks where one note stops and the next begins.

## When, or how high

Press *16 ms* and *256 ms* in the first figure. With short pieces, each note starts at a sharp moment, but its pitch is a thick
band. With long pieces the pitch is a thin line, and the notes run into each other.

It is not a fault of the program. To tell 523 from 527 waves a second you must listen for about a
quarter of a second, until one is a whole wave ahead of the other. And if you listened that long, you do not know when in that time
it happened. The rows of the picture are *one divided by the length of the piece* apart:

| pieces of | samples | rows are apart by |
|---:|---:|---:|
| 16 ms | 128 | 62.5 hertz |
| 64 ms | 512 | 15.6 hertz |
| 256 ms | 2048 | 3.9 hertz |

A picture can be sharp in time or in pitch, and the price of one is paid with the other.

## The machine that drew them first

In 1946 W. Koenig, H. K. Dunn and L. Y. Lacy of Bell Laboratories described the **sound spectrograph**, a machine that
drew these pictures without a computer. It kept the last 2.4 seconds of a sound on a loop of magnetic tape, and played the loop
about 200 times. Each time a filter let through one narrow band of pitches, and a needle drew one line on a drum of
paper that turned with the tape, darker where more came through. Next time round, the filter listened a little higher.

So it filled the picture row by row, one pitch for all the time. Ours comes column by column, one piece of time for
all the pitches. The array is the same.

Before that, their colleagues had cut such results out as profiles and stacked them into solid models. The paper explains why shades of
grey won: a model is "hardly a practical method for everyday needs", and is hard to show on a flat page.

They met the same choice, too. The machine had two filters, 45 and 300 hertz wide, and the pictures of a wood thrush need both:
the bird sings a steady note and a very fast trill at once, and the narrow filter blurs the trill almost completely.

## The tone that turns back

The other sound in the first figure climbs from 200 hertz to 6000. Play it: past the middle it starts to
**fall**. The array was computed right, and the loudspeaker plays it right. The samples cannot say it.

To write down a wave you need at least two samples for each, one up and one down. With 8000 samples a second that is 4000 waves, and no
more. A wave of 5000 hertz, looked at 8000 times a second, gives the very same samples as one of 3000, upside down:
"""
nbCode:
  let moments = arange(8000) / 8000
  let high = sin(2.0 * pi * 5000 * moments)
  let low = sin(2.0 * pi * 3000 * moments)
  echo "one is the other upside down: ", max(abs(high + low)) < 1e-9

nbText: """
Wagon wheels turn backwards in films for the same reason. This is why a compact disc takes 44100 samples a second: people hear up to
about 20000 hertz.

## Erasing the bass

The transform loses nothing, so there is a way back: the same transform, turning the other way. Take the pieces apart, set some pitches to zero, go back, and put the
pieces together. That is an equalizer:
"""

nbInteractive("cut", cutPanel(theTune(), kAll), """
**The tune, above and below 450 hertz.** Each button computes that sound in your browser, draws it and plays it.
""")

nbText: code("fourierBack", "keepPitches")

nbText: """
The last line is worth a second look. The pieces overlap by half, and the falling side of one hill plus the rising
side of the next is exactly 1. So the sound is the first halves plus the second halves of the pieces before. As arrays
it is two views and a `+`: `pieces[1 .. _, 0 ..< half] + pieces[0 .. ^2, half .. _]`. Then `reshape` lays the rows end to end. There is no loop that
adds pieces into a buffer, which is how it is usually written.

`logicalAnd(...)` gives bools, and a complex array times bools keeps or erases. With everything kept, the sound that comes
back differs from the one that went in by less than 1e-14.

## Is it right?

`check.nim` runs again when this page is built:
"""
nbCode:
  echo checkSound()

nbText: &"""
The three transforms are compared with each other and with plain loops, on random signals of 1 to 256 samples, and one signal with
`np.fft.fft`. The three pictures of the tune are compared with `scipy.signal.stft`, on a summary of each: the strongest pitch of every eighth piece, and the total over
time of about thirty pitches. In the middle of each short note, the strongest pitch must be the one the tune was written with.

| target | |
|---|---|
{targetsTable}

## What it costs

125 pieces of {n} samples, nanoseconds for each number, on C:
"""

nbSvg(barChart(@[
  Bar(name: "loops by hand, on two seqs of floats", value: loopsC, colour: 1),
  Bar(name: "NumPy's own np.fft.fft", value: numpyOwn, colour: 0),
  Bar(name: "all at once, typed in NumPy", value: numpyTogether, colour: 0),
  Bar(name: "all at once, nimarray", value: togetherC, colour: 2),
  Bar(name: "calling itself, nimarray", value: halvesC, colour: 2)],
  "nanoseconds a number, 125 signals of 512, on C",
  "Bar chart: the Fourier transform by loops, by NumPy and by nimarray, in nanoseconds a number"),
  &"**One transform, five ways.** The definition does not fit: it takes {ns(definitionC)}. The version asked is {numpyName}.")

nbText: &"""
- **Halving is worth {times(definitionC, togetherC)} times**, and more for longer pieces.
- **The same lines take {ns(togetherC)} ns in nimarray and {ns(numpyTogether)} in NumPy.** Each turn of the loop makes eight new
  arrays, in both. On one signal alone nimarray is ahead: {ns(aloneC)} against {ns(aloneNumpy)}, probably because its small arrays cost less.
- **Loops over two seqs of floats take {ns(loopsC)}**, near NumPy's own {ns(numpyOwn)}, which is written in C++ and handles any length. That is
  the way to write the library's.
- **In a browser** the array version takes {ns(togetherJs)} ns and the loops {ns(loopsJs)}. A picture above is a fraction of a second
  either way.

## What was awkward, and what held

**An array made on the way lives somewhere.** `fourier` first failed on the tape, the backend that records and runs later: "multiply of an array on the
backend tape and one on cpu". The small turns came from `arange(found)`, which makes an array on the default backend. It now says
`arange(found, backend = x.backend)`. Any function that makes an array of its own needs that, and nothing says so until somebody tries.

**The tape again.** One signal of {tapeLast[0]} samples takes it {ns(parseFloat(tapeLast[1]))} ms, and each doubling takes {ns(tapeGrows)} times as long, where the fast
transform should take little more than twice. Each turn uses its array four times, and the tape copies all it recorded at each use. It is the growth that
[Game of Life](../game-of-life-on-an-array/) found, and the step *No temporaries* has it in its plan.

**Two seqs of complex numbers cannot be compared on Nimony.** `a == b` does not compile there, because the comparison of two numbers is a `proc`
and Nimony wants a `func` inside a seq's `==`. One word in the library fixes it.

What held: complex arrays, in their first use by a program that is not their test. `conj`, `real`, a real array times a complex
one, a complex array times bools: all as one would type them. So did steps of two in the brackets, and a table of places between them.

## What was checked, and what was not

- Checked: the values, as above, on the three targets. Timings once, on {machine}.
- The buttons were pressed in a desktop Chromium at the size of a phone. The sounds were not listened to by a person: their pictures and their samples were
  checked.
- `fourier` works for lengths that are powers of two, and says nothing when the length is another. It is a toy in this post's folder, and is not part of the library.

## What this taught nimarray

Nothing changes in `src/`. The lessons are filed in the [roadmap](../../roadmap/) or carried out:

1. **Fourier transforms** gets its numbers and its tests: loops on two seqs of floats, {ns(loopsC)} ns a number against {ns(numpyOwn)} for NumPy;
   many signals in one call, along an axis; and `check.nim` here, where the definition, the way back and the loops check each other.
2. **The first piece of SciPy.** The spectrogram and the way back are what `scipy.signal` calls a short-time Fourier transform. They are about twenty lines here, and
   need only `fft` and arrays between brackets. It is a candidate for the phase that uses the library.
3. **`==` on complex numbers** should be a `func`: filed with the Fourier transforms, and a row in [Nim 2 and Nimony](../../two-compilers/).
4. **A function that makes an array asks its argument for the backend.** The [User guide](../../guide/) says so now.

Two side quests are proposed:

- **Which keys were pressed?** Each key of an old telephone plays two pitches at once. Make the sound of a number being dialled, bury
  it in noise, and read the number back from the array.
- **A picture as a sound.** The way back starts from any picture. Take a drawing as a spectrogram, make the sound that has it, and hear
  what a face sounds like.

## Sources

- Jake VanderPlas, [*Understanding the FFT Algorithm*](https://jakevdp.github.io/blog/2013/08/28/understanding-the-fft/), 2013: the
  version with whole arrays and no recursion.
- W. Koenig, H. K. Dunn and L. Y. Lacy, [*The Sound Spectrograph*](https://languagelog.ldc.upenn.edu/myl/koenig1946.pdf),
  *Journal of the Acoustical Society of America* 18 (1), July 1946: the machine, its two filters and the wood thrush.
- Michael Heideman, Don Johnson and C. Sidney Burrus, [*Gauss and the History of the Fast Fourier Transform*](https://typeset.io/pdf/gauss-and-the-history-of-the-fast-fourier-transform-ypailk11jp.pdf),
  *IEEE ASSP Magazine*, October 1984: the date of Gauss's treatise, Pallas, and his words, in their translation.
- Wikipedia, [*Hann function*](https://en.wikipedia.org/wiki/Hann_function), for the hill and its name.
- SciPy, [`scipy.signal.stft`](https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.stft.html), asked for its values. SciPy calls it
  legacy, and recommends `ShortTimeFFT` for new code.
- {numpyName}, asked for its values and timed (`numpy_cases.py`, `numpy_fourier.py`).
- The tune is from [Why so many dimensions?](../why-many-dimensions/), which proposed this quest, and the climbing tone was made for this post.
- This repository: [Complex arrays](../complex-arrays/), for the numbers this post stands on, and [The price of a small array](../the-price-of-a-small-array/).
"""

nbAppScript "data/a_sound_as_a_picture/app.nim"

nbSave
