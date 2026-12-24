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

proc isComplex*(d: DType): bool =
  ## Whether the dtype is `complex64` or `complex128`.
  ##
  ## ```nim
  ## echo isComplex(dtComplex64), " ", isComplex(dtFloat64)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = kind(d) == dkComplex

proc realDType*(d: DType): DType =
  ## The dtype of the two parts of a complex dtype; any other dtype as it is.
  ##
  ## ```nim
  ## echo realDType(dtComplex64), " ", realDType(dtComplex128), " ", realDType(dtInt8)
  ## ```
  ## ```text
  ## dtFloat32 dtFloat64 dtInt8
  ## ```
  if d == dtComplex64: result = dtFloat32
  elif d == dtComplex128: result = dtFloat64
  else: result = d

proc complexDType*(d: DType): DType =
  ## The complex dtype whose parts are `d`: `complex64` for `float32`, `complex128` for `float64`
  ## and for the others.
  ##
  ## ```nim
  ## echo complexDType(dtFloat32), " ", complexDType(dtFloat64)
  ## ```
  ## ```text
  ## dtComplex64 dtComplex128
  ## ```
  if d == dtFloat32 or d == dtComplex64: result = dtComplex64
  else: result = dtComplex128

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

proc promote*(dtypes: openArray[DType]; ok: var bool): DType =
  ## What arrays of these dtypes become when they meet: a list of one or more, or two. `ok` is
  ## false for the one refusal: `uint64` with a signed integer, which no integer type holds
  ## (decision 0012), unless a float is there too. It is `resultType` for code that wants to ask
  ## before it fails.
  ##
  ## The order of the list does not matter, and the answer may differ from taking them two at a
  ## time: `int8` and `uint16` make `int32`, which with a `float32` makes `float64`, where the
  ## three together make `float32`, as in NumPy.
  ##
  ## ```nim
  ## var ok = false
  ## echo promote(dtUint8, dtInt8, ok), " ", ok
  ## echo promote([dtInt8, dtUint16, dtFloat32], ok), " ", promote(promote(dtInt8, dtUint16, ok), dtFloat32, ok)
  ## discard promote(dtUint64, dtInt8, ok)
  ## echo ok
  ## ```
  ## ```text
  ## dtInt16 true
  ## dtFloat32 dtFloat64
  ## false
  ## ```
  # a float or a complex dtype decides alone, with the bits every other one asks for
  var complex = false
  var inexact = false
  var width = 32                  # the bits of a float that holds them all
  var signed = 0                  # the widest signed integer, unsigned integer
  var unsigned = 0
  for d in dtypes:
    width = max(width, floatBitsFor(d))
    case kind(d)
    of dkBool: discard
    of dkSigned: signed = max(signed, bits(d))
    of dkUnsigned: unsigned = max(unsigned, bits(d))
    of dkFloat: inexact = true
    of dkComplex: complex = true
  ok = true
  if complex: result = (if width == 32: dtComplex64 else: dtComplex128)
  elif inexact: result = (if width == 32: dtFloat32 else: dtFloat64)
  elif signed > 0 and unsigned > 0:
    # a signed integer with an unsigned one: the signed type that holds both
    if unsigned == 64:
      ok = false
      result = dtUint64
    else: result = signedOf(max(signed, 2 * unsigned))
  elif signed > 0: result = signedOf(signed)
  elif unsigned > 0: result = unsignedOf(unsigned)
  else: result = dtBool

proc promote*(a, b: DType; ok: var bool): DType =
  result = promote([a, b], ok)

proc resultType*(a, b: DType): DType {.canFail.} =
  ## The dtype that holds two others, which is the one an operation on them answers with: the
  ## standard's `result_type`. Several dtypes go in a list; an array or a plain number can stand
  ## for a dtype (`limits.nim`). Fails for `uint64` with a signed integer:
  ## write the conversion out (`astype`) to say which one is meant. NumPy answers `float64`
  ## there; everywhere else the answer is NumPy's.
  ##
  ## ```nim
  ## echo resultType(dtInt8, dtInt32)
  ## echo resultType(dtInt32, dtFloat32)
  ## echo resultType([dtInt8, dtUint16, dtFloat32])
  ## ```
  ## ```text
  ## dtInt32
  ## dtFloat64
  ## dtFloat32
  ## ```
  var ok = false
  result = promote(a, b, ok)
  if not ok:
    fail("no dtype holds both " & name(a) & " and " & name(b) &
         ": convert one of them with astype (NumPy would answer float64)")

proc resultType*(dtypes: openArray[DType]): DType {.canFail.} =
  if dtypes.len == 0: fail("resultType of no dtype")
  var ok = false
  result = promote(dtypes, ok)
  if not ok:
    var list = ""
    for d in dtypes:
      if list.len > 0: list.add ", "
      list.add name(d)
    fail("no dtype holds all of " & list &
         ": convert one of them with astype (NumPy would answer float64)")

proc canCast*(source, to: DType): bool =
  ## Whether a dtype turns into another without losing anything, by the rules of promotion: the
  ## standard's `can_cast`. `to` has to be what the two make together. NumPy calls it a safe
  ## cast, and it has one exception that promotion has too: a 64-bit integer into a `float64`,
  ## which holds whole numbers exactly up to 2 to the 53. An array can stand for its dtype.
  ## `astype` does not ask: it converts anyway.
  ##
  ## ```nim
  ## echo canCast(dtInt8, dtInt16), " ", canCast(dtInt16, dtInt8), " ", canCast(dtInt32, dtFloat32)
  ## ```
  ## ```text
  ## true false false
  ## ```
  var ok = false
  let both = promote(source, to, ok)
  result = ok and both == to
