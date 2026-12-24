## R's missing number: a NaN with 1954 in the bits that arithmetic does not read
## (`R_ValueOfNA` in R's src/main/arithmetic.c). A toy for the post *A number that is not
## there*. The bits are carried by the processor, and nobody promises that they are, so this
## prints what each target does; targets.sh runs it on the three.
when defined(nimony): import std/syncio
import nimarray

when defined(js):
  proc bits(x: float): uint64 =
    ## The low half of a float64 is all that is asked here.
    var low: uint32
    {.emit: ["const v = new DataView(new ArrayBuffer(8)); v.setFloat64(0, ", x, "); ", low, " = v.getUint32(4);"].}
    uint64(low)
  proc float64Of(high, low: uint32): float =
    {.emit: ["const v = new DataView(new ArrayBuffer(8)); v.setUint32(0, ", high, "); v.setUint32(4, ", low, "); ",
             result, " = v.getFloat64(0);"].}
else:
  proc bits(x: float): uint64 = cast[uint64](x)
  proc float64Of(high, low: uint32): float = cast[float](uint64(high) shl 32 or uint64(low))

proc notAvailable*(): float = float64Of(0x7ff80000'u32, 1954)
  ## A NaN with 1954 in its last bits. R's own has 0x7ff00000 in front; this one is "quiet",
  ## which is what R's becomes at its first addition.

proc luggage*(x: float): int = int(bits(x) and 0xffffffff'u64)
  ## The number in the low half of the bits.

proc report*(): string {.raises: ArrayError.} =
  let plain = nan
  let x = asarray(@[1.0, notAvailable(), plain])
  let sums = toFloats(x + 1.0)
  let mixed = toFloats(asarray(@[notAvailable(), plain]) + asarray(@[plain, notAvailable()]))
  result = "NA " & $luggage(toFloats(x)[1]) & ", NA + 1 " & $luggage(sums[1]) & ", NaN + 1 " & $luggage(sums[2]) &
    ", NA + NaN " & $luggage(mixed[0]) & ", NaN + NA " & $luggage(mixed[1])

when isMainModule:
  try: echo report()
  except ArrayError as e: echo e.msg
