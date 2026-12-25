## A run of the benchmark (`tools/bench/run.py`), read for the page *Benchmark* and for the posts about it: the
## times, how nimarray's compare with NumPy's, and the two drawings. The page reads the last run
## (`docs/data/bench/`, a file for each machine); a post reads the copy of the run it tells, in its own data folder, so its numbers stay.
import std/[json, math, strformat, strutils, algorithm]

type
  Bench* = object
    data*: JsonNode
  Verdict* = enum vFaster, vEven, vSlower

const
  inGroups* = ["elementwise", "comparisons", "reductions", "picking", "sorting", "making", "dtypes", "views", "formulas"]
    ## The groups whose sizes count items; `product`, `calls` and `curves` are apart.
  threeSizes* = [10, 1000, 1_000_000]
  curveSizes* = [10, 1000, 10_000, 1_000_000, 10_000_000]
  even* = 1.25   ## within this factor, in either direction, two times count as the same

proc readBench*(path: string): Bench = Bench(data: parseFile(path))

proc label*(b: Bench): string = b.data["label"].getStr   ## the name of its machine

proc ran*(b: Bench; program: string): bool = b.data["times"].hasKey(program)   ## whether the run has this program

proc has*(b: Bench; program, group, name: string; size: int): bool =
  b.data["times"]{program, group, name, $size} != nil

proc ns*(b: Bench; program, group, name: string; size: int): float =
  ## Nanoseconds an item, in the fastest round.
  doAssert b.has(program, group, name, size), &"the run has no {program}, {group}, {name} at {size}"
  b.data["times"][program][group][name][$size].getFloat

iterator cases*(b: Bench; group: string): string =
  for name, _ in b.data["times"]["numpy"][group]: yield name

proc ratio*(b: Bench; group, name: string; size: int; program = "nim"; beside = "numpy"): float =
  ## The time of `program` over the time of NumPy: 2 takes twice as long, 0.5 half.
  b.ns(program, group, name, size) / b.ns(beside, group, name, size)

func verdict*(ratio: float): Verdict =
  if ratio < 1 / even: vFaster elif ratio > even: vSlower else: vEven

proc ratios*(b: Bench; size: int; program = "nim"; beside = "numpy"): seq[tuple[group, name: string, ratio: float]] =
  ## Every operation of the nine groups at one size, the one that compares best first.
  for g in inGroups:
    for name in b.cases(g): result.add (g, name, b.ratio(g, name, size, program, beside))
  result.sort(proc (x, y: auto): int = cmp(x.ratio, y.ratio))

proc count*(b: Bench; size: int; v: Verdict; program = "nim"; beside = "numpy"): int =
  for r in b.ratios(size, program, beside):
    if verdict(r.ratio) == v: inc result

proc typical*(b: Bench; size: int; program = "nim"; beside = "numpy"): float =
  ## The geometric mean of the ratios: twice as fast here and half as fast there make 1.
  var logs = 0.0
  let all = b.ratios(size, program, beside)
  for r in all: logs += ln(r.ratio)
  exp(logs / float(all.len))

func short*(x: float): string =
  ## Two digits, for a reader: 0.28, 3.7, 42.
  if x >= 9.95: insertSep($int(round(x)), ',')
  elif x >= 0.995: formatFloat(x, ffDecimal, 1)
  elif x >= 0.0995: formatFloat(x, ffDecimal, 2)
  else: formatFloat(x, ffDecimal, 3)

func words*(ratio: float): string =
  ## `2.3 faster`, `1.4 slower`, or `even`.
  case verdict(ratio)
  of vEven: "even"
  of vFaster: short(1 / ratio) & " faster"
  of vSlower: short(ratio) & " slower"

func items*(n: int): string =
  case n
  of 1_000_000: "a million"
  of 10_000_000: "10 million"
  else: insertSep($n, ',')

# --------------------------------------------------------------------------------- the drawings
# They name no colour: the classes `.bench` of docs/theme.nim have them, the sea of nimarray and the purple of
# the reference. Every mark has a `<title>`, which a browser shows when the pointer rests on it.

func esc(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"))

func label(x, y: float; anchor, s: string; class = "lab"): string =
  &"""<text class="{class}" x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}">{esc(s)}</text>"""

proc tiles*(b: Bench; size: int; program = "nim"): string =
  ## Every operation at one size as a tile, in the column of its ratio with NumPy: on the left nimarray is faster.
  const
    width = 350.0
    tile = 6.0
    gap = 1.5
    firstBin = -7      # a column is a factor of the square root of two
    lastBin = 8
    across = 3         # tiles beside each other in a column
  let columnWidth = (width - 2) / float(lastBin - firstBin + 1)
  var columns: array[firstBin .. lastBin, seq[string]]
  for r in b.ratios(size, program):
    let bin = clamp(int(round(2 * log2(r.ratio))), firstBin, lastBin)
    let class = case verdict(r.ratio)
      of vFaster: "ours"
      of vEven: "same"
      of vSlower: "theirs"
    columns[bin].add &"""<rect class="{class}" WHERE width="{tile}" height="{tile}"><title>{esc(r.name)}: {words(r.ratio)}</title></rect>"""
  var tallest = 0
  for c in columns: tallest = max(tallest, (c.len + across - 1) div across)
  let base = float(tallest) * (tile + gap) + 6
  var marks = ""
  for bin, column in columns:
    let left = 1 + float(bin - firstBin) * columnWidth + (columnWidth - float(across) * (tile + gap) + gap) / 2
    for i, one in column:
      let (x, y) = (left + float(i mod across) * (tile + gap), base - float(i div across + 1) * (tile + gap))
      marks.add one.replace("WHERE", &"""x="{x:.1f}" y="{y:.1f}"""")
  func at(bin: int): float = 1 + (float(bin - firstBin) + 0.5) * columnWidth
  var axis = &"""<line class="axis" x1="0" y1="{base:.1f}" x2="{width}" y2="{base:.1f}"/>"""
  for (bin, s) in [(-6, "8× faster"), (-3, "3×"), (0, "even"), (3, "3×"), (6, "8× slower")]:
    axis.add &"""<line class="axis" x1="{at(bin):.1f}" y1="{base:.1f}" x2="{at(bin):.1f}" y2="{base + 4:.1f}"/>"""
    axis.add label(at(bin), base + 17, "middle", s)
  let height = int(base + 22)   # `{x:.0f}` would write a point after the number, which SVG refuses
  &"""<svg class="arr bench" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}" role="img" aria-label="{b.ratios(size, program).len} operations at {items(size)} items: {b.count(size, vFaster, program)} faster than NumPy, {b.count(size, vEven, program)} even, {b.count(size, vSlower, program)} slower">{axis}{marks}</svg>"""

proc curves*(b: Bench): string =
  ## The ten typical operations at five sizes: a small panel each, two lines, nanoseconds an item. Both axes are
  ## logarithmic, and every panel covers the same three and a half decades, so that slopes and distances compare.
  const
    panelWidth = 168.0
    panelHeight = 128.0
    (plotLeft, plotRight, plotTop, plotBottom) = (28.0, 155.0, 24.0, 104.0)
    decades = 3.5
    ticks = [(10, "10"), (1000, "1K"), (10_000, "10K"), (1_000_000, "1M"), (10_000_000, "10M")]
  var panels = ""
  var i = 0
  func x(n: int): float = plotLeft + (log10(float(n)) - 1) / 6 * (plotRight - plotLeft)
  for name in b.cases("curves"):
    var low = 1e30
    for n in curveSizes:
      for program in ["nim", "numpy"]: low = min(low, b.ns(program, "curves", name, n))
    let bottom = log10(low) - 0.15
    proc y(ns: float): float = plotBottom - (log10(ns) - bottom) / decades * (plotBottom - plotTop)
    var one = label(0, 11, "start", name, "name")
    for d in int(ceil(bottom)) .. int(floor(bottom + decades)):
      let at = y(pow(10.0, float(d)))
      one.add &"""<line class="grid" x1="{plotLeft}" y1="{at:.1f}" x2="{plotRight}" y2="{at:.1f}"/>"""
      one.add label(plotLeft - 4, at + 3.5, "end", (if d >= 3: $int(pow(10.0, float(d - 3))) & "K" elif d >= 0: $int(pow(10.0, float(d))) else: formatFloat(pow(10.0, float(d)), ffDecimal, -d)))
    for (n, s) in ticks: one.add label(x(n), plotBottom + 14, "middle", s)
    for (program, class) in [("numpy", "theirs"), ("nim", "ours")]:
      var path, dots = ""
      for n in curveSizes:
        let t = b.ns(program, "curves", name, n)
        path.add &"""{(if path.len == 0: "M" else: "L")}{x(n):.1f} {y(t):.1f}"""
        let mark = if program == "nim": &"""<rect class="{class}" x="{x(n) - 3.5:.1f}" y="{y(t) - 3.5:.1f}" width="7" height="7">"""
                   else: &"""<circle class="{class}" cx="{x(n):.1f}" cy="{y(t):.1f}" r="3.5">"""
        dots.add mark & &"""<title>{(if program == "nim": "nimarray" else: "NumPy")}, {items(n)} items: {short(t)} ns an item</title>""" &
          (if program == "nim": "</rect>" else: "</circle>")
      one.add &"""<path class="line {class}" d="{path}"/>{dots}"""
    panels.add &"""<g transform="translate({i mod 2 * int(panelWidth + 14)} {24 + i div 2 * int(panelHeight + 8)})">{one}</g>"""
    inc i
  let legend = """<rect class="ours" x="0" y="4" width="7" height="7"/>""" & label(12, 11, "start", "nimarray, Nim 2") &
    """<circle class="theirs" cx="128" cy="7.5" r="3.5"/>""" & label(136, 11, "start", "NumPy, one thread") & label(350, 11, "end", "ns an item")
  let height = 24 + (i + 1) div 2 * int(panelHeight + 8)
  &"""<svg class="arr bench" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 350 {height}" width="350" height="{height}" role="img" aria-label="Ten operations at five sizes, nimarray beside NumPy">{legend}{panels}</svg>"""
