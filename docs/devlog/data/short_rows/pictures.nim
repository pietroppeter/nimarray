## The picture of the post *Short rows*: the order in which the numbers of a table are met, one row after the other and many
## rows at once. SVG text in the page's own colours (docs/theme.nim).
import std/strutils

const
  rows = 4
  columns = 5
  cell = 30.0
  left = 4.0

func n(x: float): string = formatFloat(x, ffDecimal, 1)

func grid(top: float; title: string; when0: proc(r, c: int): int {.noSideEffect.}): string =
  ## A table whose items say when they are met. The first four are filled.
  result = "<text x=\"" & n(left) & "\" y=\"" & n(top) & "\">" & title & "</text>"
  for r in 0 ..< rows:
    for c in 0 ..< columns:
      let (x, y) = (left + float(c) * cell, top + 10.0 + float(r) * cell)
      let at = when0(r, c)
      let first = at <= rows
      result.add "<rect fill=\"var(" & (if first: "--secondary" else: "--surface") & ")\" stroke=\"var(--line)\" x=\"" & n(x) & "\" y=\"" & n(y) &
        "\" width=\"" & n(cell - 3.0) & "\" height=\"" & n(cell - 3.0) & "\"/>"
      result.add "<text class=\"lab\" text-anchor=\"middle\"" & (if first: " style=\"fill: var(--paper)\"" else: "") & " x=\"" & n(x + 13.5) & "\" y=\"" & n(y + 18.0) & "\">" & $at & "</text>"
    result.add "<text class=\"lab\" x=\"" & n(left + float(columns) * cell + 12.0) & "\" y=\"" & n(top + 28.0 + float(r) * cell) & "\">largest of row " & $(r + 1) & "</text>"

proc ordersPicture*(): string =
  let second = 24.0 + float(rows) * cell + 40.0
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 300 " & n(second + 14.0 + float(rows) * cell) &
    "\" width=\"300\" role=\"img\" aria-label=\"A table of four rows and five columns, twice, each item numbered by when it is met: row by row, and column by column\">" &
    grid(18.0, "Before: one row after the other", proc(r, c: int): int = r * columns + c + 1) &
    grid(second, "Now: a number of each row in turn", proc(r, c: int): int = c * rows + r + 1) & "</svg>"
