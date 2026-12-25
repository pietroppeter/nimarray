## Internal: what the loops that the plugin `plugins/joined.nim` writes call (`oneLoop()`, decision 0062):
## whether the arrays of an expression can go through one loop, and how the loop reads each.
## Only a program built by Nimony has it.
import ../complexnumbers, ../backend
import ../backends/cpu
import rows, failing
include canfail

export rows

const together = 256           ## How many items the loop does at a time: a number inside an array is copied so often.

when defined(nimarrayCountLoops):
  # for the tests: an expression that quietly stopped joining would still give the right answer
  var joinedLoops* {.threadvar.}: int   ## How many expressions ran in one loop.
  var stepByStep* {.threadvar.}: int    ## How many looked right in the text, and were not when they ran.

type
  Match* = object
    ## What the arrays of an expression have in common, while they are looked at one by one.
    found, ok: bool
    first: CpuArray
  Lane* = object
    ## How the loop reads an array: along its numbers, or, when it holds one number, over and over a
    ## block of copies.
    row: Row[float64]
    still: bool
    copies: seq[float64]

let nothing = emptyCpuArray()

proc noMatch*(): Match {.inline.} = Match(found: false, ok: true, first: nothing)
proc forget*(m: var Match) {.inline.} = m.first = nothing

proc match*(m: var Match; x: Array) {.canFail.} =
  ## The array must be on the CPU backend and hold float64, and be a single number, or lie in one block
  ## and have the shape of the others.
  if not m.ok: return
  if backend(x) != bkCpu:
    m.ok = false
    return
  let own = own(x, CpuArray)
  if not holdsFloat64(own): m.ok = false
  elif isOneNumber(own): discard
  elif not liesInOneBlock(own): m.ok = false
  elif not m.found:
    m.found = true
    m.first = own
  elif not haveOneShape(m.first, own): m.ok = false
proc match*(m: var Match; x: float) {.inline.} = discard
proc match*(m: var Match; x: int) {.inline.} = discard
proc match*(m: var Match; x: Complex[float]) =
  m.ok = false

proc fits*(m: Match; operations: int): bool =
  result = m.ok and m.found
  when defined(nimarrayCountLoops):
    if result: inc joinedLoops
    else: inc stepByStep

proc countOf*(m: Match): int = itemsOf(m.first)
proc answerOf*(m: Match): Array {.canFail.} = asarray(newLike(m.first))

proc laneOf*(x: Array; n: int): Lane {.canFail.} =
  let own = own(x, CpuArray)
  let row = numbersOf(own)
  result = Lane(row: row, still: false, copies: @[])
  if isOneNumber(own):
    result.still = true
    let size = (if n < together: n else: together)
    result.copies = newSeq[float64](size)
    for i in 0 ..< size: result.copies[i] = row[0]
    result.row = rowOf(result.copies)
proc laneOf*(x: float; n: int): float {.inline.} = x
proc laneOf*(x: int; n: int): float {.inline.} = float(x)
proc laneOf*(x: Complex[float]; n: int): float {.inline.} = x.re     # never called: `match` has said no

proc blockAt*(start, count: int): int {.inline.} =
  ## How many items the block that starts there has.
  result = count - start
  if result > together: result = together

proc rowAt*(x: Lane; start: int): Row[float64] {.inline.} =
  result = (if x.still: x.row else: cast[Row[float64]](addr x.row[start]))
proc rowAt*(x: float; start: int): float {.inline.} = x

proc itemOf*(x: Row[float64]; i: int): float64 {.inline.} = x[i]
proc itemOf*(x: float; i: int): float64 {.inline.} = x

proc squareOf*(x: float64): float64 {.inline.} = x * x
