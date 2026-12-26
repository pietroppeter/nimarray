## Draws an array of numbers from -1 to 1 as SVG, for the pictures that the page has before any script runs: blue below 0, white
## at 0, purple above, in 13 shades. Neighbours of one shade in a row become one piece of a path.
import std/[strformat, strutils]
import narry

const half = 6      ## shades on each side of 0

func ink(shade: int): string =
  let share = abs(shade) * 100 div half
  &"color-mix(in srgb, var(--{(if shade < 0: \"secondary\" else: \"primary\")}) {share}%, var(--photo-light))"

proc window(values: Array; rows, columns: int): string =
  let v = toFloats(broadcastTo(values, [rows, columns]))
  var paths: array[-half .. half, string]
  proc shade(i: int): int = int(min(max(v[i], -1.0), 1.0) * float(half) + float(half) + 0.5) - half
  for r in 0 ..< rows:
    var c = 0
    while c < columns:
      let start = c
      let s = shade(r * columns + c)
      while c < columns and shade(r * columns + c) == s: inc c
      paths[s].add &"M{start} {r}h{c - start}v1H{start}z"
  for s, d in paths:
    if d.len > 0: result.add &"<path style=\"fill: {ink(s)}\" d=\"{d}\"/>"

proc sheet*(pictures: openArray[(string, Array)]; rows, columns, beside: int; label: string): string =
  ## Pictures of one size, `beside` in a line, each with its name under it.
  const wide = 344.0
  let each = (wide - 8.0 * float(beside - 1)) / float(beside)
  let scale = each / float(columns)
  let tall = scale * float(rows) + 24.0
  let lines = (pictures.len + beside - 1) div beside
  result = &"<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 {wide:.1f} {tall * float(lines):.1f}\" width=\"{wide:.1f}\" role=\"img\" aria-label=\"{label}\" shape-rendering=\"crispEdges\">"
  for i, (name, values) in pictures:
    let (left, top) = (float(i mod beside) * (each + 8.0), float(i div beside) * tall)
    result.add &"<g transform=\"translate({left:.2f} {top:.2f}) scale({scale:.4f})\">{window(values, rows, columns)}</g>"
    result.add &"<text class=\"lab\" x=\"{left:.1f}\" y=\"{top + tall - 9.0:.1f}\">{name}</text>"
  result.add "</svg>"
