
# ---- Added to a copy of src/nimarray/backends/cpu.nim by build.sh, for the post *A plugin that knows
# arrays*: what the loop of a whole expression (onepass.nim) needs and the library does not export,
# and two counters. It is not part of the library.

proc liesInOneBlock*(a: CpuArray): bool =
  ## Whether the array is floats of 64 bits, one after the other in reading order.
  if a.dt != dtFloat64 or a.shape.len == 0: return false
  var step = 1
  var k = a.shape.len - 1
  while k >= 0:
    if a.strides[k] != step: return false
    step = step * a.shape[k]
    k = k - 1
  result = step > 0 and a.offset + step <= a.buf.f64.len

proc haveOneShape*(a, b: CpuArray): bool = sameShape(a.shape, b.shape)
proc countOf*(a: CpuArray): int = size(a.shape)

proc numbersOf*(a: CpuArray): Row[float64] =
  ## The address of the first number.
  result = cast[Row[float64]](addr a.buf.f64[a.offset])

proc newLike*(a: CpuArray): CpuArray {.canFail.} =
  ## A new array of the shape of `a`, for the loop to fill.
  result = fresh(newBuffer(dtFloat64, size(a.shape)), a.shape)
