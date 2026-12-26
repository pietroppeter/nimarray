## Draws the time of an operation on the processor and on the GPU, at every size, from what first.nim printed.
import std/[json, math, strformat, strutils]

proc curves*(run: JsonNode; names: openArray[string]): string =
  ## One panel per operation: milliseconds against items, both axes logarithmic, every panel on the same scale.
  const (left, right, top, bottom, low, high) = (40.0, 160.0, 44.0, 190.0, -4.0, 2.2)
  proc text(x, y: float; anchor, s: string; class = "lab"): string =
    &"""<text class="{class}" x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}">{s}</text>"""
  proc x(n: float): float = left + (log10(n) - 1) / 6 * (right - left)
  proc y(ms: float): float = bottom - (log10(ms) - low) / (high - low) * (bottom - top)
  var panels = ""
  for i, name in names:
    var one = text(left, 36, "start", name, "name")
    for (ms, s) in [(0.0001, "0.0001"), (0.001, "0.001"), (0.01, "0.01"), (0.1, "0.1"), (1.0, "1"), (10.0, "10"), (100.0, "100")]:
      one.add &"""<line class="grid" x1="{left}" y1="{y(ms):.1f}" x2="{right}" y2="{y(ms):.1f}"/>"""
      one.add text(left - 4, y(ms) + 3.5, "end", s)
    for (n, s) in [(10.0, "10"), (1000.0, "1K"), (100_000.0, "100K"), (10_000_000.0, "10M")]:
      one.add text(x(n), bottom + 15, "middle", s)
    for (key, class, who) in [("gpu", "theirs", "GPU"), ("nimarray", "ours", "processor")]:
      var path, dots = ""
      for r in run["rows"]:
        if r["name"].getStr != name: continue
        let (px, py) = (x(r["items"].getFloat), y(r[key].getFloat))
        path.add (if path.len == 0: "M" else: "L") & &"{px:.1f} {py:.1f}"
        dots.add &"""<circle class="{class}" cx="{px:.1f}" cy="{py:.1f}" r="3.5"><title>{who}, {r["items"].getInt} items: {r[key].getFloat} ms</title></circle>"""
      one.add &"""<path class="line {class}" d="{path}"/>{dots}"""
    panels.add &"""<g transform="translate({i * 180} 0)">{one}</g>"""
  let legend = """<rect class="ours" x="0" y="4" width="7" height="7"/>""" & text(12, 11, "start", "nimarray, processor") &
    """<circle class="theirs" cx="138" cy="7.5" r="3.5"/>""" & text(146, 11, "start", "the GPU") & text(348, 11, "end", "milliseconds")
  &"""<svg class="arr bench" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 350 212" width="350" height="212" role="img" aria-label="Time of two operations against the number of items, on a processor and on a GPU">{legend}{panels}</svg>"""
