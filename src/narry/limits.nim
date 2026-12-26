## What a program asks about a dtype and about the library: the limits of a dtype (`finfo`,
## `iinfo`), `canCast` and `resultType` with an array or a plain number standing for a dtype, and
## the standard's inspection functions, on `arrayNamespaceInfo()`.
import dtypes, values, scalars, complexnumbers, backend, functions, defaults
import compat/[failing, floattext]
include compat/canfail

# ---- Data types

type
  FloatInfo* = object
    ## The limits of a dtype of floats, as `finfo` gives them. `eps` is the distance from 1.0 to
    ## the next float; `smallestNormal` the smallest positive float with all its digits. `dtype`
    ## is the dtype they are about: for a complex one, the float of each of its two parts.
    dtype*: DType
    bits*: int
    eps*, max*, min*, smallestNormal*: float

  IntInfo* = object
    ## The limits of a dtype of integers, as `iinfo` gives them. `min` and `max` are scalars of
    ## the dtype, because no one type of Nim holds both ends of `int64` and of `uint64`: `toInt`
    ## takes the number out.
    dtype*: DType
    bits*: int
    max*, min*: Scalar

proc finfo*(dtype: DType): FloatInfo {.canFail.} =
  ## The limits of a dtype of floats: the standard's `finfo`. The dtype, or an array that has
  ## it. Fails for integers and bools, which `iinfo` is for.
  ##
  ## ```nim
  ## echo finfo(dtFloat64).eps, " ", finfo(dtFloat32).bits
  ## let x = asarray([0.5, 0.0], dtFloat32)
  ## echo finfo(x).eps == finfo(dtFloat32).eps, " ", fails(finfo(dtInt8))
  ## ```
  ## ```text
  ## 2.220446049250313e-16 32
  ## true true
  ## ```
  result = FloatInfo(dtype: dtFloat64, bits: 64, eps: 2.220446049250313e-16, max: 1.7976931348623157e308,
                     min: -1.7976931348623157e308, smallestNormal: 2.2250738585072014e-308)
  if dtype == dtFloat32 or dtype == dtComplex64:
    result = FloatInfo(dtype: dtFloat32, bits: 32, eps: 1.1920928955078125e-7, max: 3.4028234663852886e38,
                       min: -3.4028234663852886e38, smallestNormal: 1.1754943508222875e-38)
  elif dtype != dtFloat64 and dtype != dtComplex128:
    fail("finfo of " & name(dtype) & ": it is for floats, and iinfo for integers")

proc finfo*(x: Array): FloatInfo {.canFail.} =
  result = finfo(dtype(x))

proc iinfo*(dtype: DType): IntInfo {.canFail.} =
  ## The limits of a dtype of integers: the standard's `iinfo`. The dtype, or an array that has
  ## it. Fails for floats, which `finfo` is for, and for bools.
  ##
  ## ```nim
  ## echo iinfo(dtInt8).min, " ", iinfo(dtInt8).max, " ", iinfo(dtUint64).max
  ## echo toInt(iinfo(asarray([1, 2], dtUint8)).max) + 1, " ", fails(iinfo(dtFloat32))
  ## ```
  ## ```text
  ## -128 127 18446744073709551615
  ## 256 true
  ## ```
  if not isInteger(dtype): fail("iinfo of " & name(dtype) & ": it is for integers, and finfo for floats")
  let n = bits(dtype)
  var lo = Scalar(dtype: dtype, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64)
  var hi = lo
  if kind(dtype) == dkSigned:
    hi.i = (if n == 64: high(int64) else: (1'i64 shl (n - 1)) - 1'i64)
    lo.i = -hi.i - 1'i64
  else:
    hi.u = (if n == 64: high(uint64) else: (1'u64 shl n) - 1'u64)
  result = IntInfo(dtype: dtype, bits: n, max: hi, min: lo)

proc iinfo*(x: Array): IntInfo {.canFail.} =
  result = iinfo(dtype(x))

proc `$`*(info: FloatInfo): string =
  ## The limits as text, on one line.
  ##
  ## ```nim
  ## echo finfo(dtFloat64)
  ## ```
  ## ```text
  ## float64: 64 bits, eps 2.220446049250313e-16, max 1.7976931348623157e+308, smallest normal 2.2250738585072014e-308
  ## ```
  result = name(info.dtype) & ": " & $info.bits & " bits, eps " & floatText(info.eps) & ", max " &
           floatText(info.max) & ", smallest normal " & floatText(info.smallestNormal)

proc `$`*(info: IntInfo): string =
  ## The limits as text, on one line.
  ##
  ## ```nim
  ## echo iinfo(dtInt16)
  ## ```
  ## ```text
  ## int16: 16 bits, from -32768 to 32767
  ## ```
  result = name(info.dtype) & ": " & $info.bits & " bits, from " & $info.min & " to " & $info.max

proc canCast*(source: Array; to: DType): bool =
  ## `canCast`, with an array standing for its dtype. Its numbers are not looked at.
  ##
  ## ```nim
  ## echo canCast(asarray([1, 2]), dtInt8), " ", canCast(asarray([1, 2]), dtFloat64)
  ## ```
  ## ```text
  ## false true
  ## ```
  result = canCast(dtype(source), to)

proc resultType*(a, b: Array): DType {.canFail.} =
  ## `resultType`, with an array standing for its dtype, or a plain number, which has a kind
  ## and no dtype of its own: beside a dtype that can hold its kind it takes that dtype, as in
  ## `a + 1`. More than two arrays go in a list; with several dtypes and a number, the number
  ## comes last: `resultType(resultType([a, b, c]), 1.5)`.
  ##
  ## ```nim
  ## let a = asarray([1, 2], dtInt8)
  ## let x = asarray([0.5], dtFloat32)
  ## echo resultType(a, x), " ", resultType(a, dtInt16), " ", resultType([a, a, x])
  ## echo resultType(a, 1), " ", resultType(a, 1.5), " ", resultType(x, 1.5), " ", resultType(dtBool, 1)
  ## ```
  ## ```text
  ## dtFloat32 dtInt16 dtFloat32
  ## dtInt8 dtFloat64 dtFloat32 dtInt64
  ## ```
  result = fitted(resultType(dtype(a), dtype(b)), a.backend)

proc resultType*(a: Array; b: DType): DType {.canFail.} =
  result = fitted(resultType(dtype(a), b), a.backend)

proc resultType*(a: DType; b: Array): DType {.canFail.} =
  result = fitted(resultType(a, dtype(b)), b.backend)

proc resultType*(arrays: openArray[Array]): DType {.canFail.} =
  var dtypes: seq[DType] = @[]
  for a in arrays: dtypes.add dtype(a)
  result = resultType(dtypes)
  if arrays.len > 0: result = fitted(result, arrays[0].backend)

proc resultType*(a: DType; number: float): DType =
  result = (if kind(a) == dkFloat or kind(a) == dkComplex: a else: dtFloat64)

proc resultType*(a: DType; number: Complex[float]): DType =
  result = (if isComplex(a): a else: complexDType(a))

proc resultType*(a: DType; number: int): DType =
  result = (if a == dtBool: dtInt64 else: a)

proc resultType*(a: DType; number: bool): DType =
  result = a

proc resultType*(a: Array; number: float): DType =
  result = fitted(resultType(dtype(a), number), a.backend)

proc resultType*(a: Array; number: Complex[float]): DType =
  result = fitted(resultType(dtype(a), number), a.backend)

proc resultType*(a: Array; number: int): DType =
  result = fitted(resultType(dtype(a), number), a.backend)

proc resultType*(a: Array; number: bool): DType =
  result = dtype(a)

# ---- Inspection

type
  NamespaceInfo* = object
    ## What the library says of itself: the standard's inspection functions are called on it.
    ## `arrayNamespaceInfo()` gives one. It holds nothing.

  NamespaceCapabilities* = object
    ## What of the standard's optional behaviour the library has. (What a backend can do is
    ## another matter: `has(backend, capability)`.)
    booleanIndexing*: bool
      ## Whether an array of bools can be an index. It can on every backend, though one that records has to
      ## run for it, and `a[mask] = 0` is asked of the backend: `has(backend, capMasked)`.
    dataDependentShapes*: bool
      ## Whether there are functions whose answer's shape depends on the numbers, such as
      ## `nonzero` and `uniqueValues`.
    maxDimensions*: int
      ## The most axes an array can have; -1 when there is no limit.

  DefaultDTypes* = object
    ## The dtypes an array gets when none is asked for, by kind; `indexing` is the one of arrays
    ## of positions, such as what `argsort` gives.
    realFloating*, complexFloating*, integral*, indexing*: DType

proc arrayNamespaceInfo*(): NamespaceInfo =
  ## What the library says of itself, for code that works with any array library: the
  ## standard's `__array_namespace_info__()`. `capabilities`, `defaultDevice`, `defaultDtypes`,
  ## `dtypes` and `devices` are called on it, as in Python.
  ##
  ## ```nim
  ## let info = arrayNamespaceInfo()
  ## echo info.defaultDevice, " ", info.defaultDtypes.realFloating, " ", info.dtypes("bool").len
  ## ```
  ## ```text
  ## bkCpu dtFloat64 1
  ## ```
  result = NamespaceInfo()

proc capabilities*(info: NamespaceInfo): NamespaceCapabilities =
  ## What of the standard's optional behaviour the library has: the standard's `capabilities`.
  ##
  ## ```nim
  ## let can = arrayNamespaceInfo().capabilities
  ## echo can.booleanIndexing, " ", can.dataDependentShapes, " ", can.maxDimensions
  ## ```
  ## ```text
  ## true true -1
  ## ```
  result = NamespaceCapabilities(booleanIndexing: true, dataDependentShapes: true, maxDimensions: -1)

proc defaultDevice*(info: NamespaceInfo): Backend =
  ## Where an array lives when no backend is named: the standard's `default_device`. The
  ## standard's device is narry's backend (decision 0015).
  ##
  ## ```nim
  ## echo arrayNamespaceInfo().defaultDevice
  ## ```
  ## ```text
  ## bkCpu
  ## ```
  result = defaultBackend

proc devices*(info: NamespaceInfo): seq[Backend] =
  ## Every backend the program was built with: the standard's `devices`.
  ##
  ## ```nim
  ## echo bkCpu in arrayNamespaceInfo().devices
  ## ```
  ## ```text
  ## true
  ## ```
  result = @[]
  for b in Backend: result.add b

proc defaultDtypes*(info: NamespaceInfo; device: Backend = defaultBackend): DefaultDTypes =
  ## The dtypes an array gets when none is asked for: the standard's `default_dtypes`. They are
  ## NumPy's on every backend that has them; one with no number of 64 bits, such as a GPU, has
  ## `float32`, `complex64` and `int32`.
  ##
  ## ```nim
  ## let d = arrayNamespaceInfo().defaultDtypes
  ## echo d.realFloating, " ", d.integral, " ", d.indexing
  ## ```
  ## ```text
  ## dtFloat64 dtInt64 dtInt64
  ## ```
  result = DefaultDTypes(realFloating: fitted(dtFloat64, device), complexFloating: fitted(dtComplex128, device),
                         integral: fitted(dtInt64, device), indexing: fitted(dtInt64, device))

proc dtypes*(info: NamespaceInfo; device: Backend = defaultBackend): seq[DType] =
  ## The dtypes an array can hold on a backend: the standard's `dtypes`. All of them, or those of a kind or of
  ## several, named as for `isdtype`. (Python gives a dictionary by name; `name(d)` is the name.)
  ##
  ## ```nim
  ## let info = arrayNamespaceInfo()
  ## echo info.dtypes.len, " ", info.dtypes("real floating"), " ", info.dtypes(["bool", "signed integer"]).len
  ## ```
  ## ```text
  ## 13 @[dtFloat32, dtFloat64] 5
  ## ```
  result = @[]
  for d in DType:
    if held(d, device): result.add d

proc dtypes*(info: NamespaceInfo; kinds: openArray[string]; device: Backend = defaultBackend): seq[DType] {.canFail.} =
  result = @[]
  for d in dtypes(info, device):
    if isdtype(d, kinds): result.add d

proc dtypes*(info: NamespaceInfo; kind: string; device: Backend = defaultBackend): seq[DType] {.canFail.} =
  result = dtypes(info, [kind], device)
