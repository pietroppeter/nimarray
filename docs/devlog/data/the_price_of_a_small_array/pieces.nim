## Draws the pieces of memory that `a + b` asks for in nimarray, as SVG text, for the post *The
## price of a small array*: a tree of boxes, then the three copies that are thrown away. It names
## no colour: it uses the classes of the drawings of an array (docs/theme.nim).

type Piece = tuple[number, indent: int; name, what: string; group: string]

const
  width = 340
  rowHeight = 46
  boxHeight = 38
  step = 22
  kept: seq[Piece] = @[
    (1, 0, "Array", "which backend it lives on", "hdr"),
    (2, 1, "CpuArray", "where the first item is, may it be written", "hdr"),
    (3, 2, "shape", "[10]", "hdr"),
    (4, 2, "strides", "[1]", "hdr"),
    (5, 2, "Buffer", "the dtype: float64", "hdr"),
    (6, 3, "the numbers", "ten float64, 80 bytes", "ptr")]
  dropped: seq[Piece] = @[
    (7, 0, "shape, again", "a copy of [10], for the walk", "hdr"),
    (8, 0, "strides of a, again", "a copy of [1], for the walk", "hdr"),
    (9, 0, "strides of b, again", "a copy of [1], for the walk", "hdr")]

proc text(x, y: int; class, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $x & "\" y=\"" & $y & "\" text-anchor=\"start\">" & s & "</text>"

proc row(p: Piece; y: int): string =
  let x = 4 + p.indent * step
  result = "<g class=\"" & p.group & "\"><rect x=\"" & $x & "\" y=\"" & $y & "\" width=\"" & $(width - 4 - x) &
    "\" height=\"" & $boxHeight & "\"/></g>"
  result.add "<g class=\"" & (if p.group == "ptr": "ax0" else: "ax1") & "\">" &
    text(x + 8, y + 16, "axlab", $p.number & " · " & p.name) & "</g>"
  result.add text(x + 8, y + 31, "lab", p.what)

proc piecesOfASum*(label: string): string =
  ## The nine pieces: six are the answer, three are copies made on the way.
  var y = 18
  var parts = text(4, 10, "lab", "the answer: six pieces, each points at the next inside")
  for p in kept:
    parts.add row(p, y)
    y += rowHeight
  y += 16
  parts.add text(4, y - 6, "lab", "made on the way, and thrown away: three pieces")
  for p in dropped:
    parts.add "<g class=\"dim\">" & row(p, y) & "</g>"
    y += rowHeight
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $y &
    "\" width=\"" & $width & "\" height=\"" & $y & "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"
