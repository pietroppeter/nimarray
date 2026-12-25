## Internal: the loops of the functions of one array.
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

proc floatQuestion*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  let n = o.b.len
  floatTrio(x, x, x):
    if op == uIsnan:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) != xown(i)
    elif op == uIsinf:
      quickPairs(w, xlen, ylen, n): answers[k] = askFloat(uIsinf, xget(i))
    elif op == uSignbit:
      quickPairs(w, xlen, ylen, n): answers[k] = askFloat(uSignbit, xget(i))
    else:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) - xown(i) == 0.0

proc floatShort*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  ## The functions every processor has a few instructions for, that do several items at a time. (Not
  ## `floor`, `ceil` and `trunc`: an Intel processor older than 2008 has none, and gcc writes for it.)
  floatTrio(x, x, o):
    perFloatShort(op):
      quickPairs(w, xlen, ylen, olen): oput(k, unaryFloat(theOp, xget(i)))

proc floatFunction*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, o):
    perFloatFunction(op):
      pairs(w, xlen, ylen, olen): oput(k, unaryFloat(theOp, xget(i)))

proc floatTrigonometry*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, o):
    perFloatTrigonometry(op):
      pairs(w, xlen, ylen, olen): oput(k, unaryFloat(theOp, xget(i)))

proc floatLogarithm*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, o):
    perFloatLogarithm(op):
      pairs(w, xlen, ylen, olen): oput(k, unaryFloat(theOp, xget(i)))

proc signedFunction*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  signedTrio(x, x, o):
    case op
    of uNegative:
      pairs(w, xlen, ylen, olen): oown(k, minus(none, xown(i)))
    of uAbs:
      pairs(w, xlen, ylen, olen): oown(k, (if xown(i) < none: minus(none, xown(i)) else: xown(i)))
    of uBitwiseInvert:
      pairs(w, xlen, ylen, olen): oown(k, not xown(i))
    else:
      pairs(w, xlen, ylen, olen): oput(k, unarySigned(uSign, xget(i), nbits))

proc unsignedFunction*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  unsignedTrio(x, x, o):
    case op
    of uNegative:
      pairs(w, xlen, ylen, olen): oown(k, minus(none, xown(i)))
    of uAbs:
      pairs(w, xlen, ylen, olen): oown(k, xown(i))
    of uBitwiseInvert:
      pairs(w, xlen, ylen, olen): oown(k, not xown(i))
    else:
      pairs(w, xlen, ylen, olen): oput(k, unaryUnsigned(uSign, xget(i), nbits))

proc notOfBools*(w: var Walk; x, o: Buffer) {.canFail.} =
  when defined(js):
    let xs = rowOf(x.b)
    let answers = rowToWrite(o.b)
    pairs(w, x.b.len, x.b.len, o.b.len): answers[k] = not xs[i]
  else:
    # as bytes: gcc turns bools around one at a time
    let xs = asBytes(rowOf(x.b))
    let answers = asBytes(rowToWrite(o.b))
    quickPairs(w, x.b.len, x.b.len, o.b.len): answers[k] = 1'u8 - xs[i]

proc complexQuestion*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  complexTrio(x, x, x):
    pairs(w, xlen, ylen, o.b.len): answers[k] = askComplex(op, xnum(i))

proc complexToBool*(w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  complexTrio(x, x, x):
    pairs(w, xlen, ylen, o.b.len): answers[k] = xre(i) != 0.0 or xim(i) != 0.0

proc complexModulus*(w: var Walk; x, o: Buffer) {.canFail.} =
  complexTrio(x, x, x):
    floatOut(o):
      pairs(w, xlen, ylen, outlen): put(k, modulus(xre(i), xim(i), narrow))

proc complexFunction*(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  # the operation is chosen again for each item: next to an `exp` it costs nothing
  complexTrio(x, x, o):
    if op == uConj:
      quickPairs(w, xlen, ylen, olen): opair(k, xre(i), -xim(i))
    else:
      pairs(w, xlen, ylen, olen):
        let z = unaryComplex(op, xnum(i), narrow)
        onum(k, z)

when not defined(nimony):
  {.pop.}
