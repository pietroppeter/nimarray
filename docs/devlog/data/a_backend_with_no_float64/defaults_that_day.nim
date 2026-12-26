## A copy of src/narry/defaults.nim as it was that day.
## Internal: which dtypes a backend holds, and what becomes of a dtype nobody named (decision 0115).
##
## Most backends hold every dtype. One that does not declares the ones it has: `halfDTypes` for the backend `half`. A dtype that a
## program names is never changed, and fails there (`checkHeld`). A dtype that narry chooses, such as the `float64` of `zeros(3)` or of
## whole numbers divided, goes through `fitted`, which gives the backend's own of the same kind.
import dtypes, values, scalars, dispatch
import compat/failing
include compat/canfail

proc held*(d: DType; b: Backend): bool = d in dtypesAt(b)
  ## Whether arrays on the backend can hold the dtype.

proc fitted*(d: DType; b: Backend): DType =
  ## The dtype, or the one a backend without it uses in its place when nobody named one.
  if held(d, b): return d
  case kind(d)
  of dkBool: result = d
  of dkSigned: result = dtInt32
  of dkUnsigned: result = dtUint32
  of dkFloat: result = dtFloat32
  of dkComplex: result = dtComplex64

proc checkHeld*(d: DType; b: Backend) {.canFail.} =
  ## Fails when the backend has no such dtype, and says which ones it has.
  if held(d, b): return
  var there = ""
  for other in DType:
    if held(other, b):
      if there.len > 0: there.add ", "
      there.add name(other)
  fail("the backend " & nameAt(b) & " has no " & name(d) & ". It holds " & there)

proc settled*(v: var Values; b: Backend) {.canFail.} =
  ## Numbers made without a dtype, as the dtype the backend has for them. A whole number it cannot hold fails.
  let d = fitted(v.dtype, b)
  if d == v.dtype: return
  if kind(d) == dkSigned:
    for x in v.i: discard fit(Scalar(dtype: dtInt64, f: 0.0, im: 0.0, i: x, u: 0'u64), d)
  v.dtype = d
