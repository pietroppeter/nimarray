## A sound as a picture: the frames of a sound, a Fourier transform of all of them at once, the
## strengths, and the way back to a sound. It is nimarray used as any program would use it;
## `fourier` is a toy, for lengths that are powers of two (the library's own is a later step).
when defined(nimony): import std/syncio
import nimarray

include nimarray/compat/canfail

# ------------------------------------------------------------------ three Fourier transforms
# Each takes an array (signals, n) and transforms every signal, all in the same calls.

proc fourierByDefinition*(x: Array): Array {.canFail.} =
  ## n turning numbers against n samples: n * n products a signal.
  let n = x.shape[1]
  let k = arange(n)
  matmul(astype(x, dtComplex128), exp(-2'j * pi * (k[_, newaxis] * k % n) / n))

proc fourierInHalves*(x: Array): Array {.canFail.} =
  ## The same numbers from the samples at even places and the samples at odd places.
  let n = x.shape[1]
  if n == 1: return x
  let even = fourierInHalves(x[_, 0 .. _|2])
  let odd = fourierInHalves(x[_, 1 .. _|2]) * exp(-2'j * pi * arange(n div 2) / n)
  concat([even + odd, even - odd], axis = 1)

proc fourier*(x: Array): Array {.canFail.} =
  ## The same halves put together from the smallest up, without calling itself. `z` is
  ## (signals, speeds found so far, signals still to join): (s, 1, n), (s, 2, n/2) ... (s, n, 1).
  var z = x[_, newaxis, _]
  while z.shape[2] > 1:
    let (found, half) = (z.shape[1], z.shape[2] div 2)
    let even = z[_, _, 0 ..< half]
    let odd = z[_, _, half .. _] * exp(-1'j * pi * arange(found, backend = x.backend) / found)[_, newaxis]
    z = concat([even + odd, even - odd], axis = 1)
  z[_, _, 0]

proc fourierBack*(z: Array): Array {.canFail.} =
  ## From the turning numbers to the signals: the same transform, turning the other way.
  conj(fourier(conj(z))) / z.shape[1]

# ------------------------------------------------------------------------------ the picture
proc hann*(n: int): Array {.canFail.} =
  ## A hill of n numbers: 0 at the start, 1 in the middle.
  0.5 - 0.5 * cos(2.0 * pi * arange(n) / n)

proc framesOf*(sound: Array; n, hop: int): Array {.canFail.} =
  ## Pieces of n samples, one every `hop`: an array (pieces, n).
  let starts = arange(0, sound.shape[0] - n + 1, hop)
  sound[starts[_, newaxis] + arange(n)]

proc spectrogram*(sound: Array; n, hop: int): Array {.canFail.} =
  ## How strong each pitch is in each piece: an array (pieces, n div 2 + 1). A wave that goes
  ## from -1 to 1 has strength 1.
  let hill = hann(n)
  let z = fourier(framesOf(sound, n, hop) * hill)
  abs(z[_, 0 .. n div 2]) * 2 / sum(hill)

# ------------------------------------------------------------------------- and back to a sound
proc keepPitches*(sound: Array; lowest, highest: float; rate: int; n = 512): Array {.canFail.} =
  ## The sound with only the pitches from `lowest` up to `highest`, in hertz. The pieces overlap
  ## by half, where the falling side of one hill and the rising side of the next add up to 1.
  let half = n div 2
  let quiet = zeros(half)
  let z = fourier(framesOf(concat([quiet, sound, quiet]), n, half) * hann(n))
  let k = arange(n)
  let pitch = minimum(k, n - k) * rate / n
  let pieces = real(fourierBack(z * logicalAnd(pitch >= lowest, pitch < highest)))
  reshape(pieces[1 .. _, 0 ..< half] + pieces[0 .. ^2, half .. _], @[-1])

# ----------------------------------------------------------------------------- the two sounds
proc climb*(rate: int): Array {.canFail.} =
  ## Two seconds of one pure tone that climbs from 200 hertz to 6000, 2900 more each second.
  let t = arange(2 * rate) / rate
  0.4 * sin(2.0 * pi * (200.0 * t + 1450.0 * t * t))
