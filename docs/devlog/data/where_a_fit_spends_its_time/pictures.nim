## The picture of the post *Where a fit spends its time*: a bar for each fit, all of one length, cut by what the time went into.
## SVG text in the page's own colours (docs/theme.nim).
import std/strutils

type Fit* = object
  name*, time*: string
  shares*: array[4, float]      ## of the whole, from 0 to 1: products, exp and logarithms, the other loops of the loss, the rest

const
  names = ["matrix product", "exp and logarithms", "the rest of the loss", "outside the loss"]
  colours = ["--primary", "--secondary", "--neutral-5", "--neutral-3"]
  wide = 340.0

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func text(x, y: float; anchor, s: string): string =
  "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"
func box(x, y, w, h: float; colour: string): string =
  "<rect fill=\"var(" & colour & ")\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" width=\"" & n(w) & "\" height=\"" & n(h) & "\"/>"

proc sharesPicture*(groups: seq[(string, seq[Fit])]): string =
  var parts = ""
  for i, name in names:
    let (x, y) = (float(i mod 2) * 165.0, 6.0 + float(i div 2) * 17.0)
    parts.add box(x, y, 10, 10, colours[i]) & text(x + 15.0, y + 9.0, "start", name)
  var y = 58.0
  for (title, fits) in groups:
    parts.add "<text x=\"0\" y=\"" & n(y) & "\">" & title & "</text>"
    y += 18.0
    for fit in fits:
      parts.add text(0, y, "start", fit.name) & text(wide, y, "end", fit.time)
      var x = 0.0
      for i, share in fit.shares:
        parts.add box(x, y + 4.0, max(share * wide - 1.0, 0.5), 12.0, colours[i])
        x += share * wide
      y += 32.0
    y += 12.0
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(y - 14.0) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"For each fit, how much of its time went into the matrix product, into exp and logarithms, into the rest of the loss and outside it\">" &
    parts & "</svg>"
