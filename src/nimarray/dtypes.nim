## The dtypes: what an array holds, as a value (decision 0011), and what two of them become
## when they meet (decision 0012).
##
## The list is the standard's. The promotion is the standard's table where it has one, NumPy's
## answer where the standard is silent (an integer with a float, a bool with a number), and a
## refusal for `uint64` with a signed integer, where NumPy answers `float64`. The referee
## checks every pair against NumPy (`reference/values/result_type_values.nim`).
import compat/failing
include compat/canfail

type
  DType* = enum
    ## What an array holds: the dtypes of the standard. A value, read when the program runs.
    dtBool, dtInt8, dtInt16, dtInt32, dtInt64, dtUint8, dtUint16, dtUint32, dtUint64,
    dtFloat32, dtFloat64, dtComplex64, dtComplex128

  DKind* = enum
    ## The families of dtypes. An integer is signed or unsigned.
    dkBool, dkSigned, dkUnsigned, dkFloat, dkComplex

proc name*(d: DType): string =
  ## The standard's name of the dtype.
  ##
  ## ```nim
  ## echo name(dtFloat32)
  ## ```
  ## ```text
  ## float32
  ## ```
  case d
  of dtBool: result = "bool"
  of dtInt8: result = "int8"
  of dtInt16: result = "int16"
  of dtInt32: result = "int32"
  of dtInt64: result = "int64"
  of dtUint8: result = "uint8"
  of dtUint16: result = "uint16"
  of dtUint32: result = "uint32"
  of dtUint64: result = "uint64"
  of dtFloat32: result = "float32"
  of dtFloat64: result = "float64"
  of dtComplex64: result = "complex64"
  of dtComplex128: result = "complex128"

proc dtypeNamed*(s: string; ok: var bool): DType =
  ## The dtype with the standard's name `s`. `ok` is false when there is none.
  ##
  ## ```nim
  ## var ok = false
  ## echo dtypeNamed("int16", ok), " ", ok
  ## discard dtypeNamed("float16", ok)
  ## echo ok
  ## ```
  ## ```text
  ## dtInt16 true
  ## false
  ## ```
  result = dtBool
  ok = false
  for d in DType:
    if name(d) == s:
      result = d
      ok = true

proc kind*(d: DType): DKind =
  ## The family of the dtype.
  ##
  ## ```nim
  ## echo kind(dtUint8), " ", kind(dtFloat64)
  ## ```
  ## ```text
  ## dkUnsigned dkFloat
  ## ```
  case d
  of dtBool: result = dkBool
  of dtInt8, dtInt16, dtInt32, dtInt64: result = dkSigned
  of dtUint8, dtUint16, dtUint32, dtUint64: result = dkUnsigned
  of dtFloat32, dtFloat64: result = dkFloat
  of dtComplex64, dtComplex128: result = dkComplex

proc bits*(d: DType): int =
  ## The size of one element, in bits. A complex number is two floats.
  ##
  ## ```nim
  ## echo bits(dtInt16), " ", bits(dtComplex128)
  ## ```
  ## ```text
  ## 16 128
  ## ```
  case d
  of dtBool, dtInt8, dtUint8: result = 8
  of dtInt16, dtUint16: result = 16
  of dtInt32, dtUint32, dtFloat32: result = 32
  of dtInt64, dtUint64, dtFloat64, dtComplex64: result = 64
  of dtComplex128: result = 128

proc isInteger*(d: DType): bool =
  ## Whether the dtype is an integer, signed or unsigned.
  ##
  ## ```nim
  ## echo isInteger(dtUint8), " ", isInteger(dtBool)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = kind(d) == dkSigned or kind(d) == dkUnsigned

proc isNumeric*(d: DType): bool =
  ## Whether the dtype is a number: every dtype but bool.
  ##
  ## ```nim
  ## echo isNumeric(dtComplex64), " ", isNumeric(dtBool)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = kind(d) != dkBool

proc isRealFloat*(d: DType): bool =
  ## Whether the dtype is `float32` or `float64`.
  ##
  ## ```nim
  ## echo isRealFloat(dtFloat32), " ", isRealFloat(dtComplex64)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = kind(d) == dkFloat

proc signedOf(bits: int): DType =
  if bits <= 8: result = dtInt8
  elif bits <= 16: result = dtInt16
  elif bits <= 32: result = dtInt32
  else: result = dtInt64

proc unsignedOf(bits: int): DType =
  if bits <= 8: result = dtUint8
  elif bits <= 16: result = dtUint16
  elif bits <= 32: result = dtUint32
  else: result = dtUint64

proc floatBitsFor(d: DType): int =
  ## The bits of the float that holds `d`: its own for a float, half for a complex (the float
  ## of each part), and NumPy's answer for an integer: 32 for an integer of 8 or 16 bits, which
  ## a float32 holds exactly, 64 for a larger one.
  case kind(d)
  of dkBool: result = 32
  of dkSigned, dkUnsigned: result = (if bits(d) <= 16: 32 else: 64)
  of dkFloat: result = bits(d)
  of dkComplex: result = bits(d) div 2

proc promote*(a, b: DType; ok: var bool): DType =
  ## What an array of `a` and an array of `b` become. `ok` is false for the one refusal:
  ## `uint64` with a signed integer, which no integer type holds (decision 0012). It is
  ## `resultType` for code that wants to ask before it fails.
  ##
  ## ```nim
  ## var ok = false
  ## echo promote(dtUint8, dtInt8, ok), " ", ok
  ## discard promote(dtUint64, dtInt8, ok)
  ## echo ok
  ## ```
  ## ```text
  ## dtInt16 true
  ## false
  ## ```
  ok = true
  result = a
  let ka = kind(a)
  let kb = kind(b)
  if a == b: result = a
  elif ka == dkBool: result = b
  elif kb == dkBool: result = a
  elif ka == dkComplex or kb == dkComplex:
    let w = max(floatBitsFor(a), floatBitsFor(b))
    result = (if w == 32: dtComplex64 else: dtComplex128)
  elif ka == dkFloat or kb == dkFloat:
    let w = max(floatBitsFor(a), floatBitsFor(b))
    result = (if w == 32: dtFloat32 else: dtFloat64)
  elif ka == kb:
    if ka == dkSigned: result = signedOf(max(bits(a), bits(b)))
    else: result = unsignedOf(max(bits(a), bits(b)))
  else:
    # a signed integer with an unsigned one: the signed type that holds both
    let s = (if ka == dkSigned: bits(a) else: bits(b))
    let u = (if ka == dkUnsigned: bits(a) else: bits(b))
    if u == 64: ok = false
    else: result = signedOf(max(s, 2 * u))

proc resultType*(a, b: DType): DType {.canFail.} =
  ## The standard's `result_type` for two dtypes. Fails for `uint64` with a signed integer:
  ## write the conversion out (`astype`) to say which one is meant. NumPy answers `float64`
  ## there; everywhere else the answer is NumPy's.
  ##
  ## ```nim
  ## echo resultType(dtInt8, dtInt32)
  ## echo resultType(dtInt32, dtFloat32)
  ## ```
  ## ```text
  ## dtInt32
  ## dtFloat64
  ## ```
  var ok = false
  result = promote(a, b, ok)
  if not ok:
    fail("no dtype holds both " & name(a) & " and " & name(b) &
         ": convert one of them with astype (NumPy would answer float64)")
