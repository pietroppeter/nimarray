## Draws the crystals of the post as SVG. A floor of tiles is drawn row by row: a run of tiles that look the same is one
## thick stroke, so a big crystal stays a small drawing. A stored crystal is drawn as its sixth, used six times.
## No colours here: classes, and docs/theme.nim has their rules (`.snow`).
import std/[strutils, math]
import nimarray
import stored

export stored

const size* = 340.0                 ## the side of a drawing

func d1(x: float): string = formatFloat(x, ffDecimal, 1)
func d2(x: float): string = formatFloat(x, ffDecimal, 2)

func runs(rows: seq[string]; wanted: set[char]; pitch: float; firstRow, firstCol: int): string =
  ## The path of the runs of letters in `wanted`: row `i` of `rows` is the row `firstRow + i` of the floor.
  let up = pitch * sqrt(3.0) / 2.0
  for i, line in rows:
    let row = firstRow + i
    var start = -1
    for j in 0 .. line.len:
      let inside = j < line.len and line[j] in wanted
      if inside and start < 0: start = j
      elif not inside and start >= 0:
        let x = (float(firstCol + start) + float(row) / 2.0 - 0.5) * pitch
        result.add "M" & d2(x) & " " & d2(float(row) * up) & "h" & d2(float(j - start) * pitch)
        start = -1

var windows = 0    ## round windows drawn so far in this page: each needs a name of its own

proc window(inside: string; x, y, scale: float): string =
  ## A round window on the night sky, `scale` times 340 wide, with its top left corner at (x, y). The floor inside is a
  ## group of its own (`snow-floor`), which the page's script can lean back into the array it is kept in.
  inc windows
  let id = "snow-window-" & $windows
  "<g transform=\"translate(" & d1(x) & " " & d1(y) & ") scale(" & d2(scale) & ")\"><clipPath id=\"" & id &
    "\"><circle cx=\"170\" cy=\"170\" r=\"168\"/></clipPath><circle class=\"snow-sky\" cx=\"170\" cy=\"170\" r=\"168\"/>" &
    "<g clip-path=\"url(#" & id & ")\"><g transform=\"translate(170 170)\"><g class=\"snow-floor\">" & inside & "</g></g></g></g>"

proc frame*(inside, label: string): string =
  ## One drawing: a round window on the night sky with something in its middle.
  "<svg class=\"snow\" viewBox=\"0 0 340 340\" role=\"img\" aria-label=\"" & label & "\">" & window(inside, 0, 0, 1) & "</svg>"

proc sheet*(windows: openArray[(string, string)]; columns: int; label: string; rowNames: openArray[string] = []): string =
  ## Several drawings in rows, each with a line of words under it. With `rowNames`, a name stands at the left of each row.
  let left = if rowNames.len > 0: 22.0 else: 0.0
  let cell = (size - left) / float(columns)
  let (scale, tall) = ((cell - 6) / size, cell + 22)
  let rows = (windows.len + columns - 1) div columns
  result = "<svg class=\"snow\" viewBox=\"0 0 340 " & d1(float(rows) * tall) & "\" role=\"img\" aria-label=\"" & label & "\">"
  for i, (inside, words) in windows:
    let (x, y) = (left + float(i mod columns) * cell + 3, float(i div columns) * tall)
    result.add window(inside, x, y, scale)
    result.add "<text x=\"" & d1(x + cell / 2 - 3) & "\" y=\"" & d1(y + cell + 8) & "\" text-anchor=\"middle\">" & words & "</text>"
  for i, name in rowNames:
    let y = float(i) * tall + cell / 2
    result.add "<text transform=\"translate(12 " & d1(y) & ") rotate(-90)\" text-anchor=\"middle\">" & name & "</text>"
  result.add "</svg>"

func stroke(path, class: string; pitch: float): string =
  if path.len == 0: "" else:
    "<path class=\"" & class & "\" fill=\"none\" stroke-width=\"" & d2(pitch * sqrt(3.0) / 2.0 + 0.35) & "\" d=\"" & path & "\"/>"

proc letters(x: Array): seq[string] {.raises: ArrayError.} =
  ## An array of small whole numbers with two axes as rows of digits.
  let (rows, cols) = (shape(x)[0], shape(x)[1])
  let flat = toInts(astype(x, dtInt64).reshape([-1]))
  for r in 0 ..< rows:
    var line = newString(cols)
    for c in 0 ..< cols: line[c] = char(ord('0') + flat[r * cols + c])
    result.add line

proc iceDrawing*(ice: Array; shown = 0): string {.raises: ArrayError.} =
  ## What goes in a `frame` for a floor of bools: the tiles that are true. `shown` is how many tiles from the middle
  ## fill the drawing (the whole floor when 0).
  let edge = shape(ice)[0] div 2
  let pitch = size / (2.0 * float(if shown > 0: shown else: edge) + 3.0)
  result = stroke(runs(letters(ice), {'1'}, pitch, -edge, -edge), "snow-ice", pitch)

proc waterDrawing*(water: Array; most: float; shown = 0): string {.raises: ArrayError.} =
  ## The same for a floor of amounts of water: ice (1 or more) is pale, and the air is darker where it holds less water.
  let edge = shape(water)[0] div 2
  let pitch = size / (2.0 * float(if shown > 0: shown else: edge) + 3.0)
  let shade = where(water >= 1.0, 9, astype(clip(water / most * 5.0, 0.0, 4.0), dtInt64))
  let rows = letters(shade)
  result = stroke(runs(rows, {'9'}, pitch, -edge, -edge), "snow-ice", pitch)
  for level in 1 .. 4:
    result.add stroke(runs(rows, {char(ord('0') + level)}, pitch, -edge, -edge), "snow-air" & $level, pitch)

var drawn = 0      ## stored crystals drawn so far in this page: each needs a name of its own

proc storedDrawing*(s: Stored; air = false): string =
  ## What goes in a `frame` for a stored crystal: thicker ice is paler; with `air`, the vapour around it too, as far
  ## as the six sixths cover a whole circle.
  inc drawn
  let id = "snow-sixth-" & $drawn
  let showAir = air and s.vapour.len > 0
  let pitch = if showAir: size / (float(s.vapour.len) * sqrt(3.0)) else: size / (2.0 * float(s.reach) + 14.0)
  var sixth = ""
  if showAir:
    var rows = s.vapour                  # the vapour where there is no crystal: darker where less is left
    for i in 0 ..< s.side:
      for j in 0 ..< s.side:
        if s.ice[i][j] != '.': rows[i][j] = 'x'
    for (level, letters) in [(1, {'2', '3'}), (2, {'4', '5'}), (3, {'6', '7'}), (4, {'8', '9'})]:
      sixth.add stroke(runs(rows, letters, pitch, 0, 0), "snow-air" & $level, pitch)
  for (class, letters) in [("snow-ice1", {'0'}), ("snow-ice2", {'1'}), ("snow-ice3", {'2', '3'}), ("snow-ice", {'4', '5', '6', '7', '8', '9'})]:
    sixth.add stroke(runs(s.ice, letters, pitch, 0, 0), class, pitch)
  result = "<g id=\"" & id & "\">" & sixth & "</g>"
  for turn in 1 .. 5: result.add "<use href=\"#" & id & "\" transform=\"rotate(" & $(60 * turn) & ")\"/>"
