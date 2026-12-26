## The keys of a telephone as sound, and back: each key plays the pitch of its row and the pitch of its column at once. Part of the
## post *Name that tune*, where it is the simple case: seven pitches to look for, and nothing to look up.
when defined(nimony): import std/syncio
import nimarray

const
  rate = 8000
  pressed* = 800                 ## samples that a key sounds: a tenth of a second
  silent* = 400                  ## and the silence after it
  rows* = [697, 770, 852, 941]   ## hertz
  columns* = [1209, 1336, 1477]
  keys* = "123456789*0#"         ## row after row

proc dial*(number: string; held = pressed; rest = silent): Array {.raises: ArrayError.} =
  ## The sound of the keys pressed one after the other: each is `held` samples long, with `rest` samples of silence after it.
  let t = arange(held) / rate
  var parts: seq[Array] = @[]
  for key in number:
    var at = 0
    while keys[at] != key: inc at
    parts.add 0.4 * sin(2.0 * pi * t * rows[at div 3]) + 0.4 * sin(2.0 * pi * t * columns[at mod 3])
    parts.add zeros(rest)
  concat(parts)

proc sevenPitches*(sound: Array): Array {.raises: ArrayError.} =
  ## How strong each of the seven pitches is in each key pressed: an array (keys pressed, 7).
  let pieces = reshape(sound, [-1, pressed + silent])[_, 0 ..< pressed]
  let pitch = concat([asarray(rows), asarray(columns)])
  let turns = arange(pressed)[_, newaxis] * pitch / rate
  abs(astype(pieces, dtComplex128) ∙ exp(-2'j * pi * turns)) * 2 / pressed

proc keysIn*(strength: Array): Array {.raises: ArrayError.} =
  ## The strongest row and the strongest column of each piece, as places in `keys`.
  argmax(strength[_, 0 ..< 4], axis = 1) * 3 + argmax(strength[_, 4 .. _], axis = 1)

proc numberIn*(sound: Array): string {.raises: ArrayError.} =
  result = ""
  for at in toInts(keysIn(sevenPitches(sound))): result.add keys[at]
