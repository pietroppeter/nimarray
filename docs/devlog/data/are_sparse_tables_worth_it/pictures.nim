## The two pictures of the post: pieces of three empty tables, and the time of a product as a table fills up.
import std/[json, math, strformat, strutils]

func label(x, y: float; anchor, text: string; class = "lab"): string =
  &"""<text class="{class}" x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}">{text}</text>"""

proc cornersPicture*(corners: JsonNode; names: openArray[(string, string)]): string =
  ## A panel for each table: 60 rows by 60 columns, a tile where a number is not zero.
  const side = 104.0
  let step = side / 60
  var panels = ""
  for i, (key, title) in names:
    let left = float(i) * (side + 19)
    panels.add label(left, 11, "start", title, "name")
    panels.add &"""<rect class="grid" fill="none" stroke="currentColor" stroke-opacity="0.4" x="{left:.1f}" y="18" width="{side}" height="{side}"/>"""
    for spot in corners[key]:
      panels.add &"""<rect fill="var(--secondary)" x="{left + float(spot[1].getInt) * step:.2f}" y="{18 + float(spot[0].getInt) * step:.2f}" width="{step:.2f}" height="{step:.2f}"/>"""
    panels.add label(left, 137, "start", $corners[key].len & " of 3,600")
  &"""<svg class="arr bench" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 350 142" width="350" height="142" role="img" aria-label="Pieces of three tables that are nearly all zeros">{panels}</svg>"""

type Times* = seq[tuple[columns: int, filled, full, sparse, fullLeft, sparseLeft: float]]

proc readTimes*(text: string): Times =
  for line in text.splitLines:
    let p = line.splitWhitespace
    if p.len >= 6: result.add (parseInt(p[0]), parseFloat(p[1]), parseFloat(p[2]), parseFloat(p[3]), parseFloat(p[4]), parseFloat(p[5]))

proc crossing*(t: Times; columns: int; left = false): float =
  ## How full the table is where the two take the same time, between the two nearest measurements (on a logarithmic scale).
  var before = (0.0, 0.0)
  for r in t:
    if r.columns != columns: continue
    let gap = (if left: ln(r.sparseLeft / r.fullLeft) else: ln(r.sparse / r.full))
    if gap <= 0:
      if before[0] == 0: return r.filled
      return exp(ln(r.filled) + (ln(before[0]) - ln(r.filled)) * (-gap) / (before[1] - gap))
    before = (r.filled, gap)

proc crossingPicture*(t: Times): string =
  ## Two panels, the product by one column and by twenty: milliseconds against how full the table is, both logarithmic.
  const (width, top, bottom, plotLeft, plotRight) = (168.0, 46.0, 176.0, 30.0, 160.0)
  var panels = ""
  for i, columns in [1, 20]:
    let floor0 = (if columns == 1: -2.3 else: -1.3)
    func x(filled: float): float = plotRight + log10(filled) / 3 * (plotRight - plotLeft)
    proc y(ms: float): float = bottom - (log10(ms) - floor0) / 3 * (bottom - top)
    var one = label(0, 38, "start", (if columns == 1: "by one column" else: "by twenty columns"), "name")
    for d in int(ceil(floor0)) .. int(floor(floor0 + 3)):
      let at = y(pow(10.0, float(d)))
      one.add &"""<line class="grid" x1="{plotLeft}" y1="{at:.1f}" x2="{plotRight}" y2="{at:.1f}"/>"""
      one.add label(plotLeft - 4, at + 3.5, "end", (if d >= 0: $int(pow(10.0, float(d))) else: formatFloat(pow(10.0, float(d)), ffDecimal, -d)))
    for (f, s) in [(0.001, "0.1%"), (0.01, "1%"), (0.1, "10%"), (1.0, "100%")]: one.add label(x(f), bottom + 14, (if f == 1.0: "end" else: "middle"), s)
    for class in ["theirs", "ours"]:
      var path, dots = ""
      for r in t:
        if r.columns != columns: continue
        let ms = (if class == "ours": r.sparse else: r.full)
        path.add (if path.len == 0: "M" else: "L") & &"{x(r.filled):.1f} {y(ms):.1f}"
        dots.add (if class == "ours": &"""<rect class="ours" x="{x(r.filled) - 3:.1f}" y="{y(ms) - 3:.1f}" width="6" height="6"/>"""
                  else: &"""<circle class="theirs" cx="{x(r.filled):.1f}" cy="{y(ms):.1f}" r="3"/>""")
      one.add &"""<path class="line {class}" d="{path}"/>{dots}"""
    panels.add &"""<g transform="translate({float(i) * (width + 14)} 0)">{one}</g>"""
  let legend = """<rect class="ours" x="0" y="4" width="7" height="7"/>""" & label(12, 11, "start", "sparse table") &
    """<circle class="theirs" cx="118" cy="7.5" r="3.5"/>""" & label(126, 11, "start", "full table") & label(350, 11, "end", "milliseconds")
  &"""<svg class="arr bench" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 350 212" width="350" height="212" role="img" aria-label="The time of a product as the table fills up, full and sparse">{legend}{panels}{label(350, 208, "end", "part of the table that is not zero")}</svg>"""
