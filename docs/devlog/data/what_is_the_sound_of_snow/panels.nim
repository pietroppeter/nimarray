## The figures to press of the post *What is the sound of snow?*, as HTML: the page calls these when it is built, for what is shown before a
## press, and app.nim after every press.
import std/[strutils, base64]
import narry
import snow, pictures, flakes
from ../a_sound_as_a_picture/picture import picture, plotLeft, plotRight

type
  Clips* = object
    ## The two recordings, the loudness of their bands, and a picture of each.
    sound*: array[2, Array]          ## at -20 degrees, at 0 degrees
    db*: array[2, Array]
  Board* = object
    clip*: int                       ## which recording is shown
    cold*: int                       ## degrees under zero of the made snow
    crowd*: int                      ## which of `crowds`
    slower*: int                     ## which of `slowers`
    many*: bool                      ## a snowfall, not the flakes of 1987
    deep*: int                       ## centimetres of snow over the sound

const
  clipSeconds* = 5.0
  clipNames* = ["−20 °C", "0 °C"]
  crowds* = [20.0, 200.0, 2000.0, 16000.0]
  slowers* = [30.0, 100.0, 300.0]

func button(label, attrs: string; on = false): string =
  "<button type=\"button\" " & attrs & (if on: " class=\"app-on\"" else: "") & " aria-pressed=\"" & $on & "\">" & label & "</button>"

func slider(name, first, last: string; low, high, step, value: int): string =
  "<label class=\"app-slide\"><span>" & first & "</span><input type=\"range\" data-slide=\"" & name & "\" min=\"" & $low & "\" max=\"" & $high &
    "\" step=\"" & $step & "\" value=\"" & $value & "\"><span>" & last & "</span></label>"

proc samples*(wav: string): Array {.raises: ArrayError.} =
  ## The sound of a WAV file with 8 bits a sample.
  let start = wav.find("data") + 8
  var bytes = newSeq[int](wav.len - start)
  for i in 0 ..< bytes.len: bytes[i] = ord(wav[start + i])
  fromMuLaw(asarray(bytes))

proc clipsOf*(cold, warm: string): Clips {.raises: ArrayError.} =
  for i, wav in [cold, warm]:
    result.sound[i] = samples(wav)
    result.db[i] = curve(stepping(power(result.sound[i])))



proc bandLine*(db: Array; name: string; accent = 0; dashed = false): Line {.raises: ArrayError.} =
  Line(name: name, x: toFloats(centres(db)), y: toFloats(db), accent: accent, dashed: dashed)

# ---- two recordings

proc stepsButtons*(b: Board; playing = false): string =
  for i, name in clipNames: result.add button((if playing and i == b.clip: "■ " else: "▶ ") & name, "data-clip=\"" & $i & "\"", i == b.clip)

proc stepsView*(b: Board; c: Clips): string {.raises: ArrayError.} =
  let s = strengths(c.sound[b.clip])
  result = "<div class=\"app-drawing\">" & picture(s, 4000.0, clipSeconds, rate, "Steps in snow at " & clipNames[b.clip], height = 150.0).replace(
    "</svg>", "<line data-head x1=\"-9\" x2=\"-9\" y1=\"16\" y2=\"166\" stroke=\"var(--primary)\" stroke-width=\"2\"/></svg>") & "</div>"

proc stepsPanel*(b: Board; c: Clips): string {.raises: ArrayError.} =
  "<div class=\"app-buttons\" data-part=\"buttons\">" & stepsButtons(b) & "</div><div data-part=\"view\">" & stepsView(b, c) & "</div>"

# ---- a step made of clicks

proc between*(c: Clips; cold: int): Array {.raises: ArrayError.} =
  ## The loudness of the bands at a temperature: on a straight line between the two recordings.
  c.db[1] + (c.db[0] - c.db[1]) * (float(cold) / 20.0)

proc made*(b: Board; c: Clips; rng: RandomState): Array {.raises: ArrayError.} =
  walk(between(c, b.cold), crowds[b.crowd], rng)

proc madeView*(b: Board; c: Clips; sound: Array): string {.raises: ArrayError.} =
  "<div class=\"app-drawing\">" & wave(sound, float(sound.shape[0]) / float(rate), "Four steps made of clicks") & "</div><div class=\"app-drawing\">" &
    spectra(@[bandLine(between(c, b.cold), "the snow you made, at " & (if b.cold == 0: "0" else: "−" & $b.cold) & " °C", 1)], "How loud each pitch of the made snow is") & "</div>"

proc madePanel*(b: Board; c: Clips; sound: Array): string {.raises: ArrayError.} =
  result = "<div class=\"app-buttons\"><button type=\"button\" data-walk=\"1\">▶ take four steps</button></div>" & slider("cold", "0 °C", "−20 °C", 0, 20, 1, b.cold) &
    "<p class=\"app-note\">Clicks a second:</p><div class=\"app-buttons\" data-part=\"crowds\">"
  for i, x in crowds: result.add button($int(x), "data-crowd=\"" & $i & "\"", i == b.crowd)
  result.add "</div><div data-part=\"view\">" & madeView(b, c, sound) & "</div>"

# ---- flakes on water

proc pascals*(k: int): Array {.raises: ArrayError.} =
  var v: seq[float]
  for x in flakes[k]: v.add float(x) / 100.0
  asarray(v)

proc onWater*(b: Board; rng: RandomState): Array {.raises: ArrayError.} =
  ## Three seconds: a snowfall of bubbles, or the two flakes of 1987 one after the other, again and again.
  let slower = slowers[b.slower]
  if b.many: return snowfall(3.0, 9.0, slower, rng)
  let long = 1e-4 * slower
  var all: seq[Array] = @[zeros(1600)]
  for i in 0 ..< 8:
    let one = slowed(pascals(i mod 2), long)
    let rest = int(0.35 * float(rate)) - one.shape[0]
    all.add one * 0.35
    all.add zeros(max(rest, 0))
  concat(all)

proc waterView*(b: Board; sound: Array): string {.raises: ArrayError.} =
  "<div class=\"app-drawing\">" & wave(sound, float(sound.shape[0]) / float(rate), "Flakes that land on water, slowed down") & "</div><p class=\"app-facts\"><span>slowed <b>" &
    $int(slowers[b.slower]) & "</b> times</span> <span>122,700 waves a second become <b>" & $int(122656.0 / slowers[b.slower] + 0.5) & "</b></span></p>"

proc waterPanel*(b: Board; sound: Array): string {.raises: ArrayError.} =
  result = "<div class=\"app-buttons\"><button type=\"button\" data-flakes=\"0\">▶ two flakes of 1987</button><button type=\"button\" data-flakes=\"1\">▶ a snowfall</button></div>" &
    "<p class=\"app-note\">How many times slower:</p><div class=\"app-buttons\" data-part=\"slowers\">"
  for i, x in slowers: result.add button($int(x), "data-slower=\"" & $i & "\"", i == b.slower)
  result.add "</div><div data-part=\"view\">" & waterView(b, sound) & "</div>"

# ---- under the snow

proc deepView*(b: Board; c: Clips): string {.raises: ArrayError.} =
  let gone = fades(centres(c.db[0])) * float(b.deep)
  let at = toFloats(fades(asarray([500.0, 3000.0])) * float(b.deep))
  "<div class=\"app-drawing\">" & spectra(@[bandLine(c.db[0], "the steps in the open"), bandLine(c.db[0] - gone, "under " & $b.deep & " cm of snow", 1)],
    "How loud each pitch is under the snow", -60.0, marks = false) & "</div><p class=\"app-facts\"><span>500 hertz lose <b>" & formatFloat(at[0], ffDecimal, 1) &
    " dB</b></span> <span>3000 lose <b>" & formatFloat(at[1], ffDecimal, 1) & " dB</b></span></p>"

proc deepPanel*(b: Board; c: Clips): string {.raises: ArrayError.} =
  "<div class=\"app-buttons\"><button type=\"button\" data-deep=\"1\">▶ listen through the snow</button></div>" & slider("deep", "0 cm", "60 cm", 0, 60, 2, b.deep) &
    "<div data-part=\"view\">" & deepView(b, c) & "</div>"

proc packed*(wav: string): string = encode(wav)
proc unpacked*(text: string): string = decode(text)
const headFrom* = plotLeft()
const headTo* = plotRight(false)
