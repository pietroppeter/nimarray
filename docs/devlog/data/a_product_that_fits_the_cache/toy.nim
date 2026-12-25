## A small matrix product to watch, for the post *A matrix product that fits the cache*: two tables of 8 by 8, and a cache
## with room for a few lines of 4 numbers. Each way of multiplying becomes a list of moments; a moment says which numbers
## are read or written in memory, which stay in the registers, and how many multiplications it makes. The cache is the
## toy of *Are smaller strides faster?*, which was checked there against cachegrind.
import ../are_smaller_strides_faster/cache

const
  side* = 8
  line* = 4               ## numbers in a line of memory
  room* = 10              ## lines in the cache
  tall* = 2               ## rows of a tile
  wide* = 4               ## columns of a tile
  squares = side * side

type
  Way* = enum wDefinition, wRows, wTiles
  Table* = enum tX, tY, tZ
  Moment* = object
    asked*: seq[int]      ## the numbers asked of memory, in order: a place in x, then in y, then in z
    held*: seq[int]       ## the numbers in the registers
    products*: int        ## multiplications made
  Machine* = object
    way*: Way
    moments*: seq[Moment]
    at*: int              ## how many moments have passed
    cache*: Cache
    products*, asked*, fetched*: int

func place*(t: Table; r, c: int): int = ord(t) * squares + r * side + c

func momentsOf*(way: Way): seq[Moment] =
  case way
  of wDefinition:
    for r in 0 ..< side:
      for c in 0 ..< side:
        for i in 0 ..< side:
          result.add Moment(asked: @[place(tX, r, i), place(tY, i, c)], held: @[place(tZ, r, c)], products: 1)
        result.add Moment(asked: @[place(tZ, r, c)])                          # the sum is written down
  of wRows:
    for r in 0 ..< side:
      for i in 0 ..< side:
        result.add Moment(asked: @[place(tX, r, i)])
        for c in 0 ..< side:
          result.add Moment(asked: @[place(tY, i, c), place(tZ, r, c)], held: @[place(tX, r, i)], products: 1)
  of wTiles:
    for c0 in countup(0, side - 1, wide):
      for r0 in countup(0, side - 1, tall):
        var tile: seq[int]
        for r in r0 ..< r0 + tall:
          for c in c0 ..< c0 + wide: tile.add place(tZ, r, c)
        result.add Moment(asked: tile)                                        # the tile is taken out
        for i in 0 ..< side:
          var asked: seq[int]
          for r in r0 ..< r0 + tall: asked.add place(tX, r, i)
          for c in c0 ..< c0 + wide: asked.add place(tY, i, c)
          result.add Moment(asked: asked, held: tile, products: tall * wide)
        result.add Moment(asked: tile)                                        # and put back

proc start*(way: Way): Machine =
  Machine(way: way, moments: momentsOf(way), cache: newCache(line, 1, room))

proc step*(m: var Machine) =
  ## One moment: every number asked of memory goes through the cache.
  if m.at >= m.moments.len: return
  for item in m.moments[m.at].asked:
    inc m.asked
    if m.cache.read(item): inc m.fetched
  m.products += m.moments[m.at].products
  inc m.at

proc toEnd*(m: var Machine) =
  while m.at < m.moments.len: m.step()

when isMainModule:
  for way in Way:
    var m = start(way)
    m.toEnd()
    echo way, " products ", m.products, " asked ", m.asked, " fetched ", m.fetched, " moments ", m.moments.len
