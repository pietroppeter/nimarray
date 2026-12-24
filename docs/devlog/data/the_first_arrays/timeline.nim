## Draws the events of timeline.json as SVG text: one line of time going down, a mark for each
## document, its year on the left, what it is and what it brought on the right. A square mark
## is the Fortran family, a diamond the APL family, a small ring anything else; the legend
## under the line says so. It names no colour of its own: it takes the tokens of the look.
import std/[json, strutils]

type Event* = object
  year*: int
  family*, who*, what*, detail*, source*: string

proc loadEvents*(path: string): seq[Event] =
  ## The events of the file, in the order they are written.
  for e in parseFile(path)["events"]:
    result.add Event(year: e["year"].getInt, family: e["family"].getStr, who: e["who"].getStr,
                     what: e["what"].getStr, detail: e["detail"].getStr, source: e["source"].getStr)

proc esc(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"))

proc mark(family: string; x, y: int): string =
  ## The mark of a family, centred on (x, y).
  case family
  of "fortran":
    "<rect x=\"" & $(x - 6) & "\" y=\"" & $(y - 6) & "\" width=\"12\" height=\"12\" fill=\"var(--primary)\"/>"
  of "apl":
    "<path d=\"M" & $x & " " & $(y - 8) & " L" & $(x + 8) & " " & $y & " L" & $x & " " & $(y + 8) & " L" & $(x - 8) & " " & $y &
      " Z\" fill=\"var(--secondary)\"/>"
  else:
    "<rect x=\"" & $(x - 5) & "\" y=\"" & $(y - 5) & "\" width=\"10\" height=\"10\" fill=\"var(--paper)\" stroke=\"currentColor\" stroke-width=\"2\"/>"

proc timeline*(events: seq[Event]): string =
  ## The drawing, 340 wide: it fits a phone without scrolling.
  const
    width = 340
    lineX = 62
    textX = 80
    pitch = 50
    top = 18
  let legendY = top + events.len * pitch + 6
  let height = legendY + 22
  var parts = @["<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $height &
    "\" role=\"img\" aria-label=\"A timeline of the documents that gave arrays their words, from 1954 to 2026\" " &
    "font-family=\"inherit\" fill=\"currentColor\">"]
  parts.add "<line x1=\"" & $lineX & "\" y1=\"" & $(top - 8) & "\" x2=\"" & $lineX & "\" y2=\"" &
    $(top + (events.len - 1) * pitch + 8) & "\" stroke=\"currentColor\" stroke-width=\"2\" opacity=\"0.45\"/>"
  for i, e in events:
    let y = top + i * pitch
    parts.add "<text x=\"" & $(lineX - 14) & "\" y=\"" & $(y + 5) & "\" text-anchor=\"end\" font-size=\"14\" font-weight=\"700\">" & $e.year & "</text>"
    parts.add mark(e.family, lineX, y)
    parts.add "<text x=\"" & $textX & "\" y=\"" & $(y + 1) & "\" font-size=\"14\" font-weight=\"700\">" & esc(e.what) & "</text>"
    parts.add "<text x=\"" & $textX & "\" y=\"" & $(y + 18) & "\" font-size=\"12\" opacity=\"0.85\">" & esc(e.detail) & "</text>"
  var x = 8
  for (family, name) in [("fortran", "Fortran's family"), ("apl", "APL's family"), ("other", "others")]:
    parts.add mark(family, x + 8, legendY + 8)
    parts.add "<text x=\"" & $(x + 22) & "\" y=\"" & $(legendY + 13) & "\" font-size=\"12\">" & name & "</text>"
    x += 36 + name.len * 7
  parts.add "</svg>"
  parts.join("\n")
