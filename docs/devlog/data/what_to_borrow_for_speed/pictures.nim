## The bars of the post *What to borrow for speed*: a line of words, a bar, a number. SVG text in the page's own colours (docs/theme.nim).
import std/strutils

type Bar* = object
  label*, number*: string
  long*: float           ## of the longest bar, from 0 to 1
  ours*: bool            ## ours are blue, the others purple

const wide = 340.0

func n(x: float): string = formatFloat(x, ffDecimal, 1)

proc barsPicture*(bars: seq[Bar]; about: string): string =
  var parts = ""
  var y = 12.0
  for bar in bars:
    parts.add "<text class=\"lab\" x=\"0\" y=\"" & n(y) & "\">" & bar.label & "</text>"
    parts.add "<text class=\"lab\" x=\"" & n(wide) & "\" y=\"" & n(y) & "\" text-anchor=\"end\">" & bar.number & "</text>"
    parts.add "<rect x=\"0\" y=\"" & n(y + 5.0) & "\" height=\"11\" width=\"" & n(max(bar.long * wide, 1.0)) & "\" fill=\"var(" &
      (if bar.ours: "--secondary" else: "--primary") & ")\"/>"
    y += 34.0
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(y - 14.0) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"" & about & "\">" & parts & "</svg>"
