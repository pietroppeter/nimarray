## Two loops alone, for WebAssembly: the product of two tables of `float64` and a sort. They know nothing of narry's arrays: a caller
## puts numbers in memory from `numbersAt()` on, and reads the answer there. No C library, nothing to import, nothing to free.
##   sh heavy.sh OUT.wasm
type Row = ptr UncheckedArray[float]

{.emit: "/*TYPESECTION*/ extern unsigned char __heap_base;".}      # where the linker says that free memory starts
var heapBase {.importc: "__heap_base", nodecl.}: byte
proc numbersAt(): Row {.exportc.} = cast[Row](cast[uint](addr heapBase) + 15 and not 15'u)

proc product(a, b, c: Row; rows, inner, cols: int32) {.exportc.} =
  ## `c = a ∙ b`. Four steps of the inner axis at a time, and every item of `c` still takes its products from the first to the last,
  ## which is the order of narry's plain loops: so the bits are the same.
  for i in 0'i32 ..< rows:
    let to = cast[Row](addr c[i * cols])
    let left = cast[Row](addr a[i * inner])
    for j in 0'i32 ..< cols: to[j] = 0.0
    var k = 0'i32
    while k + 4 <= inner:
      let (x0, x1, x2, x3) = (left[k], left[k + 1], left[k + 2], left[k + 3])
      let b0 = cast[Row](addr b[k * cols])
      let b1 = cast[Row](addr b[(k + 1) * cols])
      let b2 = cast[Row](addr b[(k + 2) * cols])
      let b3 = cast[Row](addr b[(k + 3) * cols])
      for j in 0'i32 ..< cols:
        to[j] = (((to[j] + x0 * b0[j]) + x1 * b1[j]) + x2 * b2[j]) + x3 * b3[j]
      k += 4
    while k < inner:
      let x = left[k]
      let row = cast[Row](addr b[k * cols])
      for j in 0'i32 ..< cols: to[j] = to[j] + x * row[j]
      inc k

proc before(x, y: float): bool {.inline.} = x <= y or y != y    # a NaN goes last, and equals keep their order

proc sorted(a, scratch: Row; n: int32): Row {.exportc.} =
  ## Sorts `a` by merging runs of 1, 2, 4, ... numbers, back and forth with `scratch`; gives the one of the two that holds the answer.
  var (src, to) = (a, scratch)
  var width = 1'i32
  while width < n:
    var start = 0'i32
    while start < n:
      let middle = min(start + width, n)
      let finish = min(start + 2 * width, n)
      var (i, j) = (start, middle)
      for at in start ..< finish:
        if j >= finish or (i < middle and before(src[i], src[j])):
          to[at] = src[i]
          inc i
        else:
          to[at] = src[j]
          inc j
      start = finish
    swap(src, to)
    width *= 2
  src
