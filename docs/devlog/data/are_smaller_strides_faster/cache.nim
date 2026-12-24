## A toy model of a processor's cache, for the post *Are smaller strides faster?*. Memory is
## cut in lines of a few items; the cache has room for some lines, on shelves (its *sets*):
## a line may only sit on the shelf its number says, and a shelf holds `ways` lines. When a
## shelf is full, the line read longest ago leaves. A read of an item whose line is not in
## the cache is a fetch. Two caches make two levels: the second is asked only when the
## first has to fetch. It is a toy: no prefetching, no timing, only counting. Its counts are
## checked against Valgrind's cachegrind (misses.sh, misses.json).

type
  Cache* = object
    lineItems*: int        ## items in a line: 8 float64 in a line of 64 bytes
    sets*, ways*: int      ## shelves, and lines a shelf holds
    slots: seq[int]        ## sets * ways line numbers, each shelf most recent first; -1 is empty
    reads*, fetches*: int

proc newCache*(lineItems, sets, ways: int): Cache =
  result = Cache(lineItems: lineItems, sets: sets, ways: ways, slots: newSeq[int](sets * ways), reads: 0, fetches: 0)
  for i in 0 ..< result.slots.len: result.slots[i] = -1

proc lines*(c: Cache): int = c.sets * c.ways
  ## How many lines the cache holds when every shelf is full.

proc read*(c: var Cache; item: int): bool =
  ## Reads the item at this place in memory; true when its line had to be fetched.
  let line = item div c.lineItems
  let first = (line mod c.sets) * c.ways      # where the line's shelf starts
  var at = 0
  while at < c.ways and c.slots[first + at] != line: inc at
  result = at == c.ways
  if result:
    inc c.fetches
    at = c.ways - 1                            # the line read longest ago leaves
  while at > 0:                                # the others move back, this line comes first
    c.slots[first + at] = c.slots[first + at - 1]
    dec at
  c.slots[first] = line
  inc c.reads

proc holds*(c: Cache; item: int): bool =
  ## Whether the item's line is in the cache now.
  let line = item div c.lineItems
  let first = (line mod c.sets) * c.ways
  result = false
  for at in 0 ..< c.ways:
    if c.slots[first + at] == line: result = true

type
  Walk* = enum wRows = "by rows", wColumns = "by columns"
  Counts* = object
    reads*, first*, second*: int    ## reads, fetches into the first level, into the second

proc place*(walk: Walk; step, rows, cols: int): int =
  ## The place in the block of the item read at this step of the walk.
  case walk
  of wRows: step
  of wColumns: (step mod rows) * cols + step div rows

proc fillBlock*(items, offset: int; l1, l2: var Cache) =
  ## What happens before any walk: the block is written from its first item to its last,
  ## which brings its lines through both caches and leaves the last ones there.
  for i in 0 ..< items:
    if l1.read(offset + i): discard l2.read(offset + i)

proc walkSquare*(walk: Walk; rows, cols, offset: int; l1, l2: var Cache): Counts =
  ## Walks a rows x cols array kept row after row, `offset` items into its first line.
  result = Counts(reads: 0, first: 0, second: 0)
  for step in 0 ..< rows * cols:
    let item = offset + place(walk, step, rows, cols)
    inc result.reads
    if l1.read(item):
      inc result.first
      if l2.read(item): inc result.second

proc walkStride*(count, stride, offset, passes: int; l1, l2: var Cache): Counts =
  ## Reads `count` items `stride` apart, `passes` times, and counts the last pass only.
  result = Counts(reads: 0, first: 0, second: 0)
  for pass in 0 ..< passes:
    for i in 0 ..< count:
      let item = offset + i * stride
      let f1 = l1.read(item)
      var f2 = false
      if f1: f2 = l2.read(item)
      if pass == passes - 1:
        inc result.reads
        if f1: inc result.first
        if f2: inc result.second
