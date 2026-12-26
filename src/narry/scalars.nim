## A scalar: one number with its dtype, outside any backend. It is what reading one element of
## an array gives, and what is written into one. Where `Values` holds a whole array in seqs, a
## scalar holds no seq at all, so reading an element in a loop allocates nothing.
##
## The number is held wide, in the field of its family: `f` for a float dtype, `i` for a
## signed integer and for a bool (0 or 1), `u` for an unsigned integer. A complex number has its
## real part in `f` and its imaginary part in `im`.
import dtypes, ops, complexnumbers
import compat/[failing, floattext, handing]
include compat/canfail

type
  Scalar* = object
    ## One number and its dtype.
    dtype*: DType
    f*: float
    im*: float
    i*: int64
    u*: uint64

proc scalar*(x: float; dtype: DType = dtFloat64): Scalar =
  ## A scalar from a Nim number: a float (`float64` unless a dtype is given), an integer
  ## (`int64`), a bool or a complex number (`complex128`).
  ##
  ## ```nim
  ## echo scalar(1.5), " ", scalar(3), " ", scalar(true)
  ## echo scalar(7, dtUint8).dtype
  ## ```
  ## ```text
  ## 1.5 3 true
  ## dtUint8
  ## ```
  hand(result, Scalar(dtype: dtype, f: x, im: 0.0, i: 0'i64, u: 0'u64))

proc scalar*(x: int; dtype: DType = dtInt64): Scalar =
  hand(result, Scalar(dtype: dtype, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64))
  case kind(dtype)
  of dkUnsigned: result.u = uint64(x)
  of dkFloat, dkComplex: result.f = float(x)
  of dkBool: result.i = (if x != 0: 1'i64 else: 0'i64)
  of dkSigned: result.i = int64(x)

proc scalar*(x: bool): Scalar =
  hand(result, Scalar(dtype: dtBool, f: 0.0, im: 0.0, i: (if x: 1'i64 else: 0'i64), u: 0'u64))

proc scalar*(x: Complex[float]; dtype: DType = dtComplex128): Scalar =
  hand(result, Scalar(dtype: dtype, f: x.re, im: x.im, i: 0'i64, u: 0'u64))

proc toFloat*(s: Scalar): float {.canFail.} =
  ## The scalar as a Nim `float`. Fails for a complex number, which is two: `toComplex` reads it.
  ##
  ## ```nim
  ## echo toFloat(scalar(3)), " ", toFloat(scalar(true))
  ## ```
  ## ```text
  ## 3.0 1.0
  ## ```
  result = 0.0
  case kind(s.dtype)
  of dkFloat: result = s.f
  of dkBool, dkSigned: result = float(s.i)
  of dkUnsigned: result = float(s.u)
  of dkComplex: fail(castRefusal(s.dtype, dtFloat64))

proc toComplex*(s: Scalar): Complex[float] {.canFail.} =
  ## The scalar as a complex number, whatever its dtype.
  ##
  ## ```nim
  ## echo toComplex(scalar(1 + 2'j)), " ", toComplex(scalar(3))
  ## ```
  ## ```text
  ## 1.0+2.0j 3.0+0.0j
  ## ```
  if isComplex(s.dtype): result = complex(s.f, s.im)
  else: result = complex(toFloat(s), 0.0)

proc toInt*(s: Scalar): int {.canFail.} =
  ## The scalar as a Nim `int`. Fails for a float that is not a whole number, and for a number
  ## an `int` cannot hold.
  ##
  ## ```nim
  ## echo toInt(scalar(7, dtUint8)), " ", toInt(scalar(2.0)), " ", fails(toInt(scalar(2.5)))
  ## ```
  ## ```text
  ## 7 2 true
  ## ```
  result = 0
  case kind(s.dtype)
  of dkComplex: fail(castRefusal(s.dtype, dtInt64))
  of dkFloat:
    if s.f != s.f or s.f - s.f != 0.0 or s.f >= 9.0e15 or s.f <= -9.0e15:
      fail(floatText(s.f) & " is not a number an int holds")
    result = int(s.f)
    if float(result) != s.f: fail(floatText(s.f) & " is not a whole number")
  of dkBool, dkSigned:
    if s.i > int64(high(int)) or s.i < int64(low(int)): fail($s.i & " does not fit an int")
    result = int(s.i)
  of dkUnsigned:
    if s.u > uint64(high(int)): fail($s.u & " does not fit an int")
    result = int(s.u)

proc toBool*(s: Scalar): bool =
  ## Whether the scalar is true: a bool as it is, a number when it is not zero.
  ##
  ## ```nim
  ## echo toBool(scalar(true)), " ", toBool(scalar(0.0))
  ## ```
  ## ```text
  ## true false
  ## ```
  case kind(s.dtype)
  of dkFloat: result = s.f != 0.0
  of dkComplex: result = s.f != 0.0 or s.im != 0.0
  of dkBool, dkSigned: result = s.i != 0'i64
  of dkUnsigned: result = s.u != 0'u64

proc `$`*(s: Scalar): string =
  ## The scalar as text.
  ##
  ## ```nim
  ## echo scalar(2.5, dtFloat32)
  ## ```
  ## ```text
  ## 2.5
  ## ```
  case kind(s.dtype)
  of dkFloat: result = floatText(s.f)
  of dkBool: result = (if s.i != 0'i64: "true" else: "false")
  of dkSigned: result = $s.i
  of dkUnsigned: result = $s.u
  of dkComplex: result = $complex(s.f, s.im)

proc signedRange(bits: int; lo, hi: var int64) =
  hi = high(int64)
  lo = low(int64)
  if bits == 8:
    hi = 127'i64
    lo = -128'i64
  elif bits == 16:
    hi = 32767'i64
    lo = -32768'i64
  elif bits == 32:
    hi = 2147483647'i64
    lo = -2147483648'i64

proc unsignedMax(bits: int): uint64 =
  result = high(uint64)
  if bits == 8: result = 255'u64
  elif bits == 16: result = 65535'u64
  elif bits == 32: result = 4294967295'u64

proc fit*(s: Scalar; to: DType): Scalar {.canFail.} =
  ## The scalar as another dtype, for writing it into an array of that dtype: a Python number
  ## beside an array takes the array's dtype. Nothing is lost silently: a float into an
  ## integer array fails, and so does an integer the dtype cannot hold (as in NumPy 2).
  ##
  ## ```nim
  ## echo fit(scalar(3), dtFloat32).dtype, " ", fit(scalar(3), dtFloat32)
  ## echo fails(fit(scalar(2.5), dtInt64)), " ", fails(fit(scalar(300), dtUint8))
  ## ```
  ## ```text
  ## dtFloat32 3.0
  ## true true
  ## ```
  hand(result, Scalar(dtype: to, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64))
  if s.dtype == to:
    hand(result, Scalar(dtype: to, f: s.f, im: s.im, i: s.i, u: s.u))
    return
  let from0 = kind(s.dtype)
  let refused = castRefusal(s.dtype, to)
  if refused.len > 0: fail(refused)
  case kind(to)
  of dkFloat: result.f = toFloat(s)
  of dkBool: result.i = (if toBool(s): 1'i64 else: 0'i64)
  of dkSigned:
    var lo = 0'i64
    var hi = 0'i64
    signedRange(bits(to), lo, hi)
    if from0 == dkFloat: fail("a " & name(s.dtype) & " into an array of " & name(to))
    elif from0 == dkUnsigned:
      if s.u > uint64(hi): fail($s.u & " does not fit " & name(to))
      result.i = int64(s.u)
    else:
      if s.i > hi or s.i < lo: fail($s.i & " does not fit " & name(to))
      result.i = s.i
  of dkUnsigned:
    let hi = unsignedMax(bits(to))
    if from0 == dkFloat: fail("a " & name(s.dtype) & " into an array of " & name(to))
    elif from0 == dkUnsigned:
      if s.u > hi: fail($s.u & " does not fit " & name(to))
      result.u = s.u
    else:
      if s.i < 0'i64 or uint64(s.i) > hi: fail($s.i & " does not fit " & name(to))
      result.u = uint64(s.i)
  of dkComplex:
    if from0 == dkComplex:
      result.f = s.f
      result.im = s.im
    else: result.f = toFloat(s)
