## A grown crystal as a small text file, and back. A crystal of these models is the same after a sixth of a turn, so the
## file keeps one sixth: the tiles with row and column from 0 up, a letter each. In `ice`, '.' is no crystal and a
## digit says how much crystal mass the tile has. Some files keep the air too, further out: in `vapour` a digit says how
## much vapour is left of what there was at the start.
import std/[strutils, math]
import nimarray
import gravner_griffeath

type Stored* = object
  name*: string
  steps*, reach*, side*: int
  lopsided*: float           ## see `lopsided`
  mass*: float               ## all the mass at the end, which is all the mass at the start
  ice*: seq[string]          ## `side` rows of `side` letters
  vapour*: seq[string]       ## nothing, or more rows of more letters

proc sixth(x: Array; edge, side: int): seq[float] {.raises: ArrayError.} =
  toFloats(x[edge ..< edge + side, edge ..< edge + side].reshape([-1]))

proc store*(s: Snowfake; name: string; air = false): Stored {.raises: ArrayError.} =
  let side = 2 * s.edge div 3 + 6
  result = Stored(name: name, steps: s.steps, side: side, mass: s.mass, lopsided: s.lopsided,
                  reach: toInt(max(where(s.attached, s.far, 0))))
  let ice = sixth(where(s.attached, s.ice, 0.0), s.edge, side)
  for row in 0 ..< side:
    var line = ""
    for col in 0 ..< side:
      let i = ice[row * side + col]
      line.add(if i == 0: '.' else: char(ord('0') + clamp(int((i - 0.9) * 6), 0, 9)))
    result.ice.add line
  if air:
    let wide = s.edge * 7 div 8
    let vapour = sixth(s.vapour, s.edge, wide)
    for row in 0 ..< wide:
      var line = ""
      for col in 0 ..< wide: line.add char(ord('0') + clamp(int(vapour[row * wide + col] / s.n.rho * 9.99), 0, 9))
      result.vapour.add line

func text*(s: Stored): string =
  result = "# " & s.name & ": a sixth of a crystal, written by grow.nim\nsteps " & $s.steps & "\nreach " & $s.reach &
    "\nmass " & formatFloat(s.mass, ffDecimal, 6) & "\nlopsided " & $s.lopsided & "\nside " & $s.side & "\nice\n" & s.ice.join("\n") & "\nvapour\n" & s.vapour.join("\n")

func parse*(name, text: string): Stored =
  let lines = text.splitLines
  result = Stored(name: name, steps: parseInt(lines[1].split(' ')[1]), reach: parseInt(lines[2].split(' ')[1]),
                  mass: parseFloat(lines[3].split(' ')[1]), lopsided: parseFloat(lines[4].split(' ')[1]),
                  side: parseInt(lines[5].split(' ')[1]))
  result.ice = lines[7 ..< 7 + result.side]
  for line in lines[8 + result.side .. ^1]:
    if line.len > 0: result.vapour.add line
