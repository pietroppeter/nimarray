
# ---- Added to a copy of src/nimarray/backends/cpu.nim by build.sh, for the post *A plugin that knows
# arrays*: what the loop of a whole expression (onepass.nim) needs and the library does not export.
# It is not part of the library.

proc holdsFloat64*(a: CpuArray): bool {.inline.} = a.dt == dtFloat64
proc isOneNumber*(a: CpuArray): bool {.inline.} = a.shape.len == 0
proc haveOneShape*(a, b: CpuArray): bool = a == b or sameShape(a.shape, b.shape)
proc itemsOf*(a: CpuArray): int = size(a.shape)

proc liesInOneBlock*(a: CpuArray): bool =
  ## Whether the numbers are one after the other in reading order, inside their buffer.
  var step = 1
  var k = a.shape.len - 1
  while k >= 0:
    if a.strides[k] != step: return false
    step = step * a.shape[k]
    k = k - 1
  result = step > 0 and a.offset + step <= a.buf.f64.len

proc numbersOf*(a: CpuArray): Row[float64] =
  ## The address of the first number.
  result = cast[Row[float64]](addr a.buf.f64[a.offset])

proc newLike*(a: CpuArray): CpuArray {.canFail.} =
  ## A new array of the shape of `a`, for the loop to fill, every item.
  result = fresh(newBuffer(dtFloat64, size(a.shape)), a.shape)
