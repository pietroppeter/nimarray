## Draws the two figures of the post How NumPy started as SVG text: the three libraries as
## three lines that part and join, one row per event, and the commits of NumPy's repository
## month by month. It names no colour of its own: the lines take the tokens of the look
## (`currentColor`, `var(--primary)`, `var(--muted)`).
import std/[strformat, strutils]

type
  Lane* = enum
    laNumeric = "numeric", laNumpy = "numpy", laNumarray = "numarray"
  Event* = object
    label*: string    ## the date as the drawing writes it: "Aug 1995"
    lane*: Lane
    short*: string    ## what happened, in a few words
  Month* = object
    month*: string    ## "2005-09"
    all*, oliphant*: int

const
  width = 360
  rowHeight = 38
  top = 62             ## room for the legend
  laneX: array[Lane, int] = [96, 118, 140]
  textX = 160
  ink = "currentColor"
  primary = "var(--primary)"
  muted = "var(--muted)"

func esc(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"))

func stroke(lane: Lane): string =
  ## How a library's line is drawn: Numeric plain, numarray dashed, NumPy thick and coloured.
  case lane
  of laNumeric: &"""stroke="{ink}" stroke-width="2" """
  of laNumarray: &"""stroke="{ink}" stroke-width="2" stroke-dasharray="5 4" """
  of laNumpy: &"""stroke="{primary}" stroke-width="4" """

func rowY(i: int): int = top + i * rowHeight + rowHeight div 2

proc splitDrawing*(events: openArray[Event]): string =
  ## One row per event, in order (the rows are not to scale: the years are written). A
  ## library's line runs from its first event to its last, and NumPy's line is joined to the
  ## two others at its first event, where it takes from both.
  var first, last: array[Lane, int]
  for lane in Lane: (first[lane], last[lane]) = (-1, -1)
  for i, e in events:
    if first[e.lane] < 0: first[e.lane] = i
    last[e.lane] = i
  let height = top + events.len * rowHeight + 26
  result = &"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" role="img" aria-label="Numeric, numarray and NumPy as three lines, one row for each event from 1994 to 2006" font-family="inherit" font-size="12">"""
  # the legend: each line with its name
  for i, (lane, name) in [(laNumeric, "Numeric"), (laNumarray, "numarray"), (laNumpy, "NumPy")]:
    let y = 14 + i * 15
    result.add &"""<line x1="8" y1="{y}" x2="44" y2="{y}" {stroke(lane)}/>"""
    result.add &"""<text x="52" y="{y + 4}" fill="{ink}">{name}</text>"""
  # the lines
  for lane in Lane:
    if first[lane] < 0: continue
    let tail = if lane == laNumpy: height - 6 else: rowY(last[lane])
    result.add &"""<line x1="{laneX[lane]}" y1="{rowY(first[lane])}" x2="{laneX[lane]}" y2="{tail}" {stroke(lane)}/>"""
  if first[laNumpy] >= 0:
    # where NumPy starts, it takes from both: two short joins into its first dot
    let y = rowY(first[laNumpy])
    for lane in [laNumeric, laNumarray]:
      result.add &"""<path d="M{laneX[lane]} {y - rowHeight div 2} Q{laneX[lane]} {y} {laneX[laNumpy]} {y}" fill="none" stroke="{primary}" stroke-width="2"/>"""
    result.add &"""<text x="{laneX[laNumpy]}" y="{height - 8}" text-anchor="middle" fill="{primary}" font-size="11" dx="34">goes on</text>"""
  # the events
  for i, e in events:
    let y = rowY(i)
    result.add &"""<line x1="4" y1="{y - rowHeight div 2}" x2="{width - 4}" y2="{y - rowHeight div 2}" stroke="{muted}" stroke-width="0.5" opacity="0.5"/>"""
    result.add &"""<text x="78" y="{y + 4}" text-anchor="end" fill="{muted}">{esc(e.label)}</text>"""
    let fill = if e.lane == laNumpy: primary else: ink
    result.add &"""<rect x="{laneX[e.lane] - 5}" y="{y - 5}" width="10" height="10" fill="{fill}"/>"""
    result.add &"""<text x="{textX}" y="{y + 4}" fill="{ink}">{esc(e.short)}</text>"""
  result.add "</svg>"

proc monthsDrawing*(months: openArray[Month]; mark = ""; markText = ""): string =
  ## A bar for each month: its whole height is every commit of the month, the coloured part
  ## the commits of one author. The year is written under its first month, and `markText`
  ## above the bar of the month `mark`.
  const
    left = 34
    bottom = 150
    chart = 120
    barPitch = 20
  var most = 1
  for m in months: most = max(most, m.all)
  let w = left + months.len * barPitch + 6
  result = &"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {bottom + 46}" width="{w}" role="img" aria-label="Commits in NumPy's repository for each month, and how many of them are Travis Oliphant's" font-family="inherit" font-size="11">"""
  result.add &"""<rect x="{left}" y="4" width="10" height="10" fill="{primary}"/><text x="{left + 15}" y="13" fill="{ink}">Travis Oliphant</text>"""
  result.add &"""<rect x="{left + 110}" y="4" width="10" height="10" fill="{muted}" opacity="0.55"/><text x="{left + 125}" y="13" fill="{ink}">everyone else</text>"""
  for tick in [0, 100, 200]:
    if tick > most: continue
    let y = bottom - tick * chart div most
    result.add &"""<line x1="{left - 3}" y1="{y}" x2="{w - 4}" y2="{y}" stroke="{muted}" stroke-width="0.5" opacity="0.6"/>"""
    result.add &"""<text x="{left - 6}" y="{y + 4}" text-anchor="end" fill="{muted}">{tick}</text>"""
  const names = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]
  for i, m in months:
    let x = left + i * barPitch + 3
    let hAll = m.all * chart div most
    let hOne = m.oliphant * chart div most
    result.add &"""<rect x="{x}" y="{bottom - hAll}" width="{barPitch - 6}" height="{hAll - hOne}" fill="{muted}" opacity="0.55"/>"""
    result.add &"""<rect x="{x}" y="{bottom - hOne}" width="{barPitch - 6}" height="{hOne}" fill="{primary}"/>"""
    let monthNo = parseInt(m.month[5 .. 6])
    result.add &"""<text x="{x + (barPitch - 6) div 2}" y="{bottom + 14}" text-anchor="middle" fill="{muted}">{names[monthNo - 1]}</text>"""
    if m.month == mark:
      result.add &"""<text x="{x + (barPitch - 6) div 2}" y="{bottom - hAll - 5}" text-anchor="middle" fill="{ink}" font-weight="700">{esc(markText)}</text>"""
    if i == 0 or monthNo == 1:
      result.add &"""<text x="{x}" y="{bottom + 30}" fill="{ink}">{m.month[0 .. 3]}</text>"""
  result.add "</svg>"
