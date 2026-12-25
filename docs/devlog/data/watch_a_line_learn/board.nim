## Draws what the regression of learn.nim believes, as SVG text: a mosaic whose tiles are as
## strong as the weights are sure, the line where they cannot say, two dashed lines where they are sure
## at nine in ten, and the points. Any `Shape` is drawn the same way, from the numbers at the corners of the tiles.
import std/strutils
import nimarray
import learn

const
  size* = 340.0                ## the side of the board, in the units of its viewBox
  tiles = 20
  tile = size / float(tiles)
  nine = 2.1972245773362196    ## log(9): there the chance is 9 in 10

func n(x: float): string = formatFloat(x, ffDecimal, 1)

proc corners(shape: Shape): Array {.raises: ArrayError.} =
  ## The columns of the corners of all tiles, a row for each corner, line after line from the top.
  let at = linspace(-1.0, 1.0, tiles + 1)
  let across = broadcastTo(at, @[tiles + 1, tiles + 1])
  let up = broadcastTo(expandDims(-at, 1), @[tiles + 1, tiles + 1])
  result = columns(stack([reshape(across, @[-1]), reshape(up, @[-1])], axis = 1), shape)

proc mosaic(p: Array): string {.raises: ArrayError.} =
  ## A tile is the mean of its four corners.
  let v = toFloats((p[0 .. ^2, 0 .. ^2] + p[1 .. _, 0 .. ^2] + p[0 .. ^2, 1 .. _] + p[1 .. _, 1 .. _]) / 4)
  for i in 0 ..< v.len:
    let sure = abs(v[i] - 0.5) * 2.0
    if sure < 0.02: continue
    result.add "<rect x=\"" & n(float(i mod tiles) * tile) & "\" y=\"" & n(float(i div tiles) * tile) & "\" width=\"" &
      n(tile - 1.0) & "\" height=\"" & n(tile - 1.0) & "\" fill=\"var(" & (if v[i] > 0.5: "--secondary" else: "--primary") &
      ")\" fill-opacity=\"" & formatFloat(sure * 0.42, ffDecimal, 2) & "\"/>"

func level(z: seq[float]; at: float): string =
  ## The path where `z`, given at the corners, crosses `at`: in each tile, a piece between the
  ## places where its edges cross it.
  const side = tiles + 1
  for r in 0 ..< tiles:
    for c in 0 ..< tiles:
      let corner = [(c, r), (c + 1, r), (c + 1, r + 1), (c, r + 1)]
      var ends = 0
      for k in 0 ..< 4:
        let (a, b) = (corner[k], corner[(k + 1) mod 4])
        let (za, zb) = (z[a[1] * side + a[0]] - at, z[b[1] * side + b[0]] - at)
        if (za > 0.0) == (zb > 0.0): continue
        let part = za / (za - zb)
        result.add (if ends mod 2 == 0: "M" else: "L") & n((float(a[0]) + part * float(b[0] - a[0])) * tile) & " " &
          n((float(a[1]) + part * float(b[1] - a[1])) * tile)
        inc ends

proc belief*(w: Array; shape: Shape): string {.raises: ArrayError.} =
  ## The mosaic and the three lines.
  let z = corners(shape) ∙ w
  let v = toFloats(z)
  result = mosaic(reshape(1 / (1 + exp(-z)), @[tiles + 1, tiles + 1]))
  for side in [-nine, nine]:
    result.add "<path d=\"" & level(v, side) & "\" fill=\"none\" stroke=\"var(--ink)\" stroke-width=\"1.2\" stroke-dasharray=\"2 3\"/>"
  result.add "<path d=\"" & level(v, 0.0) & "\" fill=\"none\" stroke=\"var(--ink)\" stroke-width=\"3\" stroke-linecap=\"round\"/>"

proc line*(w: Array; shape: Shape; token = "--success"): string {.raises: ArrayError.} =
  ## Only the line where the weights cannot say, in the colour of a token of the page.
  "<path d=\"" & level(toFloats(corners(shape) ∙ w), 0.0) & "\" fill=\"none\" stroke=\"var(" & token & ")\" stroke-width=\"6\"/>"

func dots*(xy, kind: seq[float]): string =
  ## The points: a purple square is a 0, a blue disc a 1.
  for i in 0 ..< kind.len:
    let (x, y) = ((xy[2 * i] + 1.0) / 2.0 * size, (1.0 - xy[2 * i + 1]) / 2.0 * size)
    if kind[i] > 0.5:
      result.add "<circle cx=\"" & n(x) & "\" cy=\"" & n(y) & "\" r=\"6\" fill=\"var(--secondary)\" stroke=\"var(--paper)\" stroke-width=\"1.5\"/>"
    else:
      result.add "<rect x=\"" & n(x - 5.5) & "\" y=\"" & n(y - 5.5) & "\" width=\"11\" height=\"11\" fill=\"var(--primary)\" stroke=\"var(--paper)\" stroke-width=\"1.5\"/>"

const frame = "<rect x=\"0.5\" y=\"0.5\" width=\"339\" height=\"339\" fill=\"none\" stroke=\"var(--neutral-5)\"/>"

func svg(wide, high: float; label, inside: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(high) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & label & "\">" & inside & "</svg>"

func board*(inside, label: string): string =
  ## The sheet the parts lie on.
  svg(size, size, label, "<rect width=\"340\" height=\"340\" fill=\"var(--paper)\"/>" & inside & frame)

func boards*(list: openArray[(string, string)]; label: string): string =
  ## Several boards, two on a line, each under its words.
  const (each, gap) = (166.0, 8.0)
  var inside = ""
  for k, (words, parts) in list:
    let (x, y) = (float(k mod 2) * (each + gap), float(k div 2) * (each + 26.0))
    inside.add "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y + 12.0) & "\">" & words & "</text><g transform=\"translate(" &
      n(x) & " " & n(y + 18.0) & ") scale(" & formatFloat(each / size, ffDecimal, 4) & ")\"><rect width=\"340\" height=\"340\" fill=\"var(--paper)\"/>" &
      parts & frame & "</g>"
  svg(size, float((list.len + 1) div 2) * (each + 26.0) - 6.0, label, inside)
