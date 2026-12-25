## The kernel of `product.nim` with the processor's wide registers named, instead of left to the C compiler to find. For
## Nim 2 on C with gcc or clang, whose vector types these are: a `Two`, a `Four` or an `Eight` holds that many floats,
## which are multiplied and added together. Still no assembly, and no instruction is named: `target` says which processor
## a kernel is for, and the program asks the one it runs on before calling it (`runs`). No flag is needed for that.
## Built with `-ffp-contract=off` it rounds every product and every sum, and gives the bits of the other ways; with
## `-ffp-contract=fast` and `-d:fused` a product and its sum are one instruction with one rounding.
import nimarray/compat/rows
import product

{.emit: """/*INCLUDESECTION*/
#define LANES(name, n) \
  typedef double name __attribute__((vector_size(8 * n))); \
  typedef double name##InMemory __attribute__((vector_size(8 * n), aligned(8), may_alias));
LANES(Two, 2)
LANES(Four, 4)
LANES(Eight, 8)
#define takeTwo(p) (*(TwoInMemory*)(p))
#define takeFour(p) (*(FourInMemory*)(p))
#define takeEight(p) (*(EightInMemory*)(p))
#define putTwo(p, v) *(TwoInMemory*)(p) = v
#define putFour(p, v) *(FourInMemory*)(p) = v
#define putEight(p, v) *(EightInMemory*)(p) = v
#define addTimes(t, a, b) t += (a) * (b)
""".}

type
  Two {.importc, nodecl, bycopy.} = object
  Four {.importc, nodecl, bycopy.} = object
  Eight {.importc, nodecl, bycopy.} = object

proc takeTwo(p: ptr float): Two {.importc, nodecl.}
proc takeFour(p: ptr float): Four {.importc, nodecl.}
proc takeEight(p: ptr float): Eight {.importc, nodecl.}
proc put(p: ptr float; v: Two) {.importc: "putTwo", nodecl.}
proc put(p: ptr float; v: Four) {.importc: "putFour", nodecl.}
proc put(p: ptr float; v: Eight) {.importc: "putEight", nodecl.}
proc addTimes[V](t: V; a: float; b: V) {.importc: "addTimes", nodecl.}

{.push checks: off.}

template kernelOf(Which, V, take, lanes, tall, target: untyped) =
  ## A kernel of `tall` rows by two registers.
  type Which = object
  proc kernel*(which: Which; steps: int; x: Row[float]; xAt, xDown, xStep: int; y: Row[float]; yAt, yStep: int;
             z: Row[float]; zAt, zDown: int) {.codegenDecl: target & "$# $#$#", noinline.} =
    var t {.noinit.}: array[tall, array[2, V]]
    for r in 0 ..< tall:
      for c in 0 ..< 2: t[r][c] = take(addr z[zAt + r * zDown + c * lanes])
    var i = xAt
    var j = yAt
    for step in 0 ..< steps:
      let b0 = take(addr y[j])
      let b1 = take(addr y[j + lanes])
      for r in 0 ..< tall:
        let a = x[i + r * xDown]
        addTimes(t[r][0], a, b0)
        addTimes(t[r][1], a, b1)
      i = i + xStep
      j = j + yStep
    for r in 0 ..< tall:
      for c in 0 ..< 2: put(addr z[zAt + r * zDown + c * lanes], t[r][c])

const
  tallTwo* = 4
  tallFour* = 6
  tallEight* = 12
  fma = when defined(fused): ",fma" else: ""

kernelOf(ByTwo, Two, takeTwo, 2, tallTwo, "")
kernelOf(ByFour, Four, takeFour, 4, tallFour, "__attribute__((target(\"avx2" & fma & "\"))) ")
kernelOf(ByEight, Eight, takeEight, 8, tallEight, "__attribute__((target(\"avx512f\"))) ")

type Processor* = enum hasTwo = "2 at a time", hasFour = "4 at a time", hasEight = "8 at a time"

proc runs*(p: Processor): bool =
  ## Whether this processor has registers for so many floats.
  var yes {.noinit.}: cint
  case p
  of hasTwo: result = true
  of hasFour:
    {.emit: [yes, " = __builtin_cpu_supports(\"avx2\") && __builtin_cpu_supports(\"fma\");"].}
    result = yes != 0
  of hasEight:
    {.emit: [yes, " = __builtin_cpu_supports(\"avx512f\");"].}
    result = yes != 0

proc blocksOfTwo*(n, k, m: int; x, y, z: Row[float]) = inBlocks(ByTwo(), tallTwo, 4, n, k, m, x, y, z)
proc blocksOfFour*(n, k, m: int; x, y, z: Row[float]) = inBlocks(ByFour(), tallFour, 8, n, k, m, x, y, z)
proc blocksOfEight*(n, k, m: int; x, y, z: Row[float]) = inBlocks(ByEight(), tallEight, 16, n, k, m, x, y, z)

proc onlyKernel*(n, k, m: int; x, y, z: Row[float]) = inPlace(ByFour(), tallFour, 8, max(k, 1), max(n, tallFour), n, k, m, x, y, z)
  ## The kernel alone: no blocks, no copies.
proc blocksInPlace*(n, k, m: int; x, y, z: Row[float]) = inPlace(ByFour(), tallFour, 8, Deep, High, n, k, m, x, y, z)
  ## The kernel and the blocks, with no copies.

{.pop.}
