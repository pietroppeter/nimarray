## Three days of temperatures, four readings a day, twice: as a sequence of sequences and as
## one block with a shape. The toy of the post *Why arrays?*, small enough to read whole. It
## is not the library: nimarray's array is built in the steps of the roadmap.
import std/assertions

# ---- a sequence of sequences

type Nested* = seq[seq[int]]
  ## Days, each a sequence of its own, somewhere in memory.

proc column*(t: Nested; c: int): seq[int] =
  ## A column has to be built: one number fetched from each row, into a new sequence.
  result = @[]
  for row in t: result.add row[c]

proc `-`*(a, b: Nested): Nested =
  ## The loop over rows and the loop inside a row, written out.
  result = @[]
  for r in 0 ..< a.len:
    var row: seq[int] = @[]
    for c in 0 ..< a[r].len: row.add a[r][c] - b[r][c]
    result.add row

# ---- one block and a shape

type Grid* = object
  ## One run of numbers, and how to read it: so many rows of so many columns.
  rows*, cols*: int
  items*: seq[int]

proc grid*(rows, cols: int; items: seq[int]): Grid =
  ## The numbers cannot be read as a grid unless they fill it exactly.
  assert items.len == rows * cols, "a grid of " & $rows & " by " & $cols & " holds " & $(rows * cols) & " numbers"
  Grid(rows: rows, cols: cols, items: items)

proc `[]`*(t: Grid; r, c: int): int =
  ## Where a number is: whole rows before it, then its place in its row.
  t.items[r * t.cols + c]

proc `-`*(a, b: Grid): Grid =
  ## One loop, whatever the shape: the two blocks are walked side by side.
  assert a.rows == b.rows and a.cols == b.cols, "the two grids have different shapes"
  result = Grid(rows: a.rows, cols: a.cols, items: newSeq[int](a.items.len))
  for i in 0 ..< a.items.len: result.items[i] = a.items[i] - b.items[i]

proc `+`*(a, b: Grid): Grid =
  ## The same loop, adding.
  assert a.rows == b.rows and a.cols == b.cols, "the two grids have different shapes"
  result = Grid(rows: a.rows, cols: a.cols, items: newSeq[int](a.items.len))
  for i in 0 ..< a.items.len: result.items[i] = a.items[i] + b.items[i]

proc sum*(t: Grid): int =
  result = 0
  for x in t.items: result += x

# ---- a part of the block, without a copy

type Strip* = object
  ## A row or a column of a grid: no numbers of its own, only where to start in the grid's
  ## block, how far to jump, and how many times.
  start*, step*, count*: int

proc row*(t: Grid; r: int): Strip = Strip(start: r * t.cols, step: 1, count: t.cols)
proc col*(t: Grid; c: int): Strip = Strip(start: c, step: t.cols, count: t.rows)

proc max*(t: Grid; s: Strip): int =
  ## The largest number of the strip, read straight out of the grid's block.
  result = t.items[s.start]
  for k in 1 ..< s.count:
    let x = t.items[s.start + k * s.step]
    if x > result: result = x

proc `$`*(t: Grid): string =
  result = ""
  for r in 0 ..< t.rows:
    if r > 0: result.add "\n"
    for c in 0 ..< t.cols:
      if c > 0: result.add " "
      let s = $t[r, c]
      if s.len < 2: result.add " "
      result.add s
