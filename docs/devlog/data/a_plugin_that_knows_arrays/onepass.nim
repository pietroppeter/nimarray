## What a program imports to have its expressions computed in one loop, in the post *A plugin that
## knows arrays*: `oneLoop()`, on a line of its own, hands the module to the plugin `joined.nim`, and
## the rest is what the plugin's loops call. Nimony only, and only with the copy of the library that
## build.sh makes (`doors.nim`).
import nimarray
import nimarray/[ops, kernels]
import nimarray/backends/cpu
import nimarray/compat/rows
include nimarray/compat/canfail

export rows

template oneLoop*() = {.plugin: "joined".}

var joinedLoops* {.threadvar.}: int   ## How many expressions ran in one loop.
var stepByStep* {.threadvar.}: int    ## How many looked right in the text, and were not when they ran.

var sizes* {.threadvar.}: string      ## How many operations each loop did.
var whyNot* {.threadvar.}: string     ## Why each of those was not, a word for each.

type Match* = object
  ## What the arrays of an expression have in common, while they are looked at one by one.
  found, ok: bool
  first: CpuArray

proc noMatch*(): Match = Match(found: false, ok: true, first: emptyCpuArray())

proc refuse(m: var Match; why: string) =
  m.ok = false
  whyNot.add why & ","

proc match*(m: var Match; x: Array) {.canFail.} =
  ## The array must be on the CPU backend, hold float64 in one block, and have the shape of the others.
  if not m.ok: return
  if backend(x) != bkCpu:
    m.refuse "backend"
    return
  let own = own(x, CpuArray)
  if dtype(own) != dtFloat64: m.refuse "dtype"
  elif shape(own).len == 0: m.refuse "no-axes"
  elif not liesInOneBlock(own): m.refuse "layout"
  elif not m.found:
    m.found = true
    m.first = own
  elif not haveOneShape(m.first, own): m.refuse "shape"
proc match*(m: var Match; x: float) = discard
proc match*(m: var Match; x: int) = discard
proc match*(m: var Match; x: Complex[float]) =
  if m.ok: m.refuse "dtype"

proc fits*(m: Match; operations: int): bool =
  result = m.ok and m.found
  if result:
    inc joinedLoops
    sizes.add $operations & ","
  else: inc stepByStep

proc count*(m: Match): int = countOf(m.first)
proc answer*(m: Match): Array {.canFail.} = asarray(newLike(m.first))

proc numbers*(x: Array): Row[float64] {.canFail.} = numbersOf(own(x, CpuArray))
proc numbers*(x: float): float = x
proc numbers*(x: int): float = float(x)
proc numbers*(x: Complex[float]): float = x.re     # never called: `match` has said no

template at*(x: Row[float64]; i: int): float64 = x[i]
template at*(x: float; i: int): float64 = x

# The functions of one number, by the library's own kernels: the same bits.
proc expEach*(x: float64): float64 {.inline.} = unaryFloat(uExp, x)
proc logEach*(x: float64): float64 {.inline.} = unaryFloat(uLog, x)
proc sqrtEach*(x: float64): float64 {.inline.} = unaryFloat(uSqrt, x)
proc absEach*(x: float64): float64 {.inline.} = unaryFloat(uAbs, x)
proc negativeEach*(x: float64): float64 {.inline.} = unaryFloat(uNegative, x)
