## The other two pictures of the post *A matrix product that fits the cache*: how a copy puts numbers in the order in which
## they are read, and the times as bars. SVG text in the page's own colours (docs/theme.nim).
import std/strutils

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func text(class: string; x, y: float; anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"
func svg(height: float; label, inside: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 " & n(height) & "\" width=\"340\" role=\"img\" aria-label=\"" &
    label & "\">" & inside & "</svg>"

proc packing*(): string =
  ## A table of 8 by 8. The kernel reads its first four columns, a row of four at a time: the numbers say when.
  const (side, wide, cell) = (8, 4, 20.0)
  func tile(x, y: float; order: int): string =
    ## `order` is when the number is read; from 32 on it belongs to the next slice.
    let inside = order < side * wide
    "<g class=\"tile\"><rect class=\"" & (if inside: "m0" else: "paper") & "\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" width=\"" & n(cell) &
      "\" height=\"" & n(cell) & "\"/>" & (if inside: text("num", x + cell / 2, y + 13.5, "middle", $(order + 1)) else: "") & "</g>"
  func orderOf(r, c: int): int = (c div wide) * side * wide + r * wide + c mod wide
  var parts = text("lab", 90, 12, "start", "the table y, and when each number is read")
  for r in 0 ..< side:
    for c in 0 ..< side: parts.add tile(90 + float(c) * cell, 20 + float(r) * cell, orderOf(r, c))
  var top = 204.0
  parts.add text("lab", 10, top, "start", "in memory, row after row")
  for at in 0 ..< side * side:
    parts.add tile(10 + float(at mod 16) * cell, top + 8 + float(at div 16) * (cell + 3), orderOf(at div side, at mod side))
  top += 122
  parts.add text("lab", 10, top, "start", "in the copy, in the order of reading")
  for at in 0 ..< side * side:
    parts.add tile(10 + float(at mod 16) * cell, top + 8 + float(at div 16) * (cell + 3), at)
  svg(top + 104, "A table whose first four columns are numbered in the order in which they are read, its numbers in memory with gaps between them, and the copy without gaps", parts)

type Bar* = object
  name*: string
  ns*: float
  colour*: string         ## a token of the look

proc ladder*(bars: seq[Bar]; label: string): string =
  ## A bar for each way, as long as its time.
  var most = 0.0
  for b in bars: most = max(most, b.ns)
  var parts = ""
  var y = 12.0
  for b in bars:
    parts.add text("lab", 0, y, "start", b.name) & text("lab", 340, y, "end", formatFloat(b.ns, ffDecimal, 3))
    parts.add "<rect fill=\"var(" & b.colour & ")\" x=\"0\" y=\"" & n(y + 4) & "\" width=\"" & n(max(b.ns / most * 340, 1)) & "\" height=\"11\"/>"
    y += 32
  svg(y - 10, label, parts)
