## Twelve old melodies, and an instrument to play them on: every sound of the post *Name that tune* is made here, from the notes
## as text. The melodies are free for all to use: nobody has owned them for a long time. They were typed from memory for this post.
## `invent` makes a song nobody wrote.
when defined(nimony): import std/syncio
import nimarray

const rate* = 8000               ## samples a second, a telephone's

type Song* = object
  name*, origin*, notes*: string  ## a note is a letter, perhaps `#`, its octave, `:` and how many ticks it lasts; `-` is a rest
  tick*: float                   ## seconds
  bright*: float                 ## how much of the higher waves the instrument has
  rings*: float                  ## how many seconds a note takes to fade to a third

func song(name, origin: string; tick, bright, rings: float; notes: string): Song =
  Song(name: name, origin: origin, tick: tick, bright: bright, rings: rings, notes: notes)

const songs* = [
  song("Frère Jacques", "French round, 18th century", 0.17, 0.5, 0.35,
    "C4:2 D4:2 E4:2 C4:2 C4:2 D4:2 E4:2 C4:2 E4:2 F4:2 G4:4 E4:2 F4:2 G4:4 G4:1 A4:1 G4:1 F4:1 E4:2 C4:2 " &
    "G4:1 A4:1 G4:1 F4:1 E4:2 C4:2 C4:2 G3:2 C4:4 C4:2 G3:2 C4:4"),
  song("Ode to Joy", "Ludwig van Beethoven, 1824", 0.16, 0.7, 0.5,
    "F#4:2 F#4:2 G4:2 A4:2 A4:2 G4:2 F#4:2 E4:2 D4:2 D4:2 E4:2 F#4:2 F#4:3 E4:1 E4:4 " &
    "F#4:2 F#4:2 G4:2 A4:2 A4:2 G4:2 F#4:2 E4:2 D4:2 D4:2 E4:2 F#4:2 E4:3 D4:1 D4:4 " &
    "E4:2 E4:2 F#4:2 D4:2 E4:2 F#4:1 G4:1 F#4:2 D4:2 E4:2 F#4:1 G4:1 F#4:2 E4:2 D4:2 E4:2 A3:4"),
  song("Twinkle, twinkle", "Ah ! vous dirai-je, maman, French, 18th century", 0.2, 0.4, 0.45,
    "C5:2 C5:2 G5:2 G5:2 A5:2 A5:2 G5:4 F5:2 F5:2 E5:2 E5:2 D5:2 D5:2 C5:4 " &
    "G5:2 G5:2 F5:2 F5:2 E5:2 E5:2 D5:4 G5:2 G5:2 F5:2 F5:2 E5:2 E5:2 D5:4 C5:2 C5:2 G5:2 G5:2 A5:2 A5:2 G5:4"),
  song("Jingle Bells", "James Lord Pierpont, 1857", 0.14, 0.8, 0.3,
    "B4:2 B4:2 B4:4 B4:2 B4:2 B4:4 B4:2 D5:2 G4:3 A4:1 B4:8 C5:2 C5:2 C5:3 C5:1 C5:2 B4:2 B4:2 B4:1 B4:1 " &
    "B4:2 A4:2 A4:2 B4:2 A4:4 D5:4 B4:2 B4:2 B4:4 B4:2 B4:2 B4:4 B4:2 D5:2 G4:3 A4:1 B4:8 " &
    "C5:2 C5:2 C5:3 C5:1 C5:2 B4:2 B4:2 B4:1 B4:1 D5:2 D5:2 C5:2 A4:2 G4:8"),
  song("Silent Night", "Franz Xaver Gruber, 1818", 0.13, 0.3, 0.8,
    "G4:3 A4:1 G4:2 E4:6 G4:3 A4:1 G4:2 E4:6 D5:4 D5:2 B4:6 C5:4 C5:2 G4:6 A4:4 A4:2 C5:3 B4:1 A4:2 G4:3 A4:1 G4:2 E4:6 " &
    "A4:4 A4:2 C5:3 B4:1 A4:2 G4:3 A4:1 G4:2 E4:6 D5:4 D5:2 F5:3 D5:1 B4:2 C5:6 E5:6 C5:3 G4:1 E4:2 G4:3 F4:1 D4:2 C4:12"),
  song("Greensleeves", "English, 1580", 0.13, 0.6, 0.6,
    "A4:2 C5:4 D5:2 E5:3 F#5:1 E5:2 D5:4 B4:2 G4:3 A4:1 B4:2 C5:4 A4:2 A4:3 G#4:1 A4:2 B4:4 G#4:2 E4:4 A4:2 " &
    "C5:4 D5:2 E5:3 F#5:1 E5:2 D5:4 B4:2 G4:3 A4:1 B4:2 C5:3 B4:1 A4:2 G#4:3 F#4:1 G#4:2 A4:6 A4:6 " &
    "G5:6 G5:3 F#5:1 E5:2 D5:4 B4:2 G4:3 A4:1 B4:2 C5:4 A4:2 A4:3 G#4:1 A4:2 B4:4 G#4:2 E4:6"),
  song("Für Elise", "Ludwig van Beethoven, 1810", 0.15, 0.55, 0.4,
    "E5:1 D#5:1 E5:1 D#5:1 E5:1 B4:1 D5:1 C5:1 A4:3 C4:1 E4:1 A4:1 B4:3 E4:1 G#4:1 B4:1 C5:3 E4:1 " &
    "E5:1 D#5:1 E5:1 D#5:1 E5:1 B4:1 D5:1 C5:1 A4:3 C4:1 E4:1 A4:1 B4:3 E4:1 C5:1 B4:1 A4:3 B4:1 C5:1 D5:1 " &
    "E5:3 G4:1 F5:1 E5:1 D5:3 F4:1 E5:1 D5:1 C5:3 E4:1 D5:1 C5:1 B4:4 E5:1 D#5:1 E5:1 D#5:1 E5:1 B4:1 D5:1 C5:1 " &
    "A4:3 C4:1 E4:1 A4:1 B4:3 E4:1 G#4:1 B4:1 C5:3"),
  song("Minuet in G", "Christian Petzold, about 1725", 0.18, 0.9, 0.25,
    "D5:2 G4:1 A4:1 B4:1 C5:1 D5:2 G4:2 G4:2 E5:2 C5:1 D5:1 E5:1 F#5:1 G5:2 G4:2 G4:2 C5:2 D5:1 C5:1 B4:1 A4:1 " &
    "B4:2 C5:1 B4:1 A4:1 G4:1 F#4:2 G4:1 A4:1 B4:1 G4:1 A4:6 D5:2 G4:1 A4:1 B4:1 C5:1 D5:2 G4:2 G4:2 " &
    "E5:2 C5:1 D5:1 E5:1 F#5:1 G5:2 G4:2 G4:2 C5:2 D5:1 C5:1 B4:1 A4:1 B4:2 C5:1 B4:1 A4:1 G4:1 A4:2 B4:1 A4:1 G4:1 F#4:1 G4:6"),
  song("Korobeiniki", "Russian, 1861", 0.19, 0.75, 0.35,
    "E5:2 B4:1 C5:1 D5:2 C5:1 B4:1 A4:2 A4:1 C5:1 E5:2 D5:1 C5:1 B4:3 C5:1 D5:2 E5:2 C5:2 A4:2 A4:4 -:1 " &
    "D5:2 F5:1 A5:2 G5:1 F5:1 E5:3 C5:1 E5:2 D5:1 C5:1 B4:2 B4:1 C5:1 D5:2 E5:2 C5:2 A4:2 A4:4 " &
    "E5:2 B4:1 C5:1 D5:2 C5:1 B4:1 A4:2 A4:1 C5:1 E5:2 D5:1 C5:1 B4:3 C5:1 D5:2 E5:2 C5:2 A4:2 A4:4"),
  song("When the Saints", "American spiritual", 0.13, 0.85, 0.5,
    "F4:2 A4:2 A#4:2 C5:10 F4:2 A4:2 A#4:2 C5:10 F4:2 A4:2 A#4:2 C5:4 A4:4 F4:4 A4:4 G4:10 " &
    "A4:2 A4:2 G4:2 F4:6 F4:2 A4:4 C5:4 C5:2 A#4:10 A4:2 A#4:2 C5:4 A4:4 F4:4 G4:4 F4:12"),
  song("Auld Lang Syne", "Scottish, printed with these notes in 1799", 0.16, 0.65, 0.7,
    "C4:2 F4:3 F4:1 F4:2 A4:2 G4:3 F4:1 G4:2 A4:2 F4:3 F4:1 A4:2 C5:2 D5:6 D5:2 C5:3 A4:1 A4:2 F4:2 G4:3 F4:1 G4:2 A4:2 " &
    "F4:3 D4:1 D4:2 C4:2 F4:6 D5:2 C5:3 A4:1 A4:2 F4:2 G4:3 F4:1 G4:2 D5:2 C5:3 A4:1 A4:2 C5:2 D5:6"),
  song("Can-can", "Jacques Offenbach, 1858", 0.15, 0.95, 0.2,
    "C5:4 D5:1 F5:1 E5:1 D5:1 G5:2 G5:2 G5:1 A5:1 E5:1 F5:1 D5:2 D5:2 D5:1 F5:1 E5:1 D5:1 C5:1 C6:1 B5:1 A5:1 G5:1 F5:1 E5:1 D5:1 " &
    "C5:4 D5:1 F5:1 E5:1 D5:1 G5:2 G5:2 G5:1 A5:1 E5:1 F5:1 D5:2 D5:2 D5:1 F5:1 E5:1 D5:1 C5:1 G5:1 D5:1 E5:1 C5:4 " &
    "C5:4 D5:1 F5:1 E5:1 D5:1 G5:2 G5:2 G5:1 A5:1 E5:1 F5:1 D5:2 D5:2 D5:1 F5:1 E5:1 D5:1 C5:1 C6:1 B5:1 A5:1 G5:1 F5:1 E5:1 D5:1")]

type Note* = object
  key*: int                      ## half tones above the C of octave 0, or -1 for a rest
  ticks*: int

func notesOf*(text: string): seq[Note] =
  ## The notes of a melody, read from its text.
  const halfTones = [9, 11, 0, 2, 4, 5, 7]   # A B C D E F G
  result = @[]
  var i = 0
  while i < text.len:
    var key = -1
    if text[i] != '-':
      key = halfTones[ord(text[i]) - ord('A')]
      if text[i + 1] == '#':
        inc key
        inc i
      inc i
      key += 12 * (ord(text[i]) - ord('0'))
    i += 2                       # the octave, or the rest, and the colon
    var ticks = 0
    while i < text.len and text[i] != ' ':
      ticks = 10 * ticks + ord(text[i]) - ord('0')
      inc i
    result.add Note(key: key, ticks: ticks)
    inc i

proc hertz*(key: float): float {.raises: ArrayError.} =
  ## The A of octave 4 is 440, and twelve half tones double it.
  toFloat(440.0 * 2.0 ^ asarray((key - 57.0) / 12.0))

proc pluck*(pitch, seconds, bright, rings: float): Array {.raises: ArrayError.} =
  ## One note of a plucked string: six waves at 1, 2, 3 ... times the pitch, each weaker than the one before, that fade.
  let t = arange(int(seconds * float(rate))) / float(rate)
  let k = arange(1, 7)[_, newaxis]
  let waves = sin(2.0 * pi * pitch * k * t) * exp(-k * t / (rings * 2.0)) * bright ^ (k - 1)
  sum(waves, axis = 0) * exp(-t / rings) * minimum(t * 200.0, 1.0)

proc play*(notes: seq[Note]; tick, bright, rings: float; higher = 0.0): Array {.raises: ArrayError.} =
  ## The notes one after the other. `higher` moves them all, in half tones.
  var parts: seq[Array] = @[]
  for note in notes:
    let long = float(note.ticks) * tick
    parts.add(if note.key < 0: zeros(int(long * float(rate))) else: pluck(hertz(float(note.key) + higher), long, bright, rings))
  let all = concat(parts)
  0.5 * all / max(abs(all))

proc play*(s: Song; higher = 0.0; faster = 1.0): Array {.raises: ArrayError.} =
  play(notesOf(s.notes), s.tick / faster, s.bright, s.rings, higher)

proc invent*(rng: RandomState): Array {.raises: ArrayError.} =
  ## A song nobody wrote: a walk on a scale, a few steps at a time, for about sixteen seconds.
  var notes: seq[Note] = @[]
  const scale = [0, 2, 4, 5, 7, 9, 11]
  let home = 48 + rng.randint(0, 12)
  let tick = rng.uniform(0.12, 0.2)
  let bright = rng.uniform(0.3, 0.95)
  let rings = rng.uniform(0.2, 0.8)
  var step = 3
  var long = 0
  while float(long) * tick < 16.0:
    step = min(max(step + rng.randint(-2, 3), 0), 13)
    let ticks = [1, 1, 2, 2, 2, 3, 4][rng.randint(0, 7)]
    notes.add Note(key: home + scale[step mod 7] + 12 * (step div 7), ticks: ticks)
    long += ticks
  play(notes, tick, bright, rings)

proc loudness*(x: Array): float {.raises: ArrayError.} = toFloat(sqrt(mean(x ^ 2)))

proc inNoise*(clip: Array; noise: float; rng: RandomState): Array {.raises: ArrayError.} =
  ## The clip with a hiss `noise` times as loud as it.
  clip + noise * loudness(clip) * rng.randn(clip.shape[0])
