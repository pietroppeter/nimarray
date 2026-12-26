## The two boards to press of the post *Name that tune*, as HTML: the page calls these when it is built, for what is shown before a
## press, and app.nim after every press.
import std/strutils
import nimarray
import tunes, shazam, telephone, pictures

const
  seconds* = 4                                       ## how long the telephone listens
  noises* = [0.0, 1.0, 3.0, 6.0]                     ## how many times as loud as the tune the hiss is
  noiseNames* = ["none", "as loud", "3 times", "6 times"]

type Listening* = object
  ## What the telephone has heard: `song` is what was playing, or -1 for a song that is not in the library.
  song*, noise*: int
  clean*, sound*: Array
  stars*: Stars                  ## of all four seconds
  heard*: float                  ## seconds, so far
  from0*: float                  ## where the listening began in the song, in seconds
  playing*, bare*: bool          ## `bare` when what plays is the tune without the noise

func button(label, attrs: string; on = false): string =
  "<button type=\"button\" " & attrs & (if on: " class=\"app-on\"" else: "") & " aria-pressed=\"" & $on & "\">" & label & "</button>"

proc listen*(song, noise: int; rng: RandomState): Listening {.raises: ArrayError.} =
  ## Four seconds from somewhere in a song, in a noisy room.
  let whole = if song < 0: invent(rng) else: play(songs[song])
  let start = rng.randint(whole.shape[0] - seconds * rate)
  let clean = whole[start ..< start + seconds * rate]
  let sound = inNoise(clean, noises[noise], rng)
  Listening(song: song, noise: noise, clean: clean, sound: sound, stars: starsOf(strengths(sound)), heard: float(seconds), from0: float(start) / float(rate))

proc constellations*(text: string): seq[Stars] {.raises: ArrayError.} =
  ## The stars of every song, read from the page: `column,row` with spaces between, and a `;` after each song.
  for song in text.split(";"):
    var t, p: seq[int]
    for star in song.splitWhitespace:
      let at = star.find(',')
      var numbers = [0, 0]
      for i, c in star:
        if i != at: numbers[ord(i > at)] = 10 * numbers[ord(i > at)] + ord(c) - ord('0')
      t.add numbers[0]
      p.add numbers[1]
    if t.len > 0: result.add Stars(time: asarray(t), pitch: asarray(p))

proc asText*(all: seq[Stars]): string {.raises: ArrayError.} =
  for s in all:
    let (t, p) = (toInts(s.time), toInts(s.pitch))
    for i in 0 ..< t.len: result.add (if i > 0: " " else: "") & $t[i] & "," & $p[i]
    result.add ";"

proc shortNames*(): seq[string] =
  for s in songs: result.add s.name

proc libraryOf*(sky: seq[Stars]): Library {.raises: ArrayError.} =
  var pairs: seq[Pairs]
  for s in sky: pairs.add pairsOf(s)
  library(pairs, shortNames())

proc listenPanel*(b: Listening; lib: Library; sky: seq[Stars]): string {.raises: ArrayError.} =
  ## The stars heard so far, the votes they give, and what the program would say now.
  # a piece of the sound counts when all of it has been heard
  let ready = b.heard * columnsPer - 2.0
  let heard = b.stars.upTo(int(ready))
  let v = vote(lib, pairsOf(heard))
  let best = if sure(v): winner(v) else: -1
  var same = newSeq[bool](heard.time.shape[0])
  if best >= 0: same = toBools(agreeing(heard, sky[best], toInt(v.start[best])))
  let done = not b.playing
  result = "<div class=\"app-buttons\">" & button("▶ play me a tune", "data-new=\"1\"") &
    button(if b.playing: "■ stop" else: "▶ again", "data-again=\"1\"") & button("▶ without the hiss", "data-bare=\"1\"") & "</div>"
  result.add "<p class=\"app-note\">Hiss, beside the tune:</p><div class=\"app-buttons\">"
  for i, name in noiseNames: result.add button(name, "data-noise=\"" & $i & "\"", i == b.noise)
  result.add "</div><div class=\"app-drawing\">" & starSheet(Sky(start: 0.0, seconds: float(seconds), top: 2500.0, tall: 150.0), heard, same,
    "The stars heard so far", "a star of the song that is named", "any other star", (if b.playing: b.heard * columnsPer - 2.0 else: -1.0)) & "</div>"
  let say =
    if best >= 0: "<b>" & songs[best].name & "</b>"
    elif done: "<b>I do not know this one</b>"
    else: "listening"
  result.add "<p class=\"app-facts\"><span>after <b>" & formatFloat(b.heard, ffDecimal, 1) & " s</b></span> <span>" & say & "</span></p>"
  result.add "<div class=\"app-drawing\">" & ballotBox(shortNames(), toInts(v.count), best, "Votes for each of the twelve songs") & "</div>"
  if done and not b.bare:
    let truth = if b.song < 0: "a song that is not among the twelve: the program made it up a moment ago" else: songs[b.song].name & " (" & songs[b.song].origin & "), from second " & formatFloat(b.from0, ffDecimal, 1)
    result.add "<p class=\"app-note\">It was " & truth & ".</p>"

# ---- the telephone

type Dialled* = object
  noise*: int
  keys*, read*: string           ## what was pressed, and what was read from the sound
  strength*: seq[float]          ## of the seven pitches in the last key

const keyNoises* = [0.0, 2.0, 5.0, 10.0]

proc aloud*(d: Dialled; number: string; rng: RandomState): Array {.raises: ArrayError.} =
  ## The keys in the noise, for a person: each sounds for 0.4 s. A tenth of a second is enough for the program, but a telephone's
  ## loudspeaker may lose it.
  let clean = dial(number, held = 4 * pressed, rest = 2 * silent)
  clean + keyNoises[d.noise] * loudness(clean[0 ..< pressed]) * rng.randn(clean.shape[0])

proc press*(d: var Dialled; key: char; rng: RandomState): Array {.raises: ArrayError.} =
  ## The sound of one key in the noise, after reading the first tenth of a second of it.
  let sound = d.aloud($key, rng)
  if d.keys.len >= 12:
    d.keys = ""
    d.read = ""
  d.keys.add key
  let s = sevenPitches(sound[0 ..< pressed + silent])
  d.read.add keys[toInt(keysIn(s)[0])]
  d.strength = toFloats(s[0, _])
  sound

proc dialPanel*(d: Dialled): string =
  result = "<div class=\"app-keys app-buttons\">"
  for k in keys: result.add button($k, "data-key=\"" & $k & "\"")
  result.add "</div><p class=\"app-note\">Hiss, beside the key:</p><div class=\"app-buttons\">"
  for i, name in ["none", "2 times", "5 times", "10 times"]: result.add button(name, "data-hiss=\"" & $i & "\"", i == d.noise)
  var read = ""
  for i, c in d.read: read.add (if c == d.keys[i]: $c else: "<u>" & $c & "</u>")
  result.add "</div><p class=\"app-facts\"><span>you pressed <b>" & d.keys & "</b></span> <span>it read <b>" & read & "</b></span></p>"
  if d.keys.len > 0:
    result.add "<div class=\"app-buttons\">" & button("▶ play the whole number", "data-number=\"1\"") & "</div>"
  var names: seq[string]
  for h in rows: names.add $h
  for h in columns: names.add $h
  result.add "<div class=\"app-drawing\">" & sevenBars(d.strength, names, "How strong each of the seven pitches is in the last key") & "</div>"
