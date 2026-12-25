## The picture of the post, as SVG text: eigenvalues as points of the plane of complex numbers. No colour is named but the tokens.
import std/[strutils, math]

proc at(x: float): string = formatFloat(x, ffDecimal, 1)

proc word(x, y: float; text: string; anchor = "middle"; size = 11): string =
  "<text class=\"lab\" x=\"" & at(x) & "\" y=\"" & at(y) & "\" text-anchor=\"" & anchor & "\" font-size=\"" & $size & "\">" & text & "</text>"

proc planePicture*(ring, symmetric: seq[tuple[re, im: float]]): string =
  ## Two sets of eigenvalues on the plane: the real part goes right, the imaginary part up, and the circle has radius one.
  const (cx, cy, unit) = (170.0, 150.0, 100.0)
  var parts = "<line x1=\"20\" y1=\"" & at(cy) & "\" x2=\"320\" y2=\"" & at(cy) & "\" stroke=\"currentColor\" opacity=\"0.5\"/>"
  parts.add "<line x1=\"" & at(cx) & "\" y1=\"22\" x2=\"" & at(cx) & "\" y2=\"278\" stroke=\"currentColor\" opacity=\"0.5\"/>"
  parts.add "<circle cx=\"" & at(cx) & "\" cy=\"" & at(cy) & "\" r=\"" & at(unit) & "\" fill=\"none\" stroke=\"currentColor\" opacity=\"0.35\" stroke-dasharray=\"4 4\"/>"
  for p in ring:
    parts.add "<circle cx=\"" & at(cx + unit * p.re) & "\" cy=\"" & at(cy - unit * p.im) & "\" r=\"6\" fill=\"var(--primary)\"/>"
  for p in symmetric:
    let (x, y) = (cx + unit * p.re, cy - unit * p.im)
    parts.add "<rect x=\"" & at(x - 5) & "\" y=\"" & at(y - 5) & "\" width=\"10\" height=\"10\" fill=\"var(--secondary)\"/>"
  parts.add word(322, cy - 6, "real", "end") & word(cx + 6, 18, "imaginary", "start")
  parts.add word(cx + unit + 8, cy + 16, "1", "start") & word(cx + 6, cy - unit - 6, "i", "start")
  parts.add "<circle cx=\"30\" cy=\"296\" r=\"6\" fill=\"var(--primary)\"/>" & word(42, 300, "a ring of seven moves: a turn", "start")
  parts.add "<rect x=\"25\" y=\"309\" width=\"10\" height=\"10\" fill=\"var(--secondary)\"/>" & word(42, 318, "a symmetric table: stretches only", "start")
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 328\" width=\"340\" height=\"328\" role=\"img\" aria-label=\"" &
    "The eigenvalues of a ring of seven moves lie on a circle of radius one, evenly spaced; those of a symmetric table lie on the real line\">" & parts & "</svg>"
