## The figure of the post *A plugin that knows arrays*: in which order the numbers of `a + b * c` are
## computed, an operation at a time and in one loop. Each square is one result, and the number in it
## says when it is computed. SVG text, with the classes of the drawings of an array.
import std/strformat

const
  items = 6
  side = 38
  gap = 5
  left = 62

proc grid(top: int; title: string; first, last: string; whenDone: proc (row, item: int): int): string =
  ## Two rows of squares, one per operation, under a title.
  result = &"""<text class="lab" x="4" y="{top + 12}" text-anchor="start">{title}</text>"""
  for row in 0 .. 1:
    let y = top + 22 + row * (side + gap)
    let name = if row == 0: first else: last
    result.add &"""<g class="ax{row} shape"><text class="axlab" x="4" y="{y + 24}" text-anchor="start">{name}</text>"""
    for item in 0 ..< items:
      let x = left + item * (side + gap)
      result.add &"""<rect x="{x}" y="{y}" width="{side}" height="{side}"/>""" &
        &"""<text class="count" x="{x + side div 2}" y="{y + 24}" text-anchor="middle">{whenDone(row, item)}</text>"""
    result.add "</g>"

proc walks*(): string =
  const width = left + items * (side + gap)
  const height = 246
  &"""<svg class="arr" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" width="{width}" height="{height}" role="img" aria-label="Step by step, the six products are computed first, 1 to 6, then the six sums, 7 to 12. In one loop each product is followed by its sum: 1 and 2, 3 and 4, up to 11 and 12.">""" &
    grid(0, "an operation at a time", "b * c", "a + …", proc (row, item: int): int = row * items + item + 1) &
    grid(128, "one loop", "b * c", "a + …", proc (row, item: int): int = item * 2 + row + 1) & "</svg>"
