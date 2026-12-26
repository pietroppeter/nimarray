## The picture of the four steps, as SVG text. No colour is named but the tokens.
import std/strutils

proc at(x: float): string = formatFloat(x, ffDecimal, 1)

proc word(x, y: float; text: string; anchor = "middle"; size = 11): string =
  "<text class=\"lab\" x=\"" & at(x) & "\" y=\"" & at(y) & "\" text-anchor=\"" & anchor & "\" font-size=\"" & $size & "\">" & text & "</text>"

proc box(x, y, w, h: float; fill: string; strong = false): string =
  "<rect x=\"" & at(x) & "\" y=\"" & at(y) & "\" width=\"" & at(w) & "\" height=\"" & at(h) & "\" fill=\"" & fill & "\"" &
    (if strong: "" else: " fill-opacity=\"0.28\"") & " stroke=\"currentColor\" stroke-width=\"0.7\"/>"

proc corner(x, y, s: float; upper: bool; fill: string): string =
  ## A square whose half above, or below, its diagonal is filled.
  let third = if upper: at(x + s) & "," & at(y) else: at(x) & "," & at(y + s)
  "<polygon points=\"" & at(x) & "," & at(y) & " " & third & " " & at(x + s) & "," & at(y + s) & "\" fill=\"" & fill & "\" fill-opacity=\"0.28\" stroke=\"currentColor\" stroke-width=\"0.7\"/>"

proc halvesPicture*(): string =
  ## Four squares: the left half made a triangle, the block to its right solved, the product, and the same again on what is left.
  const (side, half) = (120.0, 60.0)
  const primary = "var(--primary)"
  const secondary = "var(--secondary)"
  var parts = ""
  for k in 0 .. 3:
    let x = 20.0 + float(k mod 2) * 165.0
    let y = 28.0 + float(k div 2) * 188.0
    parts.add word(x, y - 9, ["1. the left half", "2. the block beside it", "3. one product", "4. again, on the rest"][k], "start", 12)
    parts.add "<rect x=\"" & at(x) & "\" y=\"" & at(y) & "\" width=\"120\" height=\"120\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"0.7\"/>"
    let done = if k == 0: primary else: "currentColor"
    parts.add corner(x, y, half, true, done) & corner(x, y, half, false, done) & box(x, y + half, half, half, done)
    parts.add word(x + 42, y + 24, "U") & word(x + 18, y + 48, "L") & word(x + 30, y + 95, "L")
    if k >= 1:
      parts.add box(x + half, y, half, half, (if k == 1: primary else: "currentColor")) & word(x + 90, y + 34, "U")
    if k == 2:
      parts.add box(x + half, y + half, half, half, secondary) & word(x + 90, y + 95, "− L ∙ U")
    if k == 3:
      parts.add corner(x + half, y + half, half, true, primary) & corner(x + half, y + half, half, false, primary)
      parts.add word(x + 102, y + 84, "U") & word(x + 78, y + 108, "L")
    let says = [["the same four steps,", "on half the columns"], ["a triangle is solved,", "also by halves"], ["the library's own", "matrix product"], ["until 16 columns", "are left"]][k]
    parts.add word(x, y + side + 15, says[0], "start") & word(x, y + side + 29, says[1], "start")
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 330 378\" width=\"330\" height=\"378\" role=\"img\" aria-label=\"" &
    "Four squares. In the first the left half becomes a triangle U over a block L; in the second the block at the top right becomes more of U; in the third the product of L and U is taken from " &
    "the block at the bottom right; in the fourth that block goes through the same steps\">" & parts & "</svg>"
