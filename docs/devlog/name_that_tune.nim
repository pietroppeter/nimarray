## devlog: 26 Dec 2026 06:20 side.24 | Name that tune | A few seconds of an old song, buried in noise, and a program that says which one it is. How Shazam does it, rebuilt with arrays: keep only the brightest points of a sound, and count how many agree.
## kind: side
import std/[strutils, strformat, json, math]
import nimib
import ../blocks
import nimarray
import nimarray/draw
import data/name_that_tune/[tunes, shazam, telephone, pictures, boards, check]
from data/a_sound_as_a_picture/picture import picture

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/picture.nim", "Draws a spectrogram, from the post A sound as a picture")
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/audio.nim", "The browser's loudspeaker for an array, from the same post")
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/loudspeaker.nim", "The loudspeaker itself, from the same post")

let here = docsDir / "devlog" / "data" / "name_that_tune"
let study = parseFile(here / "study.json")
let noises = study["noises"].to(seq[float])

proc rates(what: string): seq[float] = study[what].to(seq[float])
proc percent(x: float): string = wholeNumber(round(100 * x)) & "%"
proc at(what: string; noise: float): string = percent(rates(what)[noises.find(noise)])
proc half(what: string): float =
  ## How loud the noise is when half of the songs are named.
  let y = rates(what)
  for i in 1 ..< y.len:
    if y[i] < 0.5: return noises[i - 1] + (y[i - 1] - 0.5) / (y[i - 1] - y[i]) * (noises[i] - noises[i - 1])
proc one(x: float): string = formatFloat(x, ffDecimal, 1)
proc again(how: string): float =
  for a in study["again"]:
    if a["how"].getStr == how: return a["right"].getFloat
  doAssert false, how

var targets = ""
for line in readFile(here / "targets.txt").strip.splitLines:
  doAssert "tunes: ok" in line, line
  targets.add "| " & line.split(" | ")[0] & " | ok |\n"

# the twelve songs, heard once
var sounds: seq[Array]
var sky: seq[Stars]
for s in songs:
  sounds.add play(s)
  sky.add starsOf(strengths(sounds[^1]))
let lib = libraryOf(sky)

nbText: &"""
A telephone hears four seconds of a song in a noisy room, and says its name. Shazam was doing it by 2003, when its Avery Wang wrote seven pages on how. This post
rebuilds it in about ninety lines of nimarray, and lets you try to fool it.

- **It keeps almost nothing of the sound**: only the strongest points of its picture, like the stars on a map of the sky. Noise adds false stars and hides some true ones, and enough are left.
- **It asks for pairs of stars, and lets them vote.** A song wins when many pairs agree on *where in the song* we are.
- **In a library of {study["songs"].getInt} songs**, four seconds are named right {at("4", 3.0)} of the time under a hiss three times as loud as the music.
- **It does not know a tune at all.** It knows a recording. Play the same notes a half tone higher and it is lost.
"""

nbText: """
## Try it

Press **play me a tune**. You hear four seconds from the middle of one of twelve old songs, under a hiss. Name it before the program does.
"""

let first = listen(5, 2, randomState(5))
nbInteractive("listen", listenPanel(first, lib, sky) & "<div hidden data-sky=\"" & asText(sky) & "\"></div>", """
**The stars it hears, and the votes they give.** The bars grow while the tune plays, and one pulls away. Now and then it plays a song that is not in the library, made up on the spot: then it should say so.
""")

nbHowMade """
**1. The song.** Its notes are text (`"A4:2 C5:4 ..."`: a letter, an octave, and how long). Each becomes a plucked string, six waves that fade:
""" & codeOf("tunes.nim", "pluck") & """

**2. The room.** The hiss is random numbers added to the samples:
""" & codeOf("tunes.nim", "inNoise") & """

**3. The answer.** Every quarter of a second, the stars heard so far go through `pairsOf` and `vote`, explained below. The page carries the stars of the twelve songs, not their sound. A song is named when it has at least five votes, and twice as many as the next:
""" & codeOf("shazam.nim", "sure") & """

**4. The drawing** is SVG text, written by `starSheet` and `ballotBox` in `pictures.nim`, and the sound is handed to the browser by `audio.nim`, both at the end of this page.

**References.** The method: Avery Li-Chun Wang, [*An Industrial-Strength Audio Search Algorithm*](https://www.princeton.edu/~cuff/ele201/files/Wang03-shazam.pdf), 2003. The songs are old and free for all to use; each is named with its origin when it is played.
"""

nbText: """
## First, a telephone's keys

Before a song, something easier. Each key of a push-button telephone plays **two pitches at once**: one says its row, the other its column. The exchange listens, finds the two pitches, and knows the key.

| | 1209 hertz | 1336 | 1477 |
|---|:---:|:---:|:---:|
| **697 hertz** | 1 | 2 | 3 |
| **770** | 4 | 5 | 6 |
| **852** | 7 | 8 | 9 |
| **941** | * | 0 | # |

With only seven pitches to look for, there is no need to try them all. [A sound as a picture](../a-sound-as-a-picture/) explains how to ask a sound for one pitch: multiply it by a wave that turns at that speed, and add up. For all the keys pressed and all seven pitches, that is one matrix product:
"""

nbText: codeOf("telephone.nim", "sevenPitches", "keysIn")

nbCode:
  let call = dial("5550142")
  let noisyCall = call + 2.0 * loudness(call) * randomState(1).randn(call.shape[0])
  echo numberIn(noisyCall)

let strongest = block:
  let s = sevenPitches(noisyCall)
  var all: seq[int]
  for i in 0 ..< 7:
    all.add 7 * i + toInt(argmax(s[i, 0 ..< 4]))
    all.add 7 * i + 4 + toInt(argmax(s[i, 4 .. _]))
  all

nbFigure "**A number, read from its sound.** A row for each key pressed, 5 5 5 0 1 4 2, and a column for each pitch: 697, 770, 852, 941, then 1209, 1336, 1477. The marked tiles are the strongest of each group. The first row has 770 and 1336: a 5.":
  draw(round(sevenPitches(noisyCall) * 100.0) / 100.0, mark = strongest)

nbInteractive("dial", dialPanel(Dialled(strength: newSeq[float](7))), """
**Dial.** Each key makes its sound when you press it, for 0.4 seconds. The program hears the key and the hiss together, and never sees which key it was: it listens to the first tenth of a second. A key it misread is shaded.
""")

nbText: &"""
How much hiss does it take? We dialled 3,000 keys at each level. Up to three times as loud as the key, none is misread. At five times it is {percent(study["keysWrong"][5].getFloat)}, at ten times {percent(study["keysWrong"][8].getFloat)}.

The hiss is spread over every pitch, and the key is in two. Looking only there leaves nearly all of the hiss out. **That is the trick for songs too: look where the music is strongest, and forget the rest.** But a song can have any pitch at any moment, and we do not know what to look for.

## Stars

So take the whole picture of the sound, a [spectrogram](../a-sound-as-a-picture/): time to the right, pitch upwards, darker where a pitch is stronger. Then keep only the points that are stronger than everything around them:
"""

nbText: codeOf("shazam.nim", "strengths", "starsOf")

const columns = 64
let
  long = (columns - 1) * hop + piece
  clip = sounds[7][3 * rate ..< 3 * rate + long]
  loud = inNoise(clip, 3.0, randomState(3))
  (x0, x1) = (strengths(clip), strengths(loud))
  (s0, s1) = (starsOf(x0), starsOf(x1))
  clipSeconds = float(columns) / columnsPer
  kept0 = isin(s0.time * 1024 + s0.pitch, s1.time * 1024 + s1.pitch)
  kept1 = isin(s1.time * 1024 + s1.pitch, s0.time * 1024 + s0.pitch)

proc withStars(x: Array; s: Stars; same: Array; label: string): string =
  # the rows two by two, the stronger of each pair, to keep the drawing small
  let half = max(reshape(x[_, 0 ..< 512], [x.shape[0], 256, 2]), axis = 2)
  over(picture(half, 1500.0, clipSeconds, rate, label), s, clipSeconds, 1500.0, toBools(same))

nbSvg(withStars(x0, s0, kept0, "Spectrogram of two seconds of the Minuet in G, with its stars"), "**Two seconds of the Minuet in G**, and its stars. Each note is a stack of lines: its pitch, and weaker ones at two, three, four times the pitch.")
nbSvg(withStars(x1, s1, kept1, "The same two seconds in noise, with their stars"), "**The same two seconds under a hiss three times as loud.** The purple stars are in both pictures, in the same place. The pale ones are in one only: here they belong to the hiss, or were pushed a little to the side by it.")

nbHowMade """
The clip starts at second 3 of the minuet. Both pictures are the array `strengths(clip)`, drawn by `picture` of the post [A sound as a picture](../a-sound-as-a-picture/); `over` puts the stars on it:
""" & codeOf("pictures.nim", "over") & """

A star is purple when `isin` finds the same column and row among the stars of the other picture.
"""

var survive = 0.0
for i, sound in sounds:
  let part = sound[3 * rate ..< 7 * rate]
  let (a, b) = (starsOf(strengths(part)), starsOf(strengths(inNoise(part, 3.0, randomState(i)))))
  survive += toFloat(mean(astype(agreeing(a, b, 0), dtFloat64))) / float(songs.len)

nbText: &"""
The clean clip has {s0.time.shape[0]} stars, and {toInt(sum(astype(kept0, dtInt64)))} of them survive. The noisy one has {s1.time.shape[0]}. Over all twelve songs, {percent(survive)} of the stars come through such a hiss exactly in their place. That sounds hopeless, and it is plenty.

The brightness of a star is thrown away: a loudspeaker that is weak in the bass changes how strong a point is, and hardly ever where it is.

Wang calls the result a *constellation map*, and gives a picture for the search. Print the stars of a song on a long strip of paper, and those of the clip on a sheet of clear plastic. Slide the plastic along the paper. At one place, many stars fall on stars. He calls it "a kind of astronavigation".

`largestAround` finds the largest number near each point. The library has no function for it, so it slides the picture over itself, a place at a time, and keeps the larger:
"""

nbText: codeOf("shazam.nim", "largestAround")

nbText: """
## Pairs of stars

Sliding a sheet along two million songs is slow. We want to look things up, as in the index of a book. But one star says very little: many songs have something at 440 hertz.

Two stars say much more. Take a star, and one that follows it closely. Write down three numbers: **the pitch of the first, how much higher the second is, and how much later.** None of them depends on when the listening began, so a pair has the same three numbers in the song and in the clip.
"""

let early = sky[5].upTo(int(6.0 * columnsPer))
let chosen = block:
  let (t, p) = (toInts(early.time), toInts(early.pitch))
  var best = 0
  for i in 0 ..< t.len:
    if abs(float(t[i]) / columnsPer - 1.8) + abs(float(p[i]) - 100.0) / 60.0 < abs(float(t[best]) / columnsPer - 1.8) + abs(float(p[best]) - 100.0) / 60.0: best = i
  best

nbSvg(zone(Sky(start: 0.0, seconds: 6.0, top: 2500.0, tall: 190.0), early, chosen, "One star of Greensleeves and the stars it is paired with"),
  "**One star and its pairs**, in the first six seconds of Greensleeves. Its partners are the stars up to two seconds later and up to 1000 hertz higher or lower.")

nbHowMade """
`zone` draws the stars, the box and a line for each partner, with the same limits that `pairsOf` uses (`farthest` and `widest`):
""" & codeOf("pictures.nim", "zone")

nbText: codeOf("shazam.nim", "pairsOf")

nbText: """
`s.time - s.time[_, newaxis]` is a table: every star against every star, how much later. The mask keeps the close ones, and `nonzero` says which they are. The three numbers are packed into one whole number, the `key`.

How much better is a pair?
"""

nbCode:
  proc places(all, wanted: Array): float =
    ## In how many places of `all` an item of `wanted` is found, on average.
    let order = sort(all)
    toFloat(mean(astype(searchsorted(order, wanted, side = "right") - searchsorted(order, wanted), dtFloat64)))

  var rowsOfAll: seq[Array]
  for s in sky: rowsOfAll.add s.pitch
  let heardStars = starsOf(strengths(loud))
  let heardPairs = pairsOf(heardStars)
  let ofStar = places(concat(rowsOfAll), heardStars.pitch) / float(concat(rowsOfAll).shape[0])
  let ofPair = places(lib.key, heardPairs.key) / float(lib.key.shape[0])
  echo "a star is found at 1 place in ", toInt(round(1.0 / ofStar)), " of the library"
  echo "a pair is found at 1 place in ", toInt(round(1.0 / ofPair))

nbText: &"""
Wang's own count: with 10 bits for each number, a pair has 30 bits where a star has 10, so it is about a million times more particular. There are ten times more of them to store and to ask for, on both sides, and the search is still about 10,000 times faster.

In our library the gain is {insertSep($toInt(round(ofStar / ofPair)), ',')}, not a million: twelve melodies use the same few pitches again and again.

The price is that both stars of a pair must survive the noise. There are so many pairs that enough do.

## A library in order

The library is one long list: every pair of every song, with the song's number and the time of the first star, **sorted by key**. That is how a dictionary works, and the search is the same: open it in the middle, and go left or right.
"""

nbText: codeOf("shazam.nim", "library", "matches")

nbText: &"""
`searchsorted` finds where each key begins in the list, and where it ends. The last three lines turn those beginnings and ends into one list of all the places between them, with no loop: `repeat` with an array of counts, and `cumulativeSum`.

The twelve songs make {insertSep($lib.key.shape[0], ',')} pairs. Wang's library was the same thing: a sorted list, 32 bits for the pair and 32 for the song and the time.

## The vote

A pair that is found says two things: a song, and a time in it. Many of these are chance. The same two notes, the same time apart, come back in other songs, which is after all what music is made of.

But if we are really hearing Greensleeves from second 3, then **every true pair says that the listening began at second 3**. Pairs found by chance say anything. So subtract the time in the clip from the time in the song, and count:
"""

nbText: codeOf("shazam.nim", "vote")

let four = inNoise(sounds[5][3 * rate ..< 7 * rate], 3.0, randomState(3))
let result4 = vote(lib, pairsOf(four))
let counts4 = toInts(result4.count)
doAssert winner(result4) == 5
let second = toInts(argsort(result4.count, descending = true))[1]
let ballots = block:
  let m = matches(lib, pairsOf(four))
  var all: seq[Ballots]
  for i in [5, second]: all.add Ballots(name: songs[i].name, at: toInts((m.there - m.here)[m.song == i]))
  all

nbSvg(placesPicture(ballots, 19.0, (counts4[5] + 9) div 10 * 10, "Votes for each starting place in two songs"),
  &"**Where each pair says we are.** Four seconds of Greensleeves from second 3, under the same hiss. Above, {counts4[5]} pairs agree on one place, and it is second 3. Below, the song that comes second, {songs[second].name}: its best place has {counts4[second]}.")

nbHowMade """
`matches` gives the song, the time in it and the time in the clip for every pair found. The bars count `there - here`, for one song at a time:
""" & codeOf("pictures.nim", "placesPicture")

nbText: &"""
That one tall line is the whole answer. It also says where in the song we are, which nobody asked. A song with a chorus has more than one tall line, one for each time the same notes come back, and an earlier verse sometimes wins.

## How much noise can it take?

Twelve songs are few. For a real test we made up {study["songs"].getInt - songs.len} more, random walks on a scale, for {one(study["hours"].getFloat)} hours of music and {one(study["pairs"].getFloat / 1e6)} million pairs. That is a hard library: every song is in the same few scales, on much the same instrument. We played clips from all over it, {study["tries"].getInt} for each point:
"""

nbSvg(curves(noises, @[
    Curve(name: "8 seconds", y: rates("8"), at: 6, colour: "primary"),
    Curve(name: "4", y: rates("4"), at: 5, colour: "secondary"),
    Curve(name: "2", y: rates("2"), at: 3, colour: "success"),
    Curve(name: "1", y: rates("1"), at: 0, colour: "neutral-7"),
    Curve(name: "4, other songs", y: rates("crowd 4"), at: 2, colour: "secondary", dashed: true)],
    "How often the right song is named, by loudness of the noise and seconds heard", "how loud the noise is, beside the music", "songs named right"),
  "**How often the right song is named**, among 500. A solid line is a hiss, for clips of 8, 4, 2 and 1 seconds. The dashed line is four seconds with four other songs playing at the same time.")

nbHowMade """
`study.nim` (at the end of this page) made the songs, cut the clips and counted. A clip is right when the song with most votes is its own. `inNoise` sets the loudness, measured as the root of the mean square of the samples. The songs are invented like this:
""" & codeOf("tunes.nim", "invent")

nbText: &"""
- **Time is worth a lot.** One second, with no noise at all, is enough for only {at("1", 0.0)}. Eight seconds still give {at("8", 6.0)} at six times the loudness of the music.
- **Music is a worse noise than a hiss.** Four songs at once put their own stars just where ours are. Half are missed when they are {one(half("crowd 4"))} times as loud as the song; with a hiss it takes {one(half("4"))} times.
- **Two songs at once are both there.** With two songs equally loud, both came first and second in {percent(study["both"].getFloat)} of the tries. Wang calls this *transparency*: a star map can be two star maps.

Wang's test had 10,000 real tracks and the noise of a pub. Half of the clips were named when the noise was 1.4 times as loud as the music for clips of five seconds, twice for ten, and 2.8 times for fifteen (he says it in decibels: −3, −6 and −9). His numbers and ours are not a race: other music, another noise, another library.

## What it does not know

The same twelve tunes were played again, each time changed a little, and looked up among the 500:

| played again | named right |
|---|---:|
| the same recording | {percent(again("the same recording"))} |
| on another instrument | {percent(again("on another instrument"))} |
| 1% faster | {percent(again("1% faster"))} |
| 3% faster | {percent(again("3% faster"))} |
| 10% faster | {percent(again("10% faster"))} |
| a quarter of a half tone higher | {percent(again("a quarter of a half tone higher"))} |
| a half tone higher | {percent(again("a half tone higher"))} |

You would name every one of these. The program names a few of them by looking at something else than you do: not at the melody, but at exact pitches at exact moments. The other instrument passes because our player keeps perfect time, which no human does.

Wang says it plainly: the method "is not expected to generalize to live recordings". And he found a use for that. Several artists were recognised by Shazam *in concert*. They "either have extremely accurate and reproducible timing (with millisecond precision), or are more plausibly lip synching".

## Shazam's, and ours

In 2003 there was no app. You **called a number**, held the telephone to the music for up to 15 seconds, and got the title by text message. It was live in Germany, Finland and the United Kingdom, with half a million users and 1.8 million tracks. What came down the line was a voice call, squeezed by a codec made for speech.

| | Shazam in 2003 | here |
|---|---|---|
| samples a second | 8,000 | 8,000 |
| stars | the strongest of their surroundings, thinned out evenly | the strongest of their surroundings |
| pairs for a star | a fixed number, such as 10 | all in the box, about {wholeNumber(round(float(lib.key.shape[0]) / float(concat(rowsOfAll).shape[0])))} |
| a key | up to 10 bits for each of the three numbers | 9, 8 and 6 |
| library | a sorted list | a sorted list |
| the winner | most pairs that agree on a place | the same |
| when to say "I do not know" | from the votes of wrong songs, for a chosen rate of mistakes | twice the votes of the next song |
| songs | 1.8 million, real | {study["songs"].getInt}, made here |
| the way to the program | a microphone, a room, a voice call | a hiss is added |

Our rule for "I do not know" is the weakest part. With a hiss twice as loud as the music, it names {percent(study["right and sure"].getFloat)} of the songs that are in a library of 250, and wrongly names {percent(study["strangers named"].getFloat)} of those that are not. Nothing here was tried through a real microphone, and echoes are missing altogether.

## Is it right?

`check.nim` finds the stars again with plain loops, counts the votes again by comparing every pair with every pair, names each of the twelve songs in a hiss, and reads a telephone number back. It runs when this page is built, and was run on the three targets:
"""

nbCode:
  echo checkTunes()

nbText: &"""
| target | |
|---|---|
{targets}
The study was run once, on Nim 2 in C, and its numbers are in `study.json`. The boards were pressed in a Chromium of the size of a phone. The melodies were typed from memory, not copied from a score.

## What this taught nimarray

Nothing changes in `src/`.

- **The functions for lists of things are enough for a search engine.** `nonzero`, `searchsorted`, `repeat` with counts, `uniqueCounts` and `isin` had not met in one program before. They fitted together as typed.
- **The largest number of a neighbourhood is missing.** `largestAround` takes one `maximum` for each place it slides. SciPy has it as `maximum_filter`. One program is not enough to add it: it is written here for the next one that needs it.
- **The backend that records caught a mistake again.** `zeros` for the edge of the picture was made on the default backend, not on the picture's. `like = x` fixes it. [A sound as a picture](../a-sound-as-a-picture/) fell into the same hole, and the user guide warns of it; a check on the tape is what finds it.

This post took in another quest of the list, *Which keys were pressed?*.

## Sources

- Avery Li-Chun Wang, [*An Industrial-Strength Audio Search Algorithm*](https://www.princeton.edu/~cuff/ele201/files/Wang03-shazam.pdf), ISMIR 2003: the method, the numbers and all the quotes.
- Wikipedia, [*DTMF signaling*](https://en.wikipedia.org/wiki/DTMF_signaling): the pitches of a telephone's keys.
- This repository: [A sound as a picture](../a-sound-as-a-picture/), for the spectrogram and the loudspeaker, and [Fourier transforms](../fourier-transforms/), for `rfft`.
"""

nbAppScript "data/name_that_tune/app.nim"

nbSave
