## Internal: what the loops of the plugin `joined.nim` call, for the post *A plugin that knows arrays*.
## Whether the arrays of an expression can go through one loop, and how the loop reads each. A copy
## of the library gets it from build.sh, with the procedures of `doors.nim`; it is not in the library.
import dtypes, complexnumbers, backend
import backends/cpu
import compat/[rows, failing]
include compat/canfail

export rows

const together = 256           ## How many items the loop does at a time: a number inside an array is copied so often.

when defined(counted):
  var joinedLoops* {.threadvar.}: int   ## How many expressions ran in one loop.
  var stepByStep* {.threadvar.}: int    ## How many looked right in the text, and were not when they ran.
  var sizes* {.threadvar.}: string      ## How many operations each loop did.
  var whyNot* {.threadvar.}: string     ## Why each of those was not, a word for each.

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

proc refuse(m: var Match; why: string) =
  m.ok = false
  when defined(counted): whyNot.add why & ","

proc match*(m: var Match; x: Array) {.canFail.} =
  ## The array must be on the CPU backend and hold float64, and be a single number, or lie in one block
  ## and have the shape of the others.
  if not m.ok: return
  if backend(x) != bkCpu:
    m.refuse "backend"
    return
  let own = own(x, CpuArray)
  if not holdsFloat64(own): m.refuse "dtype"
  elif isOneNumber(own): discard
  elif not liesInOneBlock(own): m.refuse "layout"
  elif not m.found:
    m.found = true
    m.first = own
  elif not haveOneShape(m.first, own): m.refuse "shape"
proc match*(m: var Match; x: float) {.inline.} = discard
proc match*(m: var Match; x: int) {.inline.} = discard
proc match*(m: var Match; x: Complex[float]) =
  if m.ok: m.refuse "dtype"

proc fits*(m: Match; operations: int): bool =
  result = m.ok and m.found
  when defined(counted):
    if result:
      inc joinedLoops
      sizes.add $operations & ","
    else:
      inc stepByStep
      if m.ok: whyNot.add "no-axes,"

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
