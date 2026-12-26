## The second figure of the post: 40 small pixels, five waves each, 200 waves to add. Both sides have added the same number of
## waves; one goes wave by wave over all the pixels, as an array does, the other pixel by pixel, as a shader does.
import std/[math, strformat]

const
  rows = 5
  columns = 8
  many = 5
  work* = rows * columns * many

func part(pixel, waves: int): float =
  ## The mean of the first `waves` waves at a pixel.
  let x = (2.0 * float(pixel mod columns) + 1.0 - float(columns)) / float(rows) * 5.0
  let y = (float(rows) - 2.0 * float(pixel div columns) - 1.0) / float(rows) * 5.0
  for k in 0 ..< waves:
    let angle = PI * float(k) / float(many)
    result += cos(x * cos(angle) + y * sin(angle))
  result / float(max(waves, 1))

func tile(pixel, waves: int; top: float; now: bool): string =
  let v = part(pixel, waves)
  let colour = if waves == 0: "var(--surface)"
               else: &"color-mix(in srgb, var(--{(if v < 0: \"secondary\" else: \"primary\")}) {min(int(abs(v) * 130.0), 100)}%, var(--photo-light))"
  let (x, y) = (float(pixel mod columns) * 42.0 + 4.0, top + float(pixel div columns) * 30.0)
  result = &"<rect style=\"fill: {colour}; stroke: var(--{(if now: \"ink\" else: \"line\")}); stroke-width: {(if now: 3 else: 1)}\" x=\"{x:.1f}\" y=\"{y:.1f}\" width=\"39\" height=\"27\"/>"
  # a dot for each wave that is in, dark on every shade of the tile
  for k in 0 ..< waves:
    result.add &"<rect style=\"fill: var(--photo-dark)\" x=\"{x + 5.0 + 6.0 * float(k):.1f}\" y=\"{y + 18.0:.1f}\" width=\"4\" height=\"4\"/>"

func bothOrders*(done: int): string =
  ## The two pictures when `done` waves have been added on each side.
  const pixels = rows * columns
  let height = 2 * (rows * 30 + 34)
  result = &"<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 342 {height}\" width=\"342\" role=\"img\" aria-label=\"The same work in two orders\">"
  for side in 0 .. 1:
    let top = float(side * (rows * 30 + 34))
    let name = (if side == 0: "An array: a wave at a time" else: "A shader: a pixel at a time")
    result.add &"<text class=\"mark\" x=\"4\" y=\"{top + 17.0:.1f}\">{name}</text>"
    for p in 0 ..< pixels:
      let waves = if side == 0: done div pixels + (if p < done mod pixels: 1 else: 0)
                  else: min(max(done - p * many, 0), many)
      let last = if side == 0: (done - 1) mod pixels else: (done - 1) div many
      result.add tile(p, waves, top + 26.0, done > 0 and p == last)
  result.add "</svg>"

func finished*(done: int): tuple[array, shader, kept: int] =
  ## Pixels that have their last number on each side, and unfinished numbers that the array keeps meanwhile.
  const pixels = rows * columns
  result.array = max(done - pixels * (many - 1), 0)
  result.shader = done div many
  result.kept = if done == 0: 0 else: min(done, pixels) - result.array
