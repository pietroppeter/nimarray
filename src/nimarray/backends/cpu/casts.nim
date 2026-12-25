## Internal: the loops that turn one dtype into another, a small procedure for each pair of families: inside each, a loop for each pair
## of dtypes.
import ../../dtypes, ../../ops, ../../kernels, ../../plain, ../../complexkernels, ../../shapes
import ../../compat/[failing, single, numbers, rows, wrapping]
import buffers, loops
include ../../compat/canfail

when not defined(js) and not defined(nimony):
  # C's `sqrt` must tell a global variable about a negative number, and an operation may stop the
  # program at a NaN: nobody asks for either here, and without them a C compiler takes several
  # square roots at a time. No value changes.
  {.localPassC: "-fno-math-errno -fno-trapping-math".}

when not defined(nimony):
  {.push checks: off.}

proc floatToFloat*(w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, x):
    floatOut(o):
      quickPairs(w, xlen, ylen, outlen): put(k, xget(i))

proc floatToBool*(w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  floatTrio(x, x, x):
    quickPairs(w, xlen, ylen, o.b.len): answers[k] = xown(i) != 0.0          # a NaN is not zero: true

proc floatToSigned*(w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, x):
    signedOut(o):
      quickPairs(w, xlen, ylen, outlen): putFloat(k, xget(i))

proc floatToUnsigned*(w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, x):
    unsignedOut(o):
      quickPairs(w, xlen, ylen, outlen): putFloat(k, xget(i))

# for a conversion an integer is read as wide as that costs nothing: on JavaScript a narrow one stays narrow
const
  one = (when defined(js): 1'i8 else: 1'i64)
  zero = (when defined(js): 0'i8 else: 0'i64)

proc boolTo*(w: var Walk; x, o: Buffer) {.canFail.} =
  let xs = rowOf(x.b)
  let n = x.b.len
  case kind(o.dtype)
  of dkSigned:
    signedOut(o):
      quickPairs(w, n, n, outlen): putInteger(k, (if xs[i]: one else: zero))
  of dkUnsigned:
    unsignedOut(o):
      quickPairs(w, n, n, outlen): putInteger(k, (if xs[i]: one else: zero))
  of dkFloat:
    floatOut(o):
      quickPairs(w, n, n, outlen): put(k, (if xs[i]: 1.0 else: 0.0))
  of dkBool, dkComplex: discard

proc signedToBool*(w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  signedTrio(x, x, x):
    quickPairs(w, xlen, ylen, o.b.len): answers[k] = xown(i) != none

proc signedToSigned*(w: var Walk; x, o: Buffer) {.canFail.} =
  signedTrio(x, x, x):
    signedOut(o):
      quickPairs(w, xlen, ylen, outlen): putInteger(k, xinteger(i))

proc signedToUnsigned*(w: var Walk; x, o: Buffer) {.canFail.} =
  signedTrio(x, x, x):
    unsignedOut(o):
      quickPairs(w, xlen, ylen, outlen): putInteger(k, xinteger(i))

proc signedToFloat*(w: var Walk; x, o: Buffer) {.canFail.} =
  signedTrio(x, x, x):
    floatOut(o):
      quickPairs(w, xlen, ylen, outlen): put(k, float(xown(i)))

proc unsignedToBool*(w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  unsignedTrio(x, x, x):
    quickPairs(w, xlen, ylen, o.b.len): answers[k] = xown(i) != none

proc unsignedToSigned*(w: var Walk; x, o: Buffer) {.canFail.} =
  unsignedTrio(x, x, x):
    signedOut(o):
      quickPairs(w, xlen, ylen, outlen): putInteger(k, xinteger(i))

proc unsignedToUnsigned*(w: var Walk; x, o: Buffer) {.canFail.} =
  unsignedTrio(x, x, x):
    unsignedOut(o):
      quickPairs(w, xlen, ylen, outlen): putInteger(k, xinteger(i))

proc unsignedToFloat*(w: var Walk; x, o: Buffer) {.canFail.} =
  unsignedTrio(x, x, x):
    floatOut(o):
      quickPairs(w, xlen, ylen, outlen): put(k, float(xown(i)))

when not defined(nimony):
  {.pop.}
