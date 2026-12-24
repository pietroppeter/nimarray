## A model of memory for the post *Why arrays?*: the same twelve temperatures, three days of four,
## kept in three ways, and what a question has to read in each. Memory is blocks of cells; a
## cell is a number, a pointer to another block, or a header (a length, a type, a shape).
## Reading is done by walking, as a program would, and the walk is recorded: the counts on the
## page are counted, not typed. It is a model: the fold in the post says what it leaves out.

type
  Layout* = enum
    loPyList    ## Python: a list of lists of numbers, each number an object of its own
    loSeqSeq    ## Nim: a seq of seqs of numbers
    loBlock     ## an array: a header and one block of numbers
  CellKind* = enum ckHeader, ckPointer, ckNumber
  Cell* = object
    kind*: CellKind
    value*: int          ## the number, or the block a pointer leads to
  Block* = object
    cells*: seq[Cell]
  Heap* = object
    layout*: Layout
    rows*, cols*: int
    blocks*: seq[Block]  ## block 0 is the one the variable names
    order*: seq[int]     ## the blocks in the order they sit in memory
  Step* = object
    blk*, cell*: int
  Trace* = object
    steps*: seq[Step]    ## every cell read, in the order it was read
    hops*: int           ## pointers followed
    values*: seq[int]    ## the numbers read, in the order they were read
  Question* = enum quAll, quRow, quColumn, quItem

const
  askRow* = 1            ## the row and the column the questions ask for
  askCol* = 2
  readings* = @[4, 9, 7, 2, 6, 12, 10, 5, 3, 8, 11, 1]
    ## degrees Celsius, three days of four readings (morning, noon, evening, night): twelve
    ## different numbers, so that each can be told from the others in a drawing
  times* = ["morning", "noon", "evening", "night"]

proc header(): Cell = Cell(kind: ckHeader, value: 0)
proc pointer(to: int): Cell = Cell(kind: ckPointer, value: to)
proc number(n: int): Cell = Cell(kind: ckNumber, value: n)

proc scattered(n: int): seq[int] =
  ## The blocks 1 .. n in an order that is not the order they were made in: objects end up
  ## wherever there was room. Always the same order, so the page is the same at every build.
  result = @[]
  var seed = 7
  var left: seq[int] = @[]
  for i in 1 .. n: left.add i
  while left.len > 0:
    seed = (seed * 37 + 11) mod 101
    let k = seed mod left.len
    result.add left[k]
    left.delete k

proc build*(layout: Layout; rows, cols: int; items: seq[int]): Heap =
  ## The numbers, kept the way of `layout`.
  result = Heap(layout: layout, rows: rows, cols: cols, blocks: @[], order: @[0])
  case layout
  of loPyList:
    # the list: a header, then a pointer per row. A row: a header, then a pointer per number.
    # A number: an object with a header (its type, how many use it) and the number.
    var outer = Block(cells: @[header()])
    for r in 0 ..< rows: outer.cells.add pointer(1 + r)
    result.blocks.add outer
    for r in 0 ..< rows:
      var row = Block(cells: @[header()])
      for c in 0 ..< cols: row.cells.add pointer(1 + rows + r * cols + c)
      result.blocks.add row
    for n in items: result.blocks.add Block(cells: @[header(), number(n)])
    for b in scattered(rows + items.len): result.order.add b
  of loSeqSeq:
    # the outer seq: a header, then for each row its length and a pointer to its numbers.
    # A row: a header (its capacity), then the numbers themselves.
    var outer = Block(cells: @[header()])
    for r in 0 ..< rows:
      outer.cells.add header()
      outer.cells.add pointer(1 + r)
    result.blocks.add outer
    for r in 0 ..< rows:
      var row = Block(cells: @[header()])
      for c in 0 ..< cols: row.cells.add number(items[r * cols + c])
      result.blocks.add row
    # rows are made one after the other, but nothing keeps them next to each other
    for b in [2, 1, 3]:
      if b <= rows: result.order.add b
    for b in 4 .. rows: result.order.add b
  of loBlock:
    # the array: a header (the shape) and one pointer; then every number, in reading order
    result.blocks.add Block(cells: @[header(), pointer(1)])
    var data = Block(cells: @[])
    for n in items: data.cells.add number(n)
    result.blocks.add data
    result.order.add 1

proc read(h: Heap; t: var Trace; blk, cell: int): int =
  ## Reads one cell and writes it in the trace. A pointer read is a pointer followed.
  t.steps.add Step(blk: blk, cell: cell)
  let c = h.blocks[blk].cells[cell]
  if c.kind == ckPointer: inc t.hops
  if c.kind == ckNumber: t.values.add c.value
  c.value

proc rowOf(h: Heap; t: var Trace; r: int): int =
  ## The block that holds row `r`, for the two layouts that have one per row.
  case h.layout
  of loPyList: h.read(t, 0, 1 + r)
  of loSeqSeq: h.read(t, 0, 2 + 2 * r)
  of loBlock: 0

proc inRow(h: Heap; t: var Trace; rowBlock, c: int): int =
  ## The number at place `c` of a row block.
  case h.layout
  of loPyList:
    let box = h.read(t, rowBlock, 1 + c)   # a pointer to the number's object
    h.read(t, box, 1)
  of loSeqSeq: h.read(t, rowBlock, 1 + c)
  of loBlock: 0

proc ask*(h: Heap; q: Question): Trace =
  ## Answers a question by walking the memory: reads everything, row `askRow`, column
  ## `askCol`, or the one number at (`askRow`, `askCol`).
  result = Trace(steps: @[], hops: 0, values: @[])
  if h.layout == loBlock:
    let data = h.read(result, 0, 1)        # the one pointer, followed once
    case q
    of quAll:
      for i in 0 ..< h.rows * h.cols: discard h.read(result, data, i)
    of quRow:
      for c in 0 ..< h.cols: discard h.read(result, data, askRow * h.cols + c)
    of quColumn:
      for r in 0 ..< h.rows: discard h.read(result, data, r * h.cols + askCol)
    of quItem:
      discard h.read(result, data, askRow * h.cols + askCol)
  else:
    case q
    of quAll:
      for r in 0 ..< h.rows:
        let row = h.rowOf(result, r)
        for c in 0 ..< h.cols: discard h.inRow(result, row, c)
    of quRow:
      let row = h.rowOf(result, askRow)
      for c in 0 ..< h.cols: discard h.inRow(result, row, c)
    of quColumn:
      for r in 0 ..< h.rows:
        let row = h.rowOf(result, r)
        discard h.inRow(result, row, askCol)
    of quItem:
      let row = h.rowOf(result, askRow)
      discard h.inRow(result, row, askCol)

proc blocksVisited*(t: Trace): int =
  ## How many different blocks of memory the walk touched.
  var seen: seq[int] = @[]
  for s in t.steps:
    if s.blk notin seen: seen.add s.blk
  seen.len

proc cellCount*(h: Heap): int =
  ## Every cell the layout takes.
  result = 0
  for b in h.blocks: result += b.cells.len

proc numberCount*(h: Heap): int =
  result = 0
  for b in h.blocks:
    for c in b.cells:
      if c.kind == ckNumber: inc result

proc layoutName*(l: Layout): string =
  case l
  of loPyList: "Python: a list of lists"
  of loSeqSeq: "Nim: a seq of seqs"
  of loBlock: "An array: one block"

proc code*(l: Layout; q: Question): string =
  ## How the question is written for each layout.
  case l
  of loPyList:
    case q
    of quAll: "[t for day in temps for t in day]"
    of quRow: "temps[1]"
    of quColumn: "[day[2] for day in temps]"
    of quItem: "temps[1][2]"
  of loSeqSeq:
    case q
    of quAll: "for day in temps:\n  for t in day: echo t"
    of quRow: "temps[1]"
    of quColumn: "for day in temps: echo day[2]"
    of quItem: "temps[1][2]"
  of loBlock:
    case q
    of quAll: "temps"
    of quRow: "temps[1]"
    of quColumn: "temps[:, 2]"
    of quItem: "temps[1, 2]"

proc label*(q: Question): string =
  case q
  of quAll: "all twelve readings"
  of quRow: "day 1"
  of quColumn: "every evening"
  of quItem: "day 1, evening"
