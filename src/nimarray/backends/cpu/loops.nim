## Internal: the templates that write the loops of the CPU backend, for each dtype and for each operation.
import ../../dtypes, ../../ops, ../../kernels, ../../complexkernels, ../../compat/wrapping
import ../../compat/[single, numbers, rows]
import buffers

# ---- One loop per dtype and per operation
#
# A buffer holds its numbers at their own width, and the kernels compute wide (a float64, an
# int64, a uint64). The templates below choose, once, how the buffers of a call are read and
# written: `xget` and `yget` read an item wide, `oput` and `put` store one. They are written
# out for each dtype of a family, so the loop that follows is compiled once per dtype, with
# nothing to choose inside it.

template floatTrio*(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtFloat32:
    let xs = rowOf(x.f32)
    let ys = rowOf(y.f32)
    let orow {.inject.} = rowToWrite(o.f32)
    let xlen {.inject.} = x.f32.len
    let ylen {.inject.} = y.f32.len
    let olen {.inject.} = o.f32.len
    template xget(at: int): float {.inject.} = float(xs[at])
    template yget(at: int): float {.inject.} = float(ys[at])
    template oput(at: int; v: float) {.inject.} = orow[at] = single(v)
    template xown(at: int): float32 {.inject.} = xs[at]
    template yown(at: int): float32 {.inject.} = ys[at]
    template oown(at: int; v: float32) {.inject.} = orow[at] = v
    body
  of dtFloat64:
    let xs = rowOf(x.f64)
    let ys = rowOf(y.f64)
    let orow {.inject.} = rowToWrite(o.f64)
    let xlen {.inject.} = x.f64.len
    let ylen {.inject.} = y.f64.len
    let olen {.inject.} = o.f64.len
    template xget(at: int): float {.inject.} = xs[at]
    template yget(at: int): float {.inject.} = ys[at]
    template oput(at: int; v: float) {.inject.} = orow[at] = v
    template xown(at: int): float64 {.inject.} = xs[at]
    template yown(at: int): float64 {.inject.} = ys[at]
    template oown(at: int; v: float64) {.inject.} = orow[at] = v
    body
  else: discard

template signedTrio*(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtInt8:
    const nbits {.inject.} = 8
    let xs = rowOf(x.i8)
    let ys = rowOf(y.i8)
    let os = rowToWrite(o.i8)
    let xlen {.inject.} = x.i8.len
    let ylen {.inject.} = y.i8.len
    let olen {.inject.} = o.i8.len
    template xget(at: int): int64 {.inject.} = int64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: int64(xs[at]))
    template yget(at: int): int64 {.inject.} = int64(ys[at])
    template oput(at: int; v: int64) {.inject.} = os[at] = int8(v)
    template xown(at: int): int8 {.inject.} = xs[at]
    template yown(at: int): int8 {.inject.} = ys[at]
    const none {.inject.} = 0'i8
    template oown(at: int; v: int8) {.inject.} = os[at] = v
    body
  of dtInt16:
    const nbits {.inject.} = 16
    let xs = rowOf(x.i16)
    let ys = rowOf(y.i16)
    let os = rowToWrite(o.i16)
    let xlen {.inject.} = x.i16.len
    let ylen {.inject.} = y.i16.len
    let olen {.inject.} = o.i16.len
    template xget(at: int): int64 {.inject.} = int64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: int64(xs[at]))
    template yget(at: int): int64 {.inject.} = int64(ys[at])
    template oput(at: int; v: int64) {.inject.} = os[at] = int16(v)
    template xown(at: int): int16 {.inject.} = xs[at]
    template yown(at: int): int16 {.inject.} = ys[at]
    const none {.inject.} = 0'i16
    template oown(at: int; v: int16) {.inject.} = os[at] = v
    body
  of dtInt32:
    const nbits {.inject.} = 32
    let xs = rowOf(x.i32)
    let ys = rowOf(y.i32)
    let os = rowToWrite(o.i32)
    let xlen {.inject.} = x.i32.len
    let ylen {.inject.} = y.i32.len
    let olen {.inject.} = o.i32.len
    template xget(at: int): int64 {.inject.} = int64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: int64(xs[at]))
    template yget(at: int): int64 {.inject.} = int64(ys[at])
    template oput(at: int; v: int64) {.inject.} = os[at] = int32(v)
    template xown(at: int): int32 {.inject.} = xs[at]
    template yown(at: int): int32 {.inject.} = ys[at]
    const none {.inject.} = 0'i32
    template oown(at: int; v: int32) {.inject.} = os[at] = v
    body
  of dtInt64:
    const nbits {.inject.} = 64
    let xs = rowOf(x.i64)
    let ys = rowOf(y.i64)
    let os = rowToWrite(o.i64)
    let xlen {.inject.} = x.i64.len
    let ylen {.inject.} = y.i64.len
    let olen {.inject.} = o.i64.len
    template xget(at: int): int64 {.inject.} = xs[at]
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: xs[at])
    template yget(at: int): int64 {.inject.} = ys[at]
    template oput(at: int; v: int64) {.inject.} = os[at] = v
    template xown(at: int): int64 {.inject.} = xs[at]
    template yown(at: int): int64 {.inject.} = ys[at]
    const none {.inject.} = 0'i64
    template oown(at: int; v: int64) {.inject.} = os[at] = v
    body
  else: discard

template unsignedTrio*(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtUint8:
    const nbits {.inject.} = 8
    let xs = rowOf(x.u8)
    let ys = rowOf(y.u8)
    let os = rowToWrite(o.u8)
    let xlen {.inject.} = x.u8.len
    let ylen {.inject.} = y.u8.len
    let olen {.inject.} = o.u8.len
    template xget(at: int): uint64 {.inject.} = uint64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: uint64(xs[at]))
    template yget(at: int): uint64 {.inject.} = uint64(ys[at])
    template oput(at: int; v: uint64) {.inject.} = os[at] = uint8(v)
    template xown(at: int): uint8 {.inject.} = xs[at]
    template yown(at: int): uint8 {.inject.} = ys[at]
    const none {.inject.} = 0'u8
    template oown(at: int; v: uint8) {.inject.} = os[at] = v
    body
  of dtUint16:
    const nbits {.inject.} = 16
    let xs = rowOf(x.u16)
    let ys = rowOf(y.u16)
    let os = rowToWrite(o.u16)
    let xlen {.inject.} = x.u16.len
    let ylen {.inject.} = y.u16.len
    let olen {.inject.} = o.u16.len
    template xget(at: int): uint64 {.inject.} = uint64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: uint64(xs[at]))
    template yget(at: int): uint64 {.inject.} = uint64(ys[at])
    template oput(at: int; v: uint64) {.inject.} = os[at] = uint16(v)
    template xown(at: int): uint16 {.inject.} = xs[at]
    template yown(at: int): uint16 {.inject.} = ys[at]
    const none {.inject.} = 0'u16
    template oown(at: int; v: uint16) {.inject.} = os[at] = v
    body
  of dtUint32:
    const nbits {.inject.} = 32
    let xs = rowOf(x.u32)
    let ys = rowOf(y.u32)
    let os = rowToWrite(o.u32)
    let xlen {.inject.} = x.u32.len
    let ylen {.inject.} = y.u32.len
    let olen {.inject.} = o.u32.len
    template xget(at: int): uint64 {.inject.} = uint64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: uint64(xs[at]))
    template yget(at: int): uint64 {.inject.} = uint64(ys[at])
    template oput(at: int; v: uint64) {.inject.} = os[at] = uint32(v)
    template xown(at: int): uint32 {.inject.} = xs[at]
    template yown(at: int): uint32 {.inject.} = ys[at]
    const none {.inject.} = 0'u32
    template oown(at: int; v: uint32) {.inject.} = os[at] = v
    body
  of dtUint64:
    const nbits {.inject.} = 64
    let xs = rowOf(x.u64)
    let ys = rowOf(y.u64)
    let os = rowToWrite(o.u64)
    let xlen {.inject.} = x.u64.len
    let ylen {.inject.} = y.u64.len
    let olen {.inject.} = o.u64.len
    template xget(at: int): uint64 {.inject.} = xs[at]
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: xs[at])
    template yget(at: int): uint64 {.inject.} = ys[at]
    template oput(at: int; v: uint64) {.inject.} = os[at] = v
    template xown(at: int): uint64 {.inject.} = xs[at]
    template yown(at: int): uint64 {.inject.} = ys[at]
    const none {.inject.} = 0'u64
    template oown(at: int; v: uint64) {.inject.} = os[at] = v
    body
  else: discard

# A complex number is read and written whole, as a `Number`. The buffers are of floats, and `i` counts
# pairs. `narrow` says whether the kernels round to a float32 on the way.

template complexTrio*(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtFloat32:
    const narrow {.inject.} = true
    let xs = rowOf(x.f32)
    let ys = rowOf(y.f32)
    let os = rowToWrite(o.f32)
    let xlen {.inject.} = x.f32.len div 2
    let ylen {.inject.} = y.f32.len div 2
    let olen {.inject.} = o.f32.len div 2
    template xnum(at: int): Number {.inject.} = number(float(xs[2 * at]), float(xs[2 * at + 1]))
    template ynum(at: int): Number {.inject.} = number(float(ys[2 * at]), float(ys[2 * at + 1]))
    template xre(at: int): float {.inject.} = float(xs[2 * at])
    template xim(at: int): float {.inject.} = float(xs[2 * at + 1])
    template yre(at: int): float {.inject.} = float(ys[2 * at])
    template yim(at: int): float {.inject.} = float(ys[2 * at + 1])
    template ore(at: int): float {.inject.} = float(os[2 * at])
    template oim(at: int): float {.inject.} = float(os[2 * at + 1])
    template opair(at: int; re, im: float) {.inject.} =
      os[2 * at] = single(re)
      os[2 * at + 1] = single(im)
    template onum(at: int; v: Number) {.inject.} =
      os[2 * at] = single(v.re)
      os[2 * at + 1] = single(v.im)
    body
  of dtFloat64:
    const narrow {.inject.} = false
    let xs = rowOf(x.f64)
    let ys = rowOf(y.f64)
    let os = rowToWrite(o.f64)
    let xlen {.inject.} = x.f64.len div 2
    let ylen {.inject.} = y.f64.len div 2
    let olen {.inject.} = o.f64.len div 2
    template xnum(at: int): Number {.inject.} = number(xs[2 * at], xs[2 * at + 1])
    template ynum(at: int): Number {.inject.} = number(ys[2 * at], ys[2 * at + 1])
    template xre(at: int): float {.inject.} = xs[2 * at]
    template xim(at: int): float {.inject.} = xs[2 * at + 1]
    template yre(at: int): float {.inject.} = ys[2 * at]
    template yim(at: int): float {.inject.} = ys[2 * at + 1]
    template ore(at: int): float {.inject.} = os[2 * at]
    template oim(at: int): float {.inject.} = os[2 * at + 1]
    template opair(at: int; re, im: float) {.inject.} =
      os[2 * at] = re
      os[2 * at + 1] = im
    template onum(at: int; v: Number) {.inject.} =
      os[2 * at] = v.re
      os[2 * at + 1] = v.im
    body
  else: discard

# The same for an answer of another family than what is read (a conversion): `put`, and the
# width of the answer, `obits`.

template floatOut*(o: Buffer; body: untyped) =
  case o.dtype
  of dtFloat32:
    let outs = rowToWrite(o.f32)
    let outlen {.inject.} = o.f32.len
    template put(at: int; v: float) {.inject.} = outs[at] = single(v)
    body
  of dtFloat64:
    let outs = rowToWrite(o.f64)
    let outlen {.inject.} = o.f64.len
    template put(at: int; v: float) {.inject.} = outs[at] = v
    body
  else: discard

template signedOut*(o: Buffer; body: untyped) =
  case o.dtype
  of dtInt8:
    const obits {.inject.} = 8
    let outs = rowToWrite(o.i8)
    let outlen {.inject.} = o.i8.len
    template put(at: int; v: int64) {.inject.} = outs[at] = int8(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedInt8(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeInt8(clamped(v, -128.0, 127.0))
    body
  of dtInt16:
    const obits {.inject.} = 16
    let outs = rowToWrite(o.i16)
    let outlen {.inject.} = o.i16.len
    template put(at: int; v: int64) {.inject.} = outs[at] = int16(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedInt16(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeInt16(clamped(v, -32768.0, 32767.0))
    body
  of dtInt32:
    const obits {.inject.} = 32
    let outs = rowToWrite(o.i32)
    let outlen {.inject.} = o.i32.len
    template put(at: int; v: int64) {.inject.} = outs[at] = int32(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedInt32(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeInt32(clamped(v, -2147483648.0, 2147483647.0))
    body
  of dtInt64:
    const obits {.inject.} = 64
    let outs = rowToWrite(o.i64)
    let outlen {.inject.} = o.i64.len
    template put(at: int; v: int64) {.inject.} = outs[at] = v
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedInt64(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = floatToSigned(v, 64)
    body
  else: discard

template unsignedOut*(o: Buffer; body: untyped) =
  case o.dtype
  of dtUint8:
    const obits {.inject.} = 8
    let outs = rowToWrite(o.u8)
    let outlen {.inject.} = o.u8.len
    template put(at: int; v: uint64) {.inject.} = outs[at] = uint8(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedUint8(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeUint8(clamped(v, 0.0, 255.0))
    body
  of dtUint16:
    const obits {.inject.} = 16
    let outs = rowToWrite(o.u16)
    let outlen {.inject.} = o.u16.len
    template put(at: int; v: uint64) {.inject.} = outs[at] = uint16(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedUint16(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeUint16(clamped(v, 0.0, 65535.0))
    body
  of dtUint32:
    const obits {.inject.} = 32
    let outs = rowToWrite(o.u32)
    let outlen {.inject.} = o.u32.len
    template put(at: int; v: uint64) {.inject.} = outs[at] = uint32(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedUint32(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeUint32(clamped(v, 0.0, 4294967295.0))
    body
  of dtUint64:
    const obits {.inject.} = 64
    let outs = rowToWrite(o.u64)
    let outlen {.inject.} = o.u64.len
    template put(at: int; v: uint64) {.inject.} = outs[at] = v
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedUint64(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = floatToUnsigned(v, 64)
    body
  else: discard

# And the operation: `body` is written once and compiled once per operation, with `theOp` a
# constant, so that the kernel it calls (an inline procedure with a `case` on the operation)
# keeps only one branch.

template perPlain*(op: BinaryOp; body: untyped) =
  case op
  of bAdd:
    const theOp {.inject.} = bAdd
    body
  of bSubtract:
    const theOp {.inject.} = bSubtract
    body
  of bMultiply:
    const theOp {.inject.} = bMultiply
    body
  of bDivide:
    const theOp {.inject.} = bDivide
    body
  of bMaximum:
    const theOp {.inject.} = bMaximum
    body
  of bMinimum:
    const theOp {.inject.} = bMinimum
    body
  else: discard

template perFloatMaths*(op: BinaryOp; body: untyped) =
  case op
  of bPow:
    const theOp {.inject.} = bPow
    body
  of bAtan2:
    const theOp {.inject.} = bAtan2
    body
  of bHypot:
    const theOp {.inject.} = bHypot
    body
  of bLogaddexp:
    const theOp {.inject.} = bLogaddexp
    body
  of bCopysign:
    const theOp {.inject.} = bCopysign
    body
  else: discard

template perIntegerDivision*(op: BinaryOp; body: untyped) =
  case op
  of bFloorDivide:
    const theOp {.inject.} = bFloorDivide
    body
  of bRemainder:
    const theOp {.inject.} = bRemainder
    body
  else: discard

template perFloatShort*(op: UnaryOp; body: untyped) =
  case op
  of uNegative:
    const theOp {.inject.} = uNegative
    body
  of uAbs:
    const theOp {.inject.} = uAbs
    body
  of uSqrt:
    const theOp {.inject.} = uSqrt
    body
  of uRound:
    const theOp {.inject.} = uRound
    body
  else: discard

template perFloatFunction*(op: UnaryOp; body: untyped) =
  case op
  of uFloor:
    const theOp {.inject.} = uFloor
    body
  of uCeil:
    const theOp {.inject.} = uCeil
    body
  of uTrunc:
    const theOp {.inject.} = uTrunc
    body
  of uExp:
    const theOp {.inject.} = uExp
    body
  of uLog:
    const theOp {.inject.} = uLog
    body
  of uSin:
    const theOp {.inject.} = uSin
    body
  of uCos:
    const theOp {.inject.} = uCos
    body
  else: discard

template perFloatTrigonometry*(op: UnaryOp; body: untyped) =
  case op
  of uTan:
    const theOp {.inject.} = uTan
    body
  of uAsin:
    const theOp {.inject.} = uAsin
    body
  of uAcos:
    const theOp {.inject.} = uAcos
    body
  of uAtan:
    const theOp {.inject.} = uAtan
    body
  of uSinh:
    const theOp {.inject.} = uSinh
    body
  of uCosh:
    const theOp {.inject.} = uCosh
    body
  of uTanh:
    const theOp {.inject.} = uTanh
    body
  of uAsinh:
    const theOp {.inject.} = uAsinh
    body
  of uAcosh:
    const theOp {.inject.} = uAcosh
    body
  of uAtanh:
    const theOp {.inject.} = uAtanh
    body
  else: discard

template perFloatLogarithm*(op: UnaryOp; body: untyped) =
  case op
  of uSign:
    const theOp {.inject.} = uSign
    body
  of uExpm1:
    const theOp {.inject.} = uExpm1
    body
  of uLog1p:
    const theOp {.inject.} = uLog1p
    body
  of uLog2:
    const theOp {.inject.} = uLog2
    body
  of uLog10:
    const theOp {.inject.} = uLog10
    body
  of uReciprocal:
    const theOp {.inject.} = uReciprocal
    body
  else: discard

# Moving items without looking at them (a copy, a join, a choice): the same for every dtype,
# so the templates below only choose the seq. `move(dst, src)` copies one item from `x` to
# `o`; `choose(dst, first, i, j)` takes it from `x` at `i` or from `y` at `j`.

template moving*(x, o: Buffer; body: untyped) =
  case x.dtype
  of dtBool:
    let xs = rowOf(x.b)
    let os = rowToWrite(o.b)
    let xlen {.inject.} = x.b.len
    let olen {.inject.} = o.b.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtInt8:
    let xs = rowOf(x.i8)
    let os = rowToWrite(o.i8)
    let xlen {.inject.} = x.i8.len
    let olen {.inject.} = o.i8.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtInt16:
    let xs = rowOf(x.i16)
    let os = rowToWrite(o.i16)
    let xlen {.inject.} = x.i16.len
    let olen {.inject.} = o.i16.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtInt32:
    let xs = rowOf(x.i32)
    let os = rowToWrite(o.i32)
    let xlen {.inject.} = x.i32.len
    let olen {.inject.} = o.i32.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtInt64:
    let xs = rowOf(x.i64)
    let os = rowToWrite(o.i64)
    let xlen {.inject.} = x.i64.len
    let olen {.inject.} = o.i64.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtUint8:
    let xs = rowOf(x.u8)
    let os = rowToWrite(o.u8)
    let xlen {.inject.} = x.u8.len
    let olen {.inject.} = o.u8.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtUint16:
    let xs = rowOf(x.u16)
    let os = rowToWrite(o.u16)
    let xlen {.inject.} = x.u16.len
    let olen {.inject.} = o.u16.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtUint32:
    let xs = rowOf(x.u32)
    let os = rowToWrite(o.u32)
    let xlen {.inject.} = x.u32.len
    let olen {.inject.} = o.u32.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtUint64:
    let xs = rowOf(x.u64)
    let os = rowToWrite(o.u64)
    let xlen {.inject.} = x.u64.len
    let olen {.inject.} = o.u64.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtFloat32:
    let xs = rowOf(x.f32)
    let os = rowToWrite(o.f32)
    let xlen {.inject.} = x.f32.len
    let olen {.inject.} = o.f32.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtFloat64:
    let xs = rowOf(x.f64)
    let os = rowToWrite(o.f64)
    let xlen {.inject.} = x.f64.len
    let olen {.inject.} = o.f64.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtComplex64, dtComplex128: discard
