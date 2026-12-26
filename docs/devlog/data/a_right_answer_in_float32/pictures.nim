## Reads what on_a_machine.nim and in_a_browser.nim printed, and draws how far the functions of a GPU are from the right float32.
import std/[math, strformat, strutils, tables]

type
  Found* = object
    ## A line `far | function | whose | ...` of a run.
    worst*, everyday*, mean*: float
    at*: string                 ## where the worst one is
    oddWrong*, odd*: int
    firstOdd*: string           ## the first infinity or NaN that is wrong
    zerosWrong*: int
    tinyLost*, tiny*: int
  Run* = object
    machine*: string
    far*: Table[(string, string), Found]      ## by function and by whose: "its own" or "ours"
    time*: Table[string, (float, float)]      ## milliseconds for ten million items, the GPU's own and ours
    sums*: seq[(string, float, float)]        ## which way, how far, milliseconds
    names*: seq[string]                       ## the functions, in the order asked
    refused*: seq[string]                     ## what the driver did not compile

proc readRun*(text: string): Run =
  for line in text.splitLines:
    var p: seq[string]
    for part in line.split('|'): p.add part.strip
    case p[0]
    of "machine": result.machine = p[1]
    of "far":
      if p[1] notin result.names: result.names.add p[1]
      result.far[(p[1], p[2])] = Found(worst: parseFloat(p[3]), everyday: parseFloat(p[4]), mean: parseFloat(p[5]), at: p[6], oddWrong: parseInt(p[7]), odd: parseInt(p[8]),
        firstOdd: p[9], zerosWrong: parseInt(p[10]), tinyLost: parseInt(p[12]), tiny: parseInt(p[13]))
    of "time": result.time[p[1]] = (parseFloat(p[2]), parseFloat(p[3]))
    of "sum": result.sums.add (p[1], parseFloat(p[4]), parseFloat(p[5]))
    of "refused": result.refused.add p[1]
    else: discard

proc distances*(run: Run; names: openArray[string]; limit: float): string =
  ## A line per function: a circle for the GPU's own, a square for ours, among arguments between 1/1000 and 100.
  const (left, right, top, step) = (84.0, 338.0, 44.0, 21.0)
  let bottom = top + step * names.len.float
  let height = int(bottom) + 14
  proc text(x, y: float; anchor, s: string; class = "lab"): string =
    &"""<text class="{class}" x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}">{s}</text>"""
  proc x(units: float): float = left + (log10(max(units, 0.5)) + 0.31) / 8.6 * (right - left)
  result = """<circle class="theirs" cx="4" cy="7.5" r="3.5"/>""" & text(12, 11, "start", "the GPU's own") &
    """<rect class="ours" x="120" y="4" width="7" height="7"/>""" & text(132, 11, "start", "written by us") & text(348, 11, "end", "units in the last place")
  for (units, s) in [(limit, &"limit: {limit.int}"), (1000.0, "1,000"), (1e5, "100K"), (1e7, "10M")]:
    result.add &"""<line class="grid" x1="{x(units):.1f}" y1="{top - 10}" x2="{x(units):.1f}" y2="{bottom - 8}"/>""" & text(x(units), bottom + 8, "middle", s)
  for i, name in names:
    let y = top + step * i.float
    let (far, near) = (run.far[(name, "its own")].everyday, run.far[(name, "ours")].everyday)
    result.add text(left - 8, y + 3.5, "end", name)
    result.add &"""<path class="line theirs" d="M{x(near):.1f} {y:.1f}L{x(far):.1f} {y:.1f}"/>"""
    result.add &"""<circle class="theirs" cx="{x(far):.1f}" cy="{y:.1f}" r="3.5"><title>{name}, the GPU's own: {far}</title></circle>"""
    result.add &"""<rect class="ours" x="{x(near) - 3.5:.1f}" y="{y - 3.5:.1f}" width="7" height="7"><title>{name}, ours: {near}</title></rect>"""
  result = &"""<svg class="arr bench" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 350 {height}" width="350" height="{height}" role="img" aria-label="Worst distance of each function of a GPU from the right float32">{result}</svg>"""
