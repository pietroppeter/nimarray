## Draws how far each function of a GPU is from the right float32, from what trial.nim printed.
import std/[math, strformat, strutils]

proc numbersOf*(text, kind, name: string): seq[float] =
  ## The numbers of the first line `kind | name | ...` of a file that trial.nim printed.
  for line in text.splitLines:
    let parts = line.split(" | ")
    if parts.len > 2 and parts[0] == kind and parts[1] == name:
      for p in parts[2 .. ^1]: result.add parseFloat(p)
      return
  doAssert false, "no line " & kind & " | " & name

proc distances*(printed: string; names: openArray[(string, string, string)]): string =
  ## A line per function: what is written beside it, the GPU's own (its name in the file), and ours, if there is one.
  const (left, right, top, step) = (92.0, 338.0, 44.0, 24.0)
  let bottom = top + step * names.len.float
  let height = int(bottom) + 14
  proc text(x, y: float; anchor, s: string; class = "lab"): string =
    &"""<text class="{class}" x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}">{s}</text>"""
  proc x(units: float): float = left + (log10(max(units, 0.5)) + 0.31) / 8.4 * (right - left)
  result = """<circle class="theirs" cx="4" cy="7.5" r="3.5"/>""" & text(12, 11, "start", "the GPU's own") &
    """<rect class="ours" x="120" y="4" width="7" height="7"/>""" & text(132, 11, "start", "written by us") & text(348, 11, "end", "units in the last place")
  for (units, s) in [(1.0, "1"), (100.0, "100"), (10_000.0, "10K"), (1e6, "1M"), (1e8, "100M")]:
    result.add &"""<line class="grid" x1="{x(units):.1f}" y1="{top - 10}" x2="{x(units):.1f}" y2="{bottom - 8}"/>""" & text(x(units), bottom + 8, "middle", s)
  for i, (label, theirs, ours) in names:
    let y = top + step * i.float
    let far = numbersOf(printed, "far", theirs)[2]
    result.add text(left - 8, y + 3.5, "end", label)
    if ours.len > 0:
      let near = numbersOf(printed, "far", ours)[2]
      result.add &"""<path class="line theirs" d="M{x(near):.1f} {y:.1f}L{x(far):.1f} {y:.1f}"/>"""
      result.add &"""<rect class="ours" x="{x(near) - 3.5:.1f}" y="{y - 3.5:.1f}" width="7" height="7"><title>{label}, ours: {near}</title></rect>"""
    result.add &"""<circle class="theirs" cx="{x(far):.1f}" cy="{y:.1f}" r="3.5"><title>{label}, the GPU's own: {far}</title></circle>"""
  result = &"""<svg class="arr bench" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 350 {height}" width="350" height="{height}" role="img" aria-label="Worst distance of each function of a GPU from the right float32">{result}</svg>"""
