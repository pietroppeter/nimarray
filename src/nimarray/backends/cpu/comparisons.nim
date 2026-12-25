## Internal: the loops that compare two arrays, and the ones that work on their bits.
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

proc signedBits*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  signedTrio(x, y, o):
    case op
    of bBitwiseAnd:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) and yown(j))
    of bBitwiseOr:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) or yown(j))
    of bBitwiseXor:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) xor yown(j))
    of bBitwiseLeftShift:
      pairs(w, xlen, ylen, olen): oput(k, binarySigned(bBitwiseLeftShift, xget(i), yget(j), nbits))
    else:
      pairs(w, xlen, ylen, olen): oput(k, binarySigned(bBitwiseRightShift, xget(i), yget(j), nbits))

proc unsignedBits*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  unsignedTrio(x, y, o):
    case op
    of bBitwiseAnd:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) and yown(j))
    of bBitwiseOr:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) or yown(j))
    of bBitwiseXor:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) xor yown(j))
    of bBitwiseLeftShift:
      pairs(w, xlen, ylen, olen): oput(k, binaryUnsigned(bBitwiseLeftShift, xget(i), yget(j), nbits))
    of bBitwiseRightShift:
      pairs(w, xlen, ylen, olen): oput(k, binaryUnsigned(bBitwiseRightShift, xget(i), yget(j), nbits))
    else:
      pairs(w, xlen, ylen, olen): oput(k, binaryUnsigned(bPow, xget(i), yget(j), nbits))

proc logic*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  let xs = rowOf(x.b)
  let ys = rowOf(y.b)
  let answers = rowToWrite(o.b)
  let xlen = x.b.len
  let ylen = y.b.len
  let n = o.b.len
  # both sides are always looked at: `and` alone would skip the second, a choice at every item
  case op
  of bLogicalAnd, bBitwiseAnd, bMinimum:
    quickPairs(w, xlen, ylen, n): answers[k] = both(xs[i], ys[j])
  of bLogicalXor, bBitwiseXor:
    quickPairs(w, xlen, ylen, n): answers[k] = xs[i] != ys[j]
  of bLogicalOr, bBitwiseOr, bMaximum:
    quickPairs(w, xlen, ylen, n): answers[k] = either(xs[i], ys[j])
  of bEqual:
    quickPairs(w, xlen, ylen, n): answers[k] = xs[i] == ys[j]
  of bLess:
    quickPairs(w, xlen, ylen, n): answers[k] = both(not xs[i], ys[j])      # false is less than true
  of bLessEqual:
    quickPairs(w, xlen, ylen, n): answers[k] = either(not xs[i], ys[j])
  else: discard

proc floatComparison*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  let n = o.b.len
  floatTrio(x, y, x):
    if op == bEqual:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) == yown(j)
    elif op == bLess:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) < yown(j)
    else:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) <= yown(j)

proc signedComparison*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  let n = o.b.len
  signedTrio(x, y, x):
    if op == bEqual:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) == yown(j)
    elif op == bLess:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) < yown(j)
    else:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) <= yown(j)

proc unsignedComparison*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  let n = o.b.len
  unsignedTrio(x, y, x):
    if op == bEqual:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) == yown(j)
    elif op == bLess:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) < yown(j)
    else:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) <= yown(j)

when not defined(nimony):
  {.pop.}
