## The two pictures of the post *Arrays on small devices*, as SVG text in the page's own colours.
import std/[math, strformat, strutils]
import planner

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func text(x, y: float; s: string; anchor = "start"; tone = "ink"; weight = 500; size = 12.0; halo = 0.0): string =
  &"<text x=\"{n(x)}\" y=\"{n(y)}\" text-anchor=\"{anchor}\" font-size=\"{n(size)}\" font-weight=\"{weight}\" fill=\"var(--{tone})\" font-family=\"var(--display)\" stroke=\"var(--surface)\" stroke-width=\"{n(halo)}\" paint-order=\"stroke\">{s}</text>"

func kb*(bytes: int): string =
  let k = bytes / 1024
  formatFloat(k, ffDecimal, if k < 10: 1 else: 0).strip(leading = false, chars = {'.'})

proc sizesPicture*(rows: openArray[(string, (int, bool))]; boards: openArray[(string, int)]): string =
  ## A row per program: its name, its size, a square on a scale where each step is a doubling, and the
  ## code of the boards as upright lines. A row that is `true` is an array library that decides when it runs.
  const (left, right, top, step) = (8.0, 332.0, 48.0, 36.0)
  let (low, high) = (log2(512.0), log2(700.0 * 1024))
  func x(bytes: int): float = left + (log2(float(bytes)) - low) / (high - low) * (right - left)
  let bottom = top + step * float(rows.len)
  for i, (name, bytes) in boards:
    let lift = if i mod 2 == 1: 14.0 else: 0.0  # one name higher than the next, so that neighbours do not touch
    result.add &"<line x1=\"{n(x(bytes))}\" x2=\"{n(x(bytes))}\" y1=\"{n(top - 8 - lift)}\" y2=\"{n(bottom)}\" stroke=\"var(--neutral-5)\" stroke-dasharray=\"3 3\"/>"
    result.add text(x(bytes), top - 12 - lift, name, if bytes > 300_000: "end" else: "middle", "muted", size = 10.5, halo = 5)
  for i, (name, measured) in rows:
    let (bytes, late) = measured
    let y = top + step * float(i)
    result.add text(left, y + 11, name)
    result.add &"<line x1=\"{n(left)}\" x2=\"{n(x(bytes))}\" y1=\"{n(y + 23)}\" y2=\"{n(y + 23)}\" stroke=\"var(--line)\"/>"
    let tone = if late: "primary" else: "secondary"
    result.add &"<rect x=\"{n(x(bytes) - 5)}\" y=\"{n(y + 18)}\" width=\"10\" height=\"10\" fill=\"var(--{tone})\"/>"
    let near = x(bytes) > 285
    result.add text(x(bytes) + (if near: -9.0 else: 9.0), y + 18.5 + 8.5, kb(bytes) & " KB", if near: "end" else: "start", weight = 650, halo = 5)
  &"<svg viewBox=\"0 0 340 {n(bottom + 6)}\" width=\"340\" role=\"img\" aria-label=\"The size of each program\">{result}</svg>"

proc planPicture*(apart, shared: seq[Piece]; steps, itemBytes, boardBytes: int): string =
  ## The two plans, one under the other on the same scale: time goes right, memory goes up, and a
  ## piece is a rectangle as wide as its life and as tall as its size. The line is the board's memory.
  const (left, right) = (30.0, 332.0)
  let tall = 250.0 / float(height(apart))
  let wide = (right - left) / float(steps)
  var y0 = 0.0
  var drawn = ""
  proc one(pieces: seq[Piece]; title: string) =
    let board = float(boardBytes div itemBytes) * tall
    let size = max(float(height(pieces)) * tall, board)
    let base = y0 + 44 + size
    drawn.add text(0, y0 + 14, title, weight = 650, size = 13)
    drawn.add &"<line x1=\"{n(left)}\" x2=\"{n(right)}\" y1=\"{n(base)}\" y2=\"{n(base)}\" stroke=\"var(--ink)\"/>"
    for i, p in pieces:
      let (x, w) = (left + float(p.first - 1) * wide, float(p.last - p.first + 1) * wide)
      let h = float(p.items) * tall
      let y = base - float(p.start) * tall - h
      drawn.add &"<rect x=\"{n(x)}\" y=\"{n(y)}\" width=\"{n(w)}\" height=\"{n(max(h, 1))}\" fill=\"var(--secondary)\" fill-opacity=\"0.22\" stroke=\"var(--secondary)\"/>"
      if h > 12: drawn.add text(x + w / 2, y + h / 2 + 4, p.name, "middle", size = 11)
    drawn.add &"<line x1=\"{n(left)}\" x2=\"{n(right)}\" y1=\"{n(base - board)}\" y2=\"{n(base - board)}\" stroke=\"var(--primary)\" stroke-width=\"1.5\" stroke-dasharray=\"5 3\"/>"
    drawn.add text(left, base - board - 5, &"the board's memory, {boardBytes div 1024} KB", tone = "ink", size = 10.5)
    for s in 1 .. steps:
      drawn.add text(left + (float(s) - 0.5) * wide, base + 14, $s, "middle", "muted", size = 10.5)
    drawn.add text(0, base + 14, "step", "start", "muted", size = 10.5)
    y0 = base + 34
  one(apart, "Each in its own place: " & kb(height(apart) * itemBytes) & " KB")
  one(shared, "Planned: " & kb(height(shared) * itemBytes) & " KB")
  &"<svg viewBox=\"0 0 340 {n(y0 - 12)}\" width=\"340\" role=\"img\" aria-label=\"Two plans for the memory of nine arrays\">{drawn}</svg>"
