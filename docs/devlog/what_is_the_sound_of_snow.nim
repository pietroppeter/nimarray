## devlog: 26 Dec 2026 18:40 side.27 | What is the sound of snow? | It squeaks, it rings, and it hushes. Three old studies done again with arrays: two recordings of the same boots at −20 and 0 degrees, a flake that fell on water in 1987, and a layer that swallows a voice.
## kind: side
import std/[strutils, strformat, json, math]
import nimib
import ../blocks
import narry
import data/what_is_the_sound_of_snow/[snow, pictures, panels, check]

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/picture.nim", "Draws a spectrogram, from the post A sound as a picture")
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/audio.nim", "The browser's loudspeaker for an array, from the same post")
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/loudspeaker.nim", "The loudspeaker itself, from the same post")

let here = docsDir / "devlog" / "data" / "what_is_the_sound_of_snow"
let study = parseFile(here / "study.json")["recordings"]
let (cold, warm) = (readFile(here / "cold.wav"), readFile(here / "warm.wav"))
let clips = clipsOf(cold, warm)

proc one(x: float): string = formatFloat(x, ffDecimal, 1).replace("-", "−")
proc whole(x: float): string = wholeNumber(round(x)).replace("-", "−")
proc middle(i: int): float = study[i]["middle"].getFloat
proc inCurve(i: int): Array = asarray(study[i]["curve"].to(seq[float]))

var targets = ""
for line in readFile(here / "targets.txt").strip.splitLines:
  doAssert "snow: ok" in line, line
  targets.add "| " & line.split(" | ")[0] & " | ok |\n"

let
  flakesOf87 = [measured(pascals(0), 3.2e6), measured(pascals(1), 3.2e6)]
  khz = [flakesOf87[0].pitch[0].toFloat / 1000, flakesOf87[1].pitch[0].toFloat / 1000]
  q = [flakesOf87[0].q.toFloat, flakesOf87[1].q.toFloat]
  bubbles = ring(linspace(26.0, 310.0, 120))
  # the theory at the pitch of the two flakes
  there = ring(asarray([25.3, 25.9]))

nbText: &"""
Snow has more than one sound, and people have measured them with care: a Soviet physicist listened to steps, an American team put a microphone under water in a snow shower, a Japanese researcher closed a tube with snow and sent sound into it. This post reads their studies and does the sums again with narry.

- **Cold snow squeaks, snow at zero does not.** A Soviet study found two peaks in the squeak, and the high one fades as it gets warmer. Two free recordings agree: at 0 °C the high part is {whole(-middle(1))} decibels under the low one, at −20 °C only {whole(-middle(0))}.
- **The crunch is a crowd of tiny breaks.** One alone cannot be heard.
- **A flake that lands on water rings like a bell**, about six times too high for us. We took two of them off a printed figure of 1999. You can hear them, slowed down.
- **Fresh snow is a sound absorber**, as good as the foam of a studio. A formula made for such foams and wools gives the numbers measured in snow in 1965.

Nothing plays until you press it.
"""

nbText: """
## Two walks

The same person walked on snow at −20 °C and at 0 °C, and gave both recordings away with the temperature in the title. Listen to them one after the other.
"""

nbInteractive("steps", stepsPanel(Board(), clips) & "<div hidden data-cold=\"" & packed(cold) & "\" data-warm=\"" & packed(warm) & "\"></div>", """
**Five seconds of each walk.** Time goes to the right, pitch upwards, and there is more ink where the sound is stronger. At −20 °C a step is a tall column. At 0 °C the ink stays near the floor. The recordings are by [Snstro](https://freesound.org/people/Snstro/) on Freesound, free for all to use.
""")

nbHowMade """
**1. The recordings.** `recordings.sh` fetches them, takes the rumble under 100 hertz away, and cuts five seconds of each, at 16,000 samples a second. The first one was fainter and is made louder: only the pitches are to be compared, not the loudness. The page carries the two clips, 8 bits a sample, as a telephone line does. This turns the bytes into samples:
""" & codeOf("snow.nim", "fromMuLaw") & """

**2. The picture.** A Fourier transform of a short piece says how much of each pitch it has. All the pieces go through `rfft` in one call:
""" & codeOf("snow.nim", "strengths") & """

**3. The drawing** is SVG text, written by `picture.nim` of the post [A sound as a picture](../a-sound-as-a-picture/), which explains spectrograms from the start.

**References.** [Footsteps at −20 °C](https://freesound.org/people/Snstro/sounds/614052/) and [at 0 °C](https://freesound.org/people/Snstro/sounds/614051/), both CC0.
"""

nbText: """
## Can you tell the temperature by ear?

In the early 1900s some meteorologists thought so, and proposed to tell the temperature from the sound of steps. V. Arabadzhi, a physicist, tells of it in a small book of 1973, *Riddles of Plain Water*. He then gives what measurements of the squeak found:
"""

nbNote("""
- The squeak has **two gentle peaks, not sharp ones**: at 250–400 hertz and at 1000–1600 hertz. (The A an orchestra tunes to is 440.)
- Mostly the low one is a few decibels stronger.
- **Above −6 °C the high one gets flatter, and often vanishes.**
- From −8 to −20 °C the squeak gets only 1 decibel louder.

Icicles 1.5 to 4 cm thick, when they break, have two peaks too, at 125–200 and 1250–2000 hertz. So has the ice of a river under an icebreaker. The squeak, he says, is a great many ice crystals breaking at once. The colder they are, the harder, and hard things give high pitches.
""", nkReference, "Arabadzhi's squeak")

nbText: """
A **decibel** counts in ratios: 10 fewer is a tenth of the power, 20 fewer a hundredth.

The two recordings can be asked the same question. We cut them into pieces of an eighth of a second, keep the loudest quarter, where a boot is on the snow, and compare the power between 1000 and 1600 hertz with the power between 250 and 400:
"""

nbText: codeOf("snow.nim", "power", "between", "stepping", "highOverLow")

nbCode:
  for sound in clips.sound:
    let r = highOverLow(stepping(power(sound)))
    echo "high over low: ", round(r[r.shape[0] div 2].toFloat, 1), " decibels"

nbText: &"""
Those are the five seconds you heard, first −20 °C, then 0 °C. Over the whole recordings, 12 and 43 seconds long, the numbers are {one(middle(0))} and {one(middle(1))}. **At 0 °C the high part is about {whole(middle(0) - middle(1))} decibels weaker**, beside the low one.
"""

nbSvg(spectra(@[bandLine(inCurve(0), "at −20 °C", 1), bandLine(inCurve(1), "at 0 °C", 2)], "How loud each pitch is in the two walks"), """
**The two walks, whole.** The shaded bands are Arabadzhi's two peaks. At 0 °C there is one peak, the low one, and then a slope. At −20 °C the sound stays strong up to 1100 hertz. Each curve starts from its own loudest band.
""")

nbHowMade """
**1.** The pieces of a whole recording go through `power`, and the loudest quarter is kept. **2.** The mean power is added up in bands a third of an octave wide, six to an octave, with one matrix product:
""" & codeOf("snow.nim", "curve") & """

**3.** `study.nim` does it for six recordings and writes `study.json`; the page draws two of them with `spectra` in `pictures.nim`.

**References.** The bands are read from page 33 of Arabadzhi's [book](https://t-z-n.ru/svodoi/docs/zagadki_vodi.pdf) (in Russian).
"""

nbText: &"""
So the main claim holds: warmer snow loses the high part. **The two humps are harder to see.** At −20 °C we find a plateau, with hardly a dip between the bands. Four more recordings of squeaky snow, whose temperature nobody wrote down, do not agree with each other either:

| recording | high over low, in decibels |
|---|---:|
| 0 °C | {one(middle(1))} |
| −20 °C | {one(middle(0))} |
| [Ouje-Bougoumou, Quebec](https://freesound.org/people/vivanomadia/sounds/161192/) | {one(middle(3))} |
| [fresh snow on a frozen lake, Washington](https://freesound.org/people/FlyingMarmot/sounds/260602/) | {one(middle(5))} |
| [boots on squeaky snow](https://freesound.org/people/kyles/sounds/454021/) | {one(middle(4))} |
| [a very cold day in Oregon](https://freesound.org/people/GordoH/sounds/376186/) | {one(middle(2))} |
"""

nbSvg(spectra(@[bandLine(inCurve(3), "Quebec: two humps", 1), bandLine(inCurve(2), "Oregon: one, high", 2), bandLine(inCurve(5), "Washington", 0)], "How loud each pitch is in three more walks"), """
**Three more walks.** Quebec has two humps with a dip between them, near Arabadzhi's bands. Oregon has a single wide one, from 800 to 3000 hertz.
""")

nbText: """
All five squeaky ones have a much stronger high part than the walk at 0 °C. Beyond that, boots, snow and microphones differ too much. One pair of recordings is not a thermometer, and we do not know if the two walks had the same boots.

## What squeaks, and what crunches

Press a handful of snow slowly and it makes no sound. In 1973 W. F. St. Lawrence and three others put snow in a press and listened. Snow pressed slowly gave way like dough, and nothing was detected. Snow pressed faster broke, and gave **bursts** of sound, with pitches from 15 to 5000 hertz, most of them below 2000. In that range the breaks run between the crystals. A single burst was too faint to hear. Close to the collapse they came so thick that they could be heard.

That is a recipe we can cook. Take silence, put clicks in it at random moments, press harder with the heel and then with the toes, and give the clicks the colour of the real steps:
"""

nbText: codeOf("snow.nim", "clicks", "foot", "coloured")

nbText: """
`rfft` takes the clicks apart into pitches, each is multiplied by what the measured curve says, and `irfft` puts them together again.
"""

block:
  let b = Board(cold: 20, crowd: 2)
  nbInteractive("made", madePanel(b, clips, made(b, clips, randomState(8))), """
**Make your own snow.** With 20 clicks a second you hear grains break one by one. With 2000 they melt into a crunch. The slider moves the colour from the walk at 0 °C to the one at −20 °C. Only the two ends are measured: the temperatures between them are a straight line we drew.
""")

nbHowMade """
**1. The clicks.** A random number for each sample says whether there is a click, another how big it is. **2. The foot** is two hills, heel and toes, drawn by hand. **3. The colour** comes from the curves of the two clips. **4. A walk** is four such steps, made equally loud:
""" & codeOf("snow.nim", "walk") & """

**References.** The idea that a crunch is many random clicks shaped by a filter is Perry Cook's (PhISEM, 1997). R. Nordahl, L. Turchet and S. Serafin made [steps in snow](https://vbn.aau.dk/ws/files/58485705/NORDAHL_IEEE_TVCG_VOL_17_NO._9_SEPTEMBER_2011.pdf) this way in 2011. Theirs are finer than ours: the clicks have many sizes, by a power law, and several layers of them are added up.
"""

nbText: """
Try the four buttons: the lower curve never changes. **How many clicks there are is not in the pitches.** Our check measures it: 400 clicks a second and a click at every sample have the same curve, within 2.5 decibels. What your ear notices is how the clicks are spread in time, and a spectrum of the whole step throws that away.

**Do people hear snow in such clicks?** R. Nordahl, L. Turchet and S. Serafin asked, in 2011. Fifteen people walked on a board in a laboratory, with headphones on, and a computer answered each step with clicks. They were not told what they were walking on, and chose from a list of materials. Of 30 answers to the deep snow, 22 were *snow* and 6 *frozen snow*. Several said it was extremely realistic.

### The squeak is still open

Clicks crunch, and do not sing. The squeak of very cold snow does sing, a little. In Japan it has a name, *nakiyuki*, singing snow, and there are two ideas of what sings.

- **The snow.** For Arabadzhi it is the crystals that break. In 2006 P. Mahajan, M. Arakawa and N. Maeno pushed a plunger into dense snow. Slowly, the snow stuck and slipped, again and again, and it was loud when it slipped. Fast, it slid steadily, and there was a high squeak.
- **The boot.** A. J. Patitsas, a physicist in Canada, took a **baseball bat** to the snow at −20 °C and twisted its handle on it. It sang a clear note of 853 hertz. A year later the same bat on other snow gave 863. A wooden rod gave notes of its own. So, he says, the snow only grips and lets go, as a bow does on a string, and what rings is the thing that rubs. The heel of a rubber boot gave 863, 920 and 948 hertz, with a lot of noise, and nearly the same on a wet glass lid.

Those notes of the boot fall between Arabadzhi's two peaks, not on them. If Patitsas is right, part of the squeak belongs to the sole, and that would be one reason why the walks above differ so much. Our recordings cannot settle it: nobody wrote down the boots.

And why do we like it so much? We looked for a study that asks people about steps in fresh snow, and found none.

## A flake that falls on water

In 1987 it snowed in Mississippi, and a laboratory there had an underwater microphone ready. L. A. Crum, H. C. Pumphrey, R. A. Roy and A. Prosperetti wrote it up in 1999. Under water a flake is anything but silent. It gives a short ringing of some tens of millionths of a second, and its pitch is rarely under 50,000 hertz. We hear up to about 20,000. Only about one flake in ten sounds at all.

They printed the pressure of two flakes. We followed the two printed lines with a program, and got the numbers back:
"""

block:
  let (a, b) = (pascals(0), pascals(1))
  nbSvg(pressures(toFloats(a), toFloats(b), toFloats(envelope(a)), toFloats(envelope(b))), """
**Two snowflakes, 1987.** The pressure 10 cm under the water, for a ten-thousandth of a second. Dashed: the envelope, how loud the ringing is without its swings. It grows fast and dies slowly.
""")

nbHowMade """
**1.** `read_trace.py` takes the scanned figure out of the paper and follows each line from left to right. Of all the paths, it takes the one that stays on ink, avoids the lines of the grid and jumps least. We laid the result over the figure to check it by eye. **2.** The 320 numbers of each flake are in `flakes.nim`. **3.** The envelope comes from a Fourier transform: a swing is two turning numbers, one each way, and keeping only one of them leaves the size without the swing.
""" & codeOf("snow.nim", "envelope") & """

**References.** Figure 1 of Crum and others, [*The underwater sounds produced by impacting snowflakes*](https://gwern.net/doc/science/1999-crum.pdf).
"""

nbInteractive("water", waterPanel(Board(slower: 1), onWater(Board(slower: 1), randomState(3))), """
**Hear them.** The first button plays the two flakes above, in turns, as they were recorded and slowed down. The second makes a snowfall: each flake has a bubble of a size of its own, drawn at random between 26 and 60 thousandths of a millimetre, and rings as the theory below says.
""")

nbHowMade """
**1. The flakes of 1987.** Their 320 numbers are stretched over a longer time, along straight lines. **2. The snowfall** is an array with a row for each flake and a column for each sample, added up at the end:
""" & codeOf("snow.nim", "snowfall") & """

**References.** The range of sizes is chosen so that the pitches go from about 50,000 to 120,000 hertz, where the paper found most of them.
"""

nbText: &"""
### Why a bubble?

The authors say that the flake leaves a tiny bubble of air under the surface, and the bubble rings. The gas inside is a spring, the water around it a weight. A bubble has no choice in two things: its size sets its pitch, and also **how long it rings**. That second one is the test.

It is counted by a number called **Q**: the bigger, the longer. After Q swings, the ringing is down to a twentieth. A wine glass has a Q in the hundreds or more. A bubble this small loses its strength in three ways: the gas warms the water, sound leaves, and water is sticky. This is the theory, for as many sizes as you like at once:
"""

nbText: codeOf("snow.nim", "spring", "ring")

nbText: """
And this measures the Q of the two flakes, with a straight line through the logarithm of the envelope:
"""

nbCode:
  for k in 0 .. 1:
    let flake = measured(pascals(k), perSecond = 3.2e6)
    echo round(flake.pitch), " hertz, Q = ", round(flake.q * 10.0) / 10.0

const paperX = @[30.0, 40, 59, 63.5, 60, 61, 83, 94, 96, 100, 100.5]
const paperY = @[11.0, 14.4, 10.3, 10.4, 6.2, 6.1, 4.3, 10.1, 12.1, 8.2, 5.1]
nbSvg(rings(@[Line(name: "a bubble, by the theory", x: toFloats(bubbles.pitch / 1000.0), y: toFloats(bubbles.q), accent: 2),
              Line(name: "the two flakes above, measured here", x: @khz, y: @q, accent: 1, dots: true),
              Line(name: "eleven flakes, measured by the authors", x: paperX, y: paperY, dots: true)]), """
**Do flakes ring as bubbles do?** The higher the pitch, the shorter the ringing. The flakes are scattered around the curve, some above it and some below.
""")

nbHowMade """
**1. The curve** is `ring` on 120 sizes, from 0.026 to 0.31 millimetres. **2. The two flakes** are measured from the numbers taken off figure 1:
""" & codeOf("snow.nim", "measured") & """

**3. The eleven points** are read by eye off figure 3 of the paper, so they are good to about half a unit.

**References.** The theory is Prosperetti's, as the paper cites it. The constants are those of water at 20 °C and air.
"""

nbText: &"""
Our two have a Q of {one(q[0])} and {one(q[1])}, where the theory says {one(there.q[0].toFloat)}. The curve printed in the paper is a little lower than ours up there, at about 7. So the two flakes ring almost as long as a bubble should, and a little less. The scatter is large, and the authors conclude only that a bubble is *probably* the cause. We would say the same.

They checked two more things, and both come out again. A bubble of 100,000 hertz should need about 11 millionths of a second to get under the surface, and one of 25,000 hertz 92. And the pressure at 5 cm should be about 2.8 pascals, close to what they recorded.

Drops of light rain leave bubbles too, and those ring at about 15,000 hertz, which we can hear.

## The hush

Now the opposite: why is it so quiet after a snowfall? In 1965 Tamotsu Ishida, in Hokkaido, closed one end of a steel tube with snow, sent sound in from the other, and measured how much came back. New snow is nine tenths air. Sound goes into the holes, rubs against the crystals, and turns into a very little heat.

Studio foam and glass wool work in the same way, and engineers have a formula for them, Miki's of 1990. It needs only one number: how hard it is to push air through. Ishida measured that too. For new snow it is between 3000 and 11,000 in the units of the formula. We put in the lowest of these, and nothing else:
"""

nbText: codeOf("snow.nim", "absorbed")

const ishidaF = @[200.0, 400, 600, 800, 1000, 1200, 1400, 1600]
block:
  let f = linspace(60.0, 1690.0, 80)
  nbSvg(keeps(@[Line(name: "4 cm of new snow, by the formula", x: toFloats(f), y: toFloats(absorbed(f, 3000.0, 0.04) * 100.0), accent: 1),
                Line(name: "4 cm, measured by Ishida", x: ishidaF[0 .. 6], y: @[8.0, 17, 27, 38, 51, 60, 65], accent: 1, dots: true),
                Line(name: "2 cm, by the formula", x: toFloats(f), y: toFloats(absorbed(f, 3000.0, 0.02) * 100.0), accent: 2, dashed: true),
                Line(name: "2 cm, measured by Ishida", x: ishidaF, y: @[3.0, 6, 8, 10, 13, 15, 16, 16], accent: 2, dots: true)]), """
**What a layer of new snow keeps.** Four centimetres swallow half of a sound of 1000 hertz. A formula made for wool follows Ishida's measurements. For 2 cm it says too much at the high pitches.
""")

nbHowMade """
**1. The lines** are `absorbed`, above, with a resistance of 3000 and air at −5 °C. It works on complex numbers, whose size says how much a wave shrinks and whose angle says how late it comes. **2. The points** are read by eye off figure 9 of Ishida's paper, for new snow with a density of 0.09.

**References.** T. Ishida, [*Acoustic properties of snow*](https://eprints.lib.hokudai.ac.jp/dspace/bitstream/2115/20232/1/A20_p23-63.pdf), 1965. Y. Miki's formula was typed from its usual form, not from his paper.
"""

nbText: """
At two Fraunhofer institutes in Germany, W. Maysenhölder and I. Mikonsaari went further in 2014. Five centimetres of light snow absorb nearly all the sound at their best pitch, as much as melamine foam. So they made a snow of plastic, one that does not melt.

Low sounds are not caught: 4 cm keep only a twelfth of a sound of 200 hertz. A city under fresh snow still rumbles. It is the hiss of tyres and the ring of voices that goes.

## An owl, a vole, and a buried loudspeaker

A great grey owl catches voles that it cannot see, under as much as half a metre of snow. How much of a vole gets through? In 2022 C. J. Clark, J. Duncan and R. Dougherty went to the holes that hunting owls had just left in the snow of Manitoba, and slid a loudspeaker under it. A centimetre of snow takes 0.3 decibels away at 500 hertz, and 0.6 at 3000. Let us bury the walker instead:
"""

nbInteractive("deep", deepPanel(Board(deep: 20), clips), """
**Steps at −20 °C, heard through snow.** Move the slider, and press again. The high pitches go first, so the sound gets duller as well as fainter. The grey curve is the walk in the open, the other one what gets through.
""")

nbHowMade """
Every pitch is made weaker by what so many centimetres take away. Two measured numbers make the rule, and a line through them (on a scale of ratios) fills in the rest:
""" & codeOf("snow.nim", "fades", "buried") & """

**References.** C. J. Clark, J. Duncan, R. Dougherty, [*Great Gray Owls hunting voles under snow hover to defeat an acoustic mirage*](https://pmc.ncbi.nlm.nih.gov/articles/PMC9682441), 2022.
"""

nbText: """
Snow also **bends** sound, as water bends the light of a spoon. Seen from the side, the vole seems to be somewhere else: the authors call it an acoustic mirage. Straight above there is no bending. That is why the owl hovers right over its prey before it drops, with the largest disc of feathers around its face of any owl, to gather the low sounds that get through.

## The whisper of the stars

One more, from Arabadzhi's book, for a very cold night. In Yakutia, below about −49 °C, your own breath freezes as it leaves you, and the tiny crystals knock against each other. It sounds like grain being poured. The Yakuts call it **the whisper of the stars**.

He also tells that at about −60 °C, in Antarctica, Scott heard the squeak of skis and the blows of ice axes from 4 or 5 kilometres away. Patitsas has a story like it from the radio: snowshoes at −45 °C, heard 2 or 3 kilometres off. We found no recording of the whisper, and no study that measured it.

## Is it right?

| | |
|---|---|
| **Measured by others, read by us** | the two peaks, the bursts in the press, the singing bat, the steps people recognised, the two flakes, the Q of eleven more, Ishida's points, the owl's snow |
| **Measured here** | the six recordings, the Q of the two flakes |
| **Theory, computed here** | the bubble's curve, what a layer keeps |
| **Made up** | the shape of a step, the temperatures between −20 and 0 °C, the sizes of the bubbles in the snowfall |

The recordings are the copies that Freesound plays, which are compressed. `check.nim` tries each piece of the code on a sound whose answer is known: a pure tone, noise with a given colour, a bubble of a millimetre, a ringing with a given Q. It runs when this page is built, and was run on the three targets:
"""

nbCode:
  echo checkSnow()

nbText: &"""
| target | |
|---|---|
{targets}
The figures were pressed in a Chromium of the size of a phone, and their sounds were checked as numbers. Nobody has listened to them yet.

## What this taught narry

Nothing changes in `src/`.

- **The Fourier transforms are at home in real work.** The same few functions took a recording apart, gave a colour to clicks, found an envelope and buried a loudspeaker. A filter is one line: `irfft(rfft(x) * gain, n)`.
- **Complex arrays made two theories short.** The bubble and the snow layer are formulas with complex numbers in the books, and they are typed here as they are printed there.
- **The minus sign caught us, as the user guide warns.** In Nim `-x ^ 2` is `(-x) ^ 2`. Our first foot was `exp(-x ^ 2)`: it grew without end where it should fade, and every step was one bang. The picture showed it, the checks did not. Now one of them looks at the foot, and the formula has its parentheses: `exp(-(x ^ 2))`.
- **A straight line between the points of a table is missing.** It is written twice here, for the colour of the clicks and for the slowed flakes. NumPy has it as `interp`; the Array API standard does not. It takes five lines with `floor` and an index.

## Sources

- V. Arabadzhi, [*Riddles of Plain Water*](https://t-z-n.ru/svodoi/docs/zagadki_vodi.pdf) (Загадки простой воды), Znanie, Moscow, 1973, pages 32 and 33: the squeak, the icicles, Antarctica and the whisper of the stars. His paper of 1963 with K. Rudik could not be read.
- W. F. St. Lawrence, T. E. Lang, R. L. Brown, C. C. Bradley, [*Acoustic emission in snow at constant rates of deformation*](https://doi.org/10.3189/S0022143000022802), Journal of Glaciology, 1973.
- P. Mahajan, M. Arakawa, N. Maeno, [*Compression experiments of high-density snow II*](https://doi.org/10.5331/seppyo.68.131), Seppyo, 2006: the abstract only.
- L. A. Crum, H. C. Pumphrey, R. A. Roy, A. Prosperetti, [*The underwater sounds produced by impacting snowflakes*](https://gwern.net/doc/science/1999-crum.pdf), Journal of the Acoustical Society of America, 1999.
- T. Ishida, [*Acoustic properties of snow*](https://eprints.lib.hokudai.ac.jp/dspace/bitstream/2115/20232/1/A20_p23-63.pdf), 1965.
- W. Maysenhölder, I. Mikonsaari, [*Snow as a paradigm for acoustic absorbers*](https://publica-rest.fraunhofer.de/server/api/core/bitstreams/c5942f45-a362-47af-95c5-d95a5d5cda5e/content), 2014.
- C. J. Clark, J. Duncan, R. Dougherty, [*Great Gray Owls hunting voles under snow hover to defeat an acoustic mirage*](https://pmc.ncbi.nlm.nih.gov/articles/PMC9682441), Proceedings of the Royal Society B, 2022.
- Recordings from Freesound, by [Snstro](https://freesound.org/people/Snstro/sounds/614052/), [GordoH](https://freesound.org/people/GordoH/sounds/376186/), [vivanomadia](https://freesound.org/people/vivanomadia/sounds/161192/) and [kyles](https://freesound.org/people/kyles/sounds/454021/) (all CC0), and by [FlyingMarmot](https://freesound.org/people/FlyingMarmot/sounds/260602/) (CC BY 4.0). Only the two by Snstro are played here.
- R. Nordahl, L. Turchet, S. Serafin, [*Sound synthesis and evaluation of interactive footsteps and environmental sounds rendering for virtual reality applications*](https://vbn.aau.dk/ws/files/58485705/NORDAHL_IEEE_TVCG_VOL_17_NO._9_SEPTEMBER_2011.pdf), IEEE Transactions on Visualization and Computer Graphics, 2011: the answers are in its table 5.
- A. J. Patitsas, [*Snow rubbing squeal vibrations, and roaring cold snow*](https://laurentian.scholaris.ca/items/a6ebfad0-6460-43e2-b0fe-b98661a9b996), 2013, as submitted to the Canadian Journal of Physics.
"""

nbAppScript "data/what_is_the_sound_of_snow/app.nim"

nbSave
