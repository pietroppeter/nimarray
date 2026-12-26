## The sound of a drum that is hit at one point, and how its skin moves. The same two lines of arrays for every drum:
## the waves belong to the tones, and only the strengths belong to the place that was hit.
import nimarray

const
  rate* = 16000             ## samples in a second
  seconds* = 1.5
  lowest* = 196.0           ## hertz: the lowest tone of every drum is tuned to the G string of a violin
  heardTones* = 40          ## the tones that are played, from the lowest

proc pitches*(eigenvalues: Array): Array {.raises: ArrayError.} =
  ## The pitch of each tone in hertz: the square root of its eigenvalue, tuned so that the lowest is `lowest`.
  lowest * sqrt(eigenvalues[0 ..< heardTones] / eigenvalues[0])

proc fading(pitch: Array): Array {.raises: ArrayError.} =
  ## How fast a tone dies away: the higher, the faster. Our choice: the theory's drum would sound for ever.
  1.5 + pitch / 110.0

proc waves*(pitch: Array): Array {.raises: ArrayError.} =
  ## A column of samples for each tone.
  let t = (arange(int(float(rate) * seconds)) / float(rate))[_, newaxis]
  sin(2.0 * 3.141592653589793 * pitch * t) * exp(-fading(pitch) * t)

proc strengths*(shapes, pitch: Array; point: int): Array {.raises: ArrayError.} =
  ## How loud each tone is when the drum is hit, and heard, at a point. A tone that is still there is not heard.
  shapes[point, 0 ..< heardTones] ^ 2.0 / pitch

proc hit*(waves, strength: Array): Array {.raises: ArrayError.} =
  ## The sound: every tone as loud as the hit made it.
  let sound = matmul(waves, strength)
  sound / max(abs(sound)) * 0.8

proc shapeAt*(shapes, pitch: Array; point: int; t: float): Array {.raises: ArrayError.} =
  ## Where every point of the skin is, `t` seconds after the hit.
  let swing = sin(2.0 * 3.141592653589793 * pitch * t) * exp(-fading(pitch) * t) / pitch
  matmul(shapes[_, 0 ..< heardTones], shapes[point, 0 ..< heardTones] * swing)
