## The picture of the post, as SVG text: a circle, and what a symmetric table makes of it. No colour is
## named: it uses the classes of the drawings of an array (docs/theme.nim).
import std/strutils

proc at(x: float): string = formatFloat(x, ffDecimal, 1)

proc stretchPicture*(circle, ellipse, axes: seq[(float, float)]; values: seq[float]): string =
  ## The circle as a thin line, the ellipse as a thick one, and an arrow for each of the two directions
  ## that are only stretched, from the middle to the ellipse, with how much under its name.
  const width = 340.0
  const height = 250.0
  const unit = 72.0
  proc place(p: (float, float)): (float, float) = (width / 2 + p[0] * unit, height / 2 - p[1] * unit)
  proc path(points: seq[(float, float)]): string =
    for i, p in points:
      let (x, y) = place(p)
      result.add (if i == 0: "M" else: "L") & at(x) & " " & at(y)
    result.add "Z"
  var parts = "<path d=\"" & path(circle) & "\" fill=\"none\" stroke=\"currentColor\" opacity=\"0.5\" stroke-dasharray=\"4 3\"/>"
  parts.add "<path d=\"" & path(ellipse) & "\" fill=\"none\" stroke=\"var(--secondary)\" stroke-width=\"2\"/>"
  for k, a in axes:
    let (x0, y0) = place((0.0, 0.0))
    let (x1, y1) = place((a[0] * values[k], a[1] * values[k]))
    let (x2, y2) = place(a)
    parts.add "<line x1=\"" & at(x0) & "\" y1=\"" & at(y0) & "\" x2=\"" & at(x1) & "\" y2=\"" & at(y1) & "\" stroke=\"var(--primary)\" stroke-width=\"2\"/>"
    parts.add "<rect x=\"" & at(x1 - 4) & "\" y=\"" & at(y1 - 4) & "\" width=\"8\" height=\"8\" fill=\"var(--primary)\"/>"
    parts.add "<rect x=\"" & at(x2 - 3) & "\" y=\"" & at(y2 - 3) & "\" width=\"6\" height=\"6\" fill=\"none\" stroke=\"currentColor\"/>"
    let (tx, ty) = place((a[0] * max(values[k], 1.0) * 1.18, a[1] * max(values[k], 1.0) * 1.18))
    parts.add "<text class=\"lab\" x=\"" & at(tx) & "\" y=\"" & at(ty + 4) & "\" text-anchor=\"middle\">× " & formatFloat(values[k], ffDecimal, 2) & "</text>"
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 250\" width=\"340\" height=\"250\" role=\"img\" aria-label=\"" &
    "A circle turned into an ellipse by a symmetric table, with the two directions that are only stretched\">" & parts & "</svg>"
