## The drawing of the post Which piece of SciPy: three bodies on an eight, with a dot at every step the solver
## chose. It names no colour of its own, only the tokens of the look.
import std/strutils
import nimarray

proc n(x: float): string = formatFloat(x, ffDecimal, 1)

proc theEight*(path, steps: Array): string =
  ## `path` and `steps` hold a column for each time; the first six rows are the places of the three bodies.
  const width = 360.0
  const height = 150.0
  proc across(x: float): string = n(width / 2 + x * 145)
  proc down(y: float): string = n(height / 2 - y * 145)
  let p = toRows(path)
  let s = toRows(steps)
  var body = ""
  var d = ""
  for k in 0 ..< p[0].len: d.add (if k == 0: "M" else: "L") & across(p[0][k]) & " " & down(p[1][k])
  body.add "<path d=\"" & d & "\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1\" opacity=\"0.5\"/>"
  for k in 0 ..< s[0].len:
    body.add "<circle cx=\"" & across(s[0][k]) & "\" cy=\"" & down(s[1][k]) & "\" r=\"3\" fill=\"var(--secondary)\"/>"
  for b in 0 .. 2:
    body.add "<circle cx=\"" & across(p[2 * b][0]) & "\" cy=\"" & down(p[2 * b + 1][0]) & "\" r=\"8\" fill=\"var(--primary)\"/>"
  result = "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 360 150\" role=\"img\" " &
    "aria-label=\"Three bodies on a path shaped like an eight\">" & body & "</svg>"
