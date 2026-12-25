## Internal: the loops of the arithmetic on two arrays, and of the maths functions of two.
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

proc rowsInto*[T: Plain](op: BinaryOp; w: var Walk; z, x, y: Row[T]; zlen, xlen, ylen: int) {.noinline, canFail.} =
  ## Into new numbers, `z`, from the first to the last.
  perPlain(op):
    quickPairs(w, xlen, ylen, zlen): z[k] = plain(theOp, x[i], y[j])

proc rowsOverFirst*[T: Plain](op: BinaryOp; w: var Walk; x, y: Row[T]; xlen, ylen: int) {.noinline, canFail.} =
  ## Over the first array's numbers.
  perPlain(op):
    quickPairs(w, xlen, ylen, uncounted): x[i] = plain(theOp, x[i], y[j])

proc rowsOverSecond*[T: Plain](op: BinaryOp; w: var Walk; x, y: Row[T]; xlen, ylen: int) {.noinline, canFail.} =
  ## Over the second array's.
  perPlain(op):
    quickPairs(w, xlen, ylen, uncounted): y[j] = plain(theOp, x[i], y[j])

when not defined(nimony):
  {.pop.}

proc arithmetic*[T: Plain](op: BinaryOp; w: var Walk; place: Place; z: var Numbers[T]; x, y: Numbers[T]) {.canFail.} =
  ## `z` is where the answer goes: new numbers, or `x` or `y` again.
  if w.runs <= 0: return
  case place
  of onNew: rowsInto(op, w, rowToWrite(z), rowOf(x), rowOf(y), z.len, x.len, y.len)
  of onFirst: rowsOverFirst(op, w, rowToWrite(z), rowOf(y), z.len, y.len)
  of onSecond: rowsOverSecond(op, w, rowOf(x), rowToWrite(z), x.len, z.len)

proc arithmetic*(op: BinaryOp; w: var Walk; place: Place; x, y, o: Buffer) {.canFail.} =
  case x.dtype
  of dtInt8: arithmetic(op, w, place, o.i8, x.i8, y.i8)
  of dtInt16: arithmetic(op, w, place, o.i16, x.i16, y.i16)
  of dtInt32: arithmetic(op, w, place, o.i32, x.i32, y.i32)
  of dtInt64: arithmetic(op, w, place, o.i64, x.i64, y.i64)
  of dtUint8: arithmetic(op, w, place, o.u8, x.u8, y.u8)
  of dtUint16: arithmetic(op, w, place, o.u16, x.u16, y.u16)
  of dtUint32: arithmetic(op, w, place, o.u32, x.u32, y.u32)
  of dtUint64: arithmetic(op, w, place, o.u64, x.u64, y.u64)
  of dtFloat32: arithmetic(op, w, place, o.f32, x.f32, y.f32)
  of dtFloat64: arithmetic(op, w, place, o.f64, x.f64, y.f64)
  of dtBool, dtComplex64, dtComplex128: discard

# The others: one procedure per family, so that each stays small. A JavaScript engine does not
# optimise a function of thousands of lines, and one procedure with every loop of `binary` was ten
# times slower there than these (the post *The reference CPU backend* measures it).

when not defined(nimony):
  {.push checks: off.}

proc floatMaths*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  floatTrio(x, y, o):
    perFloatMaths(op):
      pairs(w, xlen, ylen, olen): oput(k, binaryFloat(theOp, xget(i), yget(j)))

proc floatDivision*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  ## The three whose steps depend on the width of the numbers (`kernels.nim`).
  let narrow = x.dtype == dtFloat32
  floatTrio(x, y, o):
    if op == bFloorDivide:
      pairs(w, xlen, ylen, olen): oput(k, floorDivideFloat(xget(i), yget(j), narrow))
    elif op == bRemainder:
      pairs(w, xlen, ylen, olen): oput(k, remainderFloat(xget(i), yget(j), narrow))
    else:
      pairs(w, xlen, ylen, olen): oput(k, nextAfterFloat(xget(i), yget(j), narrow))

proc signedDivision*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  signedTrio(x, y, o):
    perIntegerDivision(op):
      pairs(w, xlen, ylen, olen): oput(k, binarySigned(theOp, xget(i), yget(j), nbits))

proc signedPower*(w: var Walk; x, y, o: Buffer; negative: var bool) {.canFail.} =
  ## An exponent below zero is one that integers refuse: `negative` says there was one.
  signedTrio(x, y, o):
    pairs(w, xlen, ylen, olen):
      if yget(j) < 0'i64: negative = true
      else: oput(k, binarySigned(bPow, xget(i), yget(j), nbits))

proc unsignedDivision*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  unsignedTrio(x, y, o):
    perIntegerDivision(op):
      pairs(w, xlen, ylen, olen): oput(k, binaryUnsigned(theOp, xget(i), yget(j), nbits))

proc complexArithmetic*(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  complexTrio(x, y, o):
    if op == bMultiply:
      pairs(w, xlen, ylen, olen):
        let ar = xre(i)
        let ai = xim(i)
        let br = yre(j)
        let bi = yim(j)
        opair(k, productRe(ar, ai, br, bi, narrow), productIm(ar, ai, br, bi, narrow))
    elif op == bDivide:
      pairs(w, xlen, ylen, olen):
        let z = quotient(xnum(i), ynum(j), narrow)
        onum(k, z)
    else:
      pairs(w, xlen, ylen, olen):
        let z = power(xnum(i), ynum(j), narrow)
        onum(k, z)

proc complexEqual*(w: var Walk; x, y, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  complexTrio(x, y, x):
    pairs(w, xlen, ylen, o.b.len): answers[k] = xre(i) == yre(j) and xim(i) == yim(j)

proc floatsToComplex*(w: var Walk; x, y, o: Buffer) {.canFail.} =
  ## The real parts from `x`, the imaginary parts from `y`.
  floatTrio(x, y, o):
    pairs(w, xlen, ylen, olen div 2):
      oput(2 * k, xget(i))
      oput(2 * k + 1, yget(j))

when not defined(nimony):
  {.pop.}
