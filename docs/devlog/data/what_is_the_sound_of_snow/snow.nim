## The sound of snow, computed: the spectrum of a recorded step, a step made of random clicks, the bubble a snowflake leaves under water,
## and what a layer of snow does to a sound. It is narry used as any program would use it.
when defined(nimony): import std/syncio
import std/math
import narry

const
  rate* = 16000                 ## samples a second of the recordings
  piece* = 2048                 ## samples in a piece: an eighth of a second
  bands* = 34                   ## six in an octave, from 100 hertz to 4500

# ---- the squeak

proc fromMuLaw*(bytes: Array): Array {.raises: ArrayError.} =
  ## Samples between -1 and 1 from the 8 bits a telephone line gives each: a sign, 3 bits of size, 4 bits of digits.
  let b = 255 - astype(bytes, dtInt64)
  let size = astype((b and 15) * 2 + 33, dtFloat64) * 2.0 ^ astype((b shr 4) and 7, dtFloat64) - 33.0
  where(b >= 128, -size, size) / 8159.0

proc hann(n: int; like: Array): Array {.raises: ArrayError.} =
  0.5 - 0.5 * cos(2.0 * PI * arange(n, backend(like)) / float(n))

proc power*(sound: Array): Array {.raises: ArrayError.} =
  ## The strength of each pitch in each piece, squared: (pieces, piece div 2 + 1). The pieces overlap by half.
  let starts = arange(0, sound.shape[0] - piece + 1, piece div 2, backend = backend(sound))
  let pieces = sound[starts[_, newaxis] + arange(piece, backend(sound))]
  abs(rfft(pieces * hann(piece, sound))) ^ 2

proc strengths*(sound: Array): Array {.raises: ArrayError.} =
  ## For the picture of a sound: short pieces of 256 samples, one every 640, (pieces, 129).
  let starts = arange(0, sound.shape[0] - 255, 640, backend = backend(sound))
  abs(rfft(sound[starts[_, newaxis] + arange(256, backend(sound))] * hann(256, sound)))

proc hertz*(like: Array; n = piece; per = float(rate)): Array {.raises: ArrayError.} =
  ## The pitch of each column of `power`.
  arange(n div 2 + 1, backend(like)) * (per / float(n))

proc between*(p: Array; low, high: float): Array {.raises: ArrayError.} =
  ## The power of each piece from `low` hertz to `high`.
  let f = hertz(p)
  p ∙ astype(logicalAnd(f >= low, f < high), dtFloat64)

proc stepping*(p: Array): Array {.raises: ArrayError.} =
  ## The loudest quarter of the pieces, where a foot is on the snow.
  let e = between(p, 200.0, 6000.0)
  p[e > sort(e)[e.shape[0] * 3 div 4]]

proc highOverLow*(steps: Array): Array {.raises: ArrayError.} =
  ## Arabadzhi's two peaks: decibels of 1000-1600 hertz over 250-400, in each piece, in order.
  sort(10.0 * log10(between(steps, 1000.0, 1600.0) / between(steps, 250.0, 400.0)))

proc centres*(like: Array): Array {.raises: ArrayError.} =
  ## The middle of each band, in hertz.
  100.0 * 2.0 ^ (arange(bands, backend(like)) / 6.0)

proc curve*(steps: Array): Array {.raises: ArrayError.} =
  ## The decibels in each band, a third of an octave wide, the loudest being 0.
  let (f, c) = (hertz(steps), centres(steps))
  let wide = pow(2.0, 1.0 / 6.0)
  let within = logicalAnd(f[_, newaxis] >= c / wide, f[_, newaxis] < c * wide)
  let db = 10.0 * log10(mean(steps, axis = 0) ∙ astype(within, dtFloat64))
  db - max(db)

# ---- a step made of clicks

proc clicks*(n: int; perSecond: float; rng: RandomState): Array {.raises: ArrayError.} =
  ## Silence, with a click of random size here and there.
  where(rng.randomSample(n) < perSecond / float(rate), rng.randn(n), 0.0)

proc foot*(n: int): Array {.raises: ArrayError.} =
  ## How hard a foot presses during a step of n samples: the heel, then the toes.
  let t = arange(n) / float(n)
  exp(-(((t - 0.25) / 0.09) ^ 2)) + 0.7 * exp(-(((t - 0.62) / 0.13) ^ 2))

proc coloured*(x, db: Array): Array {.raises: ArrayError.} =
  ## The sound with the strengths of a `curve`: every pitch is multiplied by what the curve says there.
  let n = x.shape[0]
  let f = maximum(hertz(x, n), 1.0)
  let at = clip(6.0 * log2(f / 100.0), 0.0, float(bands) - 1.001)
  let i = astype(floor(at), dtInt64)
  # a band is wider the higher it is: divide its power by its width
  let level = db[i] + (db[i + 1] - db[i]) * (at - floor(at)) - 10.0 * log10(maximum(f, 100.0) / 100.0)
  irfft(rfft(x) * 10.0 ^ (level / 20.0) * astype(logicalAnd(f > 60.0, f < 6000.0), dtFloat64), n)

proc walk*(db: Array; perSecond: float; rng: RandomState; steps = 4): Array {.raises: ArrayError.} =
  ## Steps of 0.6 seconds made of clicks, as loud as each other.
  const n = 9600
  var all: seq[Array] = @[zeros(1600)]
  for s in 0 ..< steps:
    let one = coloured(clicks(n, perSecond, rng) * foot(n), db)
    all.add one * (0.12 / (sqrt(mean(one * one)) + 1e-9).toFloat)
  clip(concat(all), -1.0, 1.0)

# ---- a snowflake on water

type Ring* = object
  ## A bubble that rings: its radius in millionths of a metre, its pitch in hertz, and how many swings its ringing lasts (Q).
  radius*, pitch*, q*: Array

proc spring(w, r: Array): Array {.raises: ArrayError.} =
  ## How stiff the gas of a bubble of r metres is at w radians a second. The part that turns is what it loses by warming the water.
  let x = 2.08e-5 / (w * r * r)                      # how far heat goes in the gas during a swing, beside the bubble
  let s = sqrt(0.5 / x) * (1.0 + 1'j)
  let coth = (1.0 + exp(-2.0 * s)) / (1.0 - exp(-2.0 * s))
  3.0 * 1.4 / (1.0 - 3.0 * 0.4 * 1'j * x * (s * coth - 1.0))

proc ring*(radius: Array): Ring {.raises: ArrayError.} =
  ## The theory of Prosperetti and others: the gas in the bubble is a spring, the water around it a weight. The ringing dies because the gas
  ## warms the water, because sound leaves, and because water is sticky.
  const (press, water, sticky, skin, speed) = (101325.0, 998.0, 1.0e-3, 0.072, 1482.0)
  let r = radius * 1e-6
  let inside = press + 2.0 * skin / r
  var w = 20.0 / r                                   # the stiffness depends on the pitch: go round until it stays
  for _ in 0 ..< 60: w = sqrt(inside / (water * r * r) * (real(spring(w, r)) - 2.0 * skin / (r * inside)))
  let warmth = inside * imag(spring(w, r)) / (2.0 * water * w * r * r)
  let sound = w * w * r / (2.0 * speed)
  let dies = warmth + sound + 2.0 * sticky / (water * r * r)
  Ring(radius: radius, pitch: w / (2.0 * PI), q: w / (2.0 * dies))

proc envelope*(x: Array): Array {.raises: ArrayError.} =
  ## How loud a ringing is at each moment, without its swings: keep the turning numbers that turn one way, twice, and take their size.
  let n = x.shape[0]
  let k = arange(n)
  abs(ifft(fft(x) * where(k == 0, 1.0, where(k < n div 2, 2.0, 0.0))))

proc measured*(x: Array; perSecond: float): Ring {.raises: ArrayError.} =
  ## The pitch of a ringing, and its Q from the straight line that fits the logarithm of its envelope best, from its top to a fifth of it.
  const n = 4096
  let f = toFloat(argmax(abs(rfft(x, n)))) * perSecond / float(n)
  let e = envelope(x)
  let top = toInt(argmax(e))
  let after = toFloats(e[top .. _])
  var stop = 0
  while after[stop] > after[0] / 5.0: inc stop
  let y = log(e[top ..< top + stop])
  let t = arange(stop) / perSecond
  let (dt, dy) = (t - mean(t), y - mean(y))
  Ring(radius: asarray([310.0 / f * 1e4]), pitch: asarray([f]), q: PI * f * sum(dt * dt) / -sum(dt * dy))

proc snowfall*(seconds, perSecond, slower: float; rng: RandomState): Array {.raises: ArrayError.} =
  ## Flakes that fall on water, each with a bubble of a size of its own, heard `slower` times slower.
  let n = int(seconds * float(rate))
  let count = int(seconds * perSecond)
  let b = ring(rng.uniform(26.0, 60.0, [count]))
  let (pitch, starts, loud) = (b.pitch / slower, rng.uniform(0.05, seconds - 0.2, [count]), rng.uniform(0.2, 1.0, [count]))
  let t = arange(n) / float(rate) - starts[_, newaxis]
  let turning = 2.0 * PI * pitch[_, newaxis] * maximum(t, 0.0)
  let one = loud[_, newaxis] * sin(turning) * exp(-turning / (2.0 * b.q[_, newaxis])) * (1.0 - exp(-turning / 6.0))
  let all = sum(one, axis = 0)
  0.8 * all / max(abs(all))

proc slowed*(pascals: Array; seconds: float): Array {.raises: ArrayError.} =
  ## A trace of few numbers stretched over `seconds`, on a straight line from each to the next.
  let n = int(seconds * float(rate))
  let at = arange(n) * (float(pascals.shape[0] - 1) / float(n))
  let i = astype(floor(at), dtInt64)
  pascals[i] + (pascals[i + 1] - pascals[i]) * (at - floor(at))

# ---- the hush

const (air, soundSpeed) = (1.32, 328.0)      # at -5 degrees: kilograms in a cubic metre, metres a second

proc absorbed*(f: Array; resistance, metres: float): Array {.raises: ArrayError.} =
  ## How much of the sound a layer keeps, from 0 to 1, by Miki's formula. `resistance`: how hard air is to push through it, Pa s / m2.
  let x = f / resistance
  let push = 1.0 + 0.070 * x ^ -0.632 - 0.107'j * x ^ -0.632
  let wave = 2.0 * PI * f / soundSpeed * (1.0 + 0.109 * x ^ -0.618 - 0.160'j * x ^ -0.618)
  let there = exp(-2'j * wave * metres)
  let layer = push * (1.0 + there) / (1.0 - there)
  1.0 - abs((layer - 1.0) / (layer + 1.0)) ^ 2

proc fades*(f: Array): Array {.raises: ArrayError.} =
  ## Decibels lost in a centimetre of snow, on a line through what was measured over an owl's prey: 0.3 at 500 hertz, 0.6 at 3000.
  0.3 * (maximum(f, 60.0) / 500.0) ^ (ln(2.0) / ln(6.0))

proc buried*(sound: Array; centimetres: float): Array {.raises: ArrayError.} =
  ## The sound as it comes out from under the snow.
  let n = sound.shape[0]
  irfft(rfft(sound) * 10.0 ^ (-fades(hertz(sound, n)) * centimetres / 20.0), n)
