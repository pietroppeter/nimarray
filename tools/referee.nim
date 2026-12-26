## The referee: reads NumPy's values (reference/values/, written by tools/reference.py) and
## says whether an answer is the same, to the bit or within a tolerance.
##
## It compiles on Nim, on Nimony and with `nim js` (decisions 0002 and 0008), so it uses only
## what the three share: no file is opened, no `cast`, no 64-bit trick. A float is rebuilt from
## the hexadecimal of its bits with arithmetic that is exact, and two floats are compared the
## same way. The page *The referee* (docs/devlog/the_referee.nim) explains each piece.
##
## It knows nothing of nimarray's arrays: a value here is a `RefArray`, a dtype, a shape and the
## elements in a flat seq. A test turns the arguments of a case into arrays, calls the library,
## turns the answer back, and asks `compare`.

from std/math import sqrt

type
  RefArray* = object
    ## An array as the files hold it. `f` has the elements of a float dtype (a float32 is held
    ## as the float64 of the same value, which is exact) and of a complex one (real, imaginary,
    ## real, ...); `i` those of a signed integer and of a bool (0 or 1); `u` of an unsigned one.
    dtype*: string
    shape*: seq[int]
    f*: seq[float]
    i*: seq[int64]
    u*: seq[uint64]

  RefArg* = object
    ## One argument of a call: an array, or a plain value. `kind` is "array", "int", "float",
    ## "complex" (its parts in `floatValue` and `imagValue`), "bool", "none", "ints" (a tuple of integers) or "str".
    name*: string
    kind*: string
    arr*: RefArray
    intValue*: int
    floatValue*: float
    imagValue*: float
    boolValue*: bool
    ints*: seq[int]
    str*: string

  RefCase* = object
    ## One call of a function and what NumPy returned. `tol` is how many units in the last
    ## place an answer may be away from `expected` (0: the same bits).
    function*: string
    label*: string
    ## For a complex number the distance that matters is the one between the two numbers, not
    ## between their parts, of which one can be small and wrong in every digit: `whole` is how
    ## many epsilons of the modulus of `expected` the two may be apart.
    ##
    ## A Fourier transform makes every number from the whole signal, so a rounding anywhere is felt
    ## everywhere, and a number near zero is wrong by as much as the largest: `signal` is how many epsilons of
    ## the largest number of `expected` each number may be away.
    tol*: int
    whole*: int
    signal*: int
    args*: seq[RefArg]
    expected*: RefArray
    ## A whole program, such as a fit, has several answers, each with a name: a case has these, or
    ## `expected`, never both (tools/fits.py writes them, `answer` reads one).
    answers*: seq[RefArg]

  RefFile* = object
    numpy*: string
    scipy*, scikitLearn*: string   ## empty in a file that holds NumPy's answers alone
    function*: string
    cases*: seq[RefCase]
    problems*: seq[string]   ## lines the reader did not understand

  Verdict* = object
    ## What `compare` found. `differing` counts the elements outside the tolerance, `maxUlp`
    ## is the largest distance seen among the float elements that are not the same bits
    ## (`farUlp` when it is too far to count), `messages` describes the first few problems.
    ok*: bool
    elements*: int
    differing*: int
    notSameBits*: int
    maxUlp*: float
    messages*: seq[string]

const
  farUlp* = 1.0e300   ## "too far to count": another exponent, a NaN, an infinity
  maxMessages = 3

# ---------------------------------------------------------------------------------------------
# floats, without looking at their bytes

proc scale2*(x: float; k: int): float =
  ## `x` times two to the `k`. Exact whenever the result can be written as a float, because a
  ## multiplication by a power of two only changes the exponent.
  result = x
  var n = k
  while n >= 60:
    result = result * 1152921504606846976.0   # 2^60
    n = n - 60
  while n > 0:
    result = result * 2.0
    n = n - 1
  while n <= -60:
    result = result / 1152921504606846976.0
    n = n + 60
  while n < 0:
    result = result / 2.0
    n = n + 1

proc infinity*(): float =
  result = 1.0e300
  result = result * result

proc notANumber*(): float =
  let inf = infinity()
  result = inf - inf

proc isNaN*(x: float): bool = x != x

proc isNegative*(x: float): bool =
  ## The sign bit, also of a zero: 1 / -0.0 is minus infinity.
  if x == 0.0: result = 1.0 / x < 0.0
  else: result = x < 0.0

proc sameBits*(a, b: float): bool =
  ## The same float: equal, a zero with the same sign, or both not a number. (A NaN has a sign
  ## and a payload too; the referee does not look at them.)
  if isNaN(a): result = isNaN(b)
  elif a == b:
    if a == 0.0: result = isNegative(a) == isNegative(b)
    else: result = true
  else: result = false

proc hexDigit(c: char): int =
  if c >= '0' and c <= '9': result = ord(c) - ord('0')
  elif c >= 'a' and c <= 'f': result = ord(c) - ord('a') + 10
  elif c >= 'A' and c <= 'F': result = ord(c) - ord('A') + 10
  else: result = -1

proc hexInt(s: string; first, last: int): int =
  ## The digits `first..last` as an integer; at most six digits, so it fits 32 bits (an `int`
  ## in JavaScript). -1 when a character is not a hexadecimal digit.
  result = 0
  var k = first
  while k <= last:
    let d = hexDigit(s[k])
    if d < 0: return -1
    result = result * 16 + d
    k = k + 1

proc hexFloat(s: string; first, last: int): float =
  ## The digits as a float: exact below 2^53.
  result = 0.0
  var k = first
  while k <= last:
    let d = hexDigit(s[k])
    if d < 0: return -1.0
    result = result * 16.0 + float(d)
    k = k + 1

proc floatFromParts(negative: bool; exponent: int; mantissa: float;
                    maxExponent, mantissaBits, bias: int): float =
  if exponent == maxExponent:
    if mantissa == 0.0: result = infinity()
    else: return notANumber()
  elif exponent == 0:
    result = scale2(mantissa, -(bias + mantissaBits - 1))             # subnormal, or zero
  else:
    result = scale2(scale2(1.0, mantissaBits) + mantissa, exponent - bias - mantissaBits)
  if negative: result = -result

proc float64FromHex*(s: string; ok: var bool): float =
  ## The float64 whose bits are the 16 hexadecimal digits of `s`: 1 bit of sign, 11 of
  ## exponent, 52 of mantissa.
  ok = false
  result = 0.0
  if s.len != 16: return
  let top = hexInt(s, 0, 2)                # sign and exponent: 12 bits
  let mantissa = hexFloat(s, 3, 15)        # 52 bits
  if top < 0 or mantissa < 0.0: return
  ok = true
  result = floatFromParts(top div 2048 == 1, top mod 2048, mantissa, 2047, 52, 1023)

proc float32FromHex*(s: string; ok: var bool): float =
  ## The float32 whose bits are the 8 digits of `s` (1 bit of sign, 8 of exponent, 23 of
  ## mantissa), as a float64 of the same value.
  ok = false
  result = 0.0
  if s.len != 8: return
  let top = hexInt(s, 0, 2)                # sign, exponent, and 3 bits of mantissa
  let rest = hexInt(s, 3, 7)               # 20 bits of mantissa
  if top < 0 or rest < 0: return
  ok = true
  let mantissa = float(top mod 8) * 1048576.0 + float(rest)
  result = floatFromParts(top div 2048 == 1, (top mod 2048) div 8, mantissa, 255, 23, 127)

type
  FloatParts* = object
    ## A float taken apart: the fields of its bits. `special` is 0 for a finite number, 1 for
    ## an infinity, 2 for a NaN.
    negative*: bool
    exponent*: int
    mantissa*: float
    special*: int

proc parts*(x: float; single: bool): FloatParts =
  ## The sign, exponent and mantissa that `x` has as a float64, or as a float32 when `single`
  ## (`x` must then be a float32's value). Found by arithmetic: scale the number until it is
  ## an integer of the right size.
  let mantissaBits = if single: 23 else: 52
  let bias = if single: 127 else: 1023
  result = FloatParts(negative: false, exponent: 0, mantissa: 0.0, special: 0)
  if isNaN(x):
    result.special = 2
    return
  result.negative = isNegative(x)
  var a = if x < 0.0: -x else: x
  if a == infinity():
    result.special = 1
    return
  if a < scale2(1.0, 1 - bias):                       # subnormal, or zero
    result.mantissa = scale2(a, bias + mantissaBits - 1)
    return
  let low = scale2(1.0, mantissaBits)
  let high = low * 2.0
  var k = 0
  while a < low:
    a = a * 2.0
    k = k - 1
  while a >= high:
    a = a / 2.0
    k = k + 1
  result.exponent = k + bias + mantissaBits
  result.mantissa = a - low

proc hexOfInt(v, digits: int): string =
  const hexChars = "0123456789abcdef"
  result = ""
  var k = 0
  while k < digits:
    result.add '0'
    k = k + 1
  var n = v
  k = digits - 1
  while k >= 0:
    result[k] = hexChars[n mod 16]
    n = n div 16
    k = k - 1

proc hexOfFloat*(x: float; single: bool): string =
  ## The hexadecimal of the bits of `x` as a float64 (or a float32): what the files hold.
  ## A NaN is written as the quiet NaN, whatever its sign and payload.
  let p = parts(x, single)
  if single:
    if p.special == 2: return "7fc00000"
    let e = if p.special == 1: 255 else: p.exponent
    let high = int(p.mantissa / 1048576.0)                      # the top 3 bits
    let low = int(p.mantissa - float(high) * 1048576.0)
    let sign = if p.negative: 2048 else: 0
    result = hexOfInt(sign + e * 8 + high, 3) & hexOfInt(low, 5)
  else:
    if p.special == 2: return "7ff8000000000000"
    let e = if p.special == 1: 2047 else: p.exponent
    let high = int(p.mantissa / 16777216.0)                     # the top 28 bits
    let low = int(p.mantissa - float(high) * 16777216.0)        # the other 24
    let sign = if p.negative: 2048 else: 0
    result = hexOfInt(sign + e, 3) & hexOfInt(high, 7) & hexOfInt(low, 6)

proc ulpDistance*(a, b: float; single: bool): float =
  ## How many floats apart `a` and `b` are (units in the last place), counting along the line
  ## of float64s, or of float32s when `single`. 0 for the same float and for the two zeros;
  ## `farUlp` when they are not within one exponent of each other, or one is a NaN or an
  ## infinity and the other is not the same.
  if sameBits(a, b): return 0.0
  let p = parts(a, single)
  let q = parts(b, single)
  if p.special != 0 or q.special != 0: return farUlp
  let perExponent = scale2(1.0, if single: 23 else: 52)
  if p.negative == q.negative:
    # a subnormal (exponent 0) and the smallest normals (exponent 1) are on the same grid
    let ea = if p.exponent == 0: 1 else: p.exponent
    let eb = if q.exponent == 0: 1 else: q.exponent
    if ea - eb > 1 or eb - ea > 1: return farUlp
    let ma = if p.exponent == 0: p.mantissa else: p.mantissa + perExponent
    let mb = if q.exponent == 0: q.mantissa else: q.mantissa + perExponent
    result = float(ea - eb) * perExponent + (ma - mb)
    if result < 0.0: result = -result
  else:
    if p.exponent > 1 or q.exponent > 1: return farUlp
    let ma = if p.exponent == 0: p.mantissa else: p.mantissa + perExponent
    let mb = if q.exponent == 0: q.mantissa else: q.mantissa + perExponent
    result = ma + mb

# ---------------------------------------------------------------------------------------------
# dtypes

proc isFloatDtype*(dtype: string): bool = dtype == "float64" or dtype == "float32"
proc isComplexDtype*(dtype: string): bool = dtype == "complex128" or dtype == "complex64"
proc isSingle*(dtype: string): bool = dtype == "float32" or dtype == "complex64"
proc isUnsignedDtype*(dtype: string): bool =
  dtype == "uint8" or dtype == "uint16" or dtype == "uint32" or dtype == "uint64"
proc isSignedDtype*(dtype: string): bool =
  dtype == "int8" or dtype == "int16" or dtype == "int32" or dtype == "int64"

proc size*(shape: seq[int]): int =
  result = 1
  for n in shape: result = result * n

proc len*(a: RefArray): int = size(a.shape)

proc floatArray*(dtype: string; shape: seq[int]; f: seq[float]): RefArray =
  RefArray(dtype: dtype, shape: shape, f: f, i: @[], u: @[])
proc intArray*(dtype: string; shape: seq[int]; i: seq[int64]): RefArray =
  RefArray(dtype: dtype, shape: shape, f: @[], i: i, u: @[])
proc uintArray*(dtype: string; shape: seq[int]; u: seq[uint64]): RefArray =
  RefArray(dtype: dtype, shape: shape, f: @[], i: @[], u: u)
proc boolArray*(shape: seq[int]; b: seq[bool]): RefArray =
  result = RefArray(dtype: "bool", shape: shape, f: @[], i: @[], u: @[])
  for v in b: result.i.add (if v: 1'i64 else: 0'i64)

# ---------------------------------------------------------------------------------------------
# reading the text

proc splitOn(s: string; sep: char): seq[string] =
  ## The pieces of `s` between `sep`s, empty pieces left out.
  result = @[]
  var piece = ""
  for c in s:
    if c == sep:
      if piece.len > 0: result.add piece
      piece = ""
    else:
      piece.add c
  if piece.len > 0: result.add piece

proc parseDecimal(s: string; ok: var bool): int =
  ok = s.len > 0
  result = 0
  var k = 0
  var negative = false
  if s.len > 0 and s[0] == '-':
    negative = true
    k = 1
    ok = s.len > 1
  while k < s.len:
    if s[k] < '0' or s[k] > '9':
      ok = false
      return
    result = result * 10 + (ord(s[k]) - ord('0'))
    k = k + 1
  if negative: result = -result

proc parseInt64(s: string; ok: var bool): int64 =
  ## Built on the negative side, so the smallest int64 fits.
  ok = s.len > 0
  result = 0'i64
  var k = 0
  var negative = false
  if s.len > 0 and s[0] == '-':
    negative = true
    k = 1
    ok = s.len > 1
  while k < s.len:
    if s[k] < '0' or s[k] > '9':
      ok = false
      return
    result = result * 10'i64 - int64(ord(s[k]) - ord('0'))
    k = k + 1
  if not negative: result = -result

proc parseUint64(s: string; ok: var bool): uint64 =
  ok = s.len > 0
  result = 0'u64
  for c in s:
    if c < '0' or c > '9':
      ok = false
      return
    result = result * 10'u64 + uint64(ord(c) - ord('0'))

proc parseShape(s: string; ok: var bool): seq[int] =
  result = @[]
  ok = true
  if s == "-": return
  for piece in splitOn(s, ','):
    var good = false
    result.add parseDecimal(piece, good)
    if not good: ok = false

proc parseArray(words: seq[string]; first: int; ok: var bool): RefArray =
  ## `dtype shape : elements...`, from `words[first]`.
  ok = false
  result = RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[])
  if words.len < first + 3 or words[first + 2] != ":": return
  result.dtype = words[first]
  var good = false
  result.shape = parseShape(words[first + 1], good)
  if not good: return
  let dtype = result.dtype
  var k = first + 3
  while k < words.len:
    good = false
    if dtype == "float64" or dtype == "complex128":
      result.f.add float64FromHex(words[k], good)
    elif dtype == "float32" or dtype == "complex64":
      result.f.add float32FromHex(words[k], good)
    elif dtype == "bool" or isSignedDtype(dtype):
      result.i.add parseInt64(words[k], good)
    elif isUnsignedDtype(dtype):
      result.u.add parseUint64(words[k], good)
    if not good: return
    k = k + 1
  let count = words.len - first - 3
  let wanted = if isComplexDtype(dtype): 2 * size(result.shape) else: size(result.shape)
  ok = count == wanted

proc emptyCase(function: string): RefCase =
  RefCase(function: function, label: "", tol: 0, whole: 0, signal: 0, args: @[],
          expected: RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[]), answers: @[])

proc emptyArg(name, kind: string): RefArg =
  RefArg(name: name, kind: kind, arr: RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[]),
         intValue: 0, floatValue: 0.0, imagValue: 0.0, boolValue: false, ints: @[], str: "")

proc parseReference*(text: string): RefFile =
  ## Reads the text of one file: NumPy's (reference/values/), or scikit-learn's and SciPy's
  ## (reference/scikit_learn/, reference/scipy/). A line it does not understand is a
  ## problem, never skipped in silence.
  result = RefFile(numpy: "", scipy: "", scikitLearn: "", function: "", cases: @[], problems: @[])
  var current = emptyCase("")
  var open = false
  var number = 0
  for line in splitOn(text, '\n'):
    number = number + 1
    let words = splitOn(line, ' ')
    if words.len == 0: continue
    let head = words[0]
    var good = words.len >= 2
    if head == "nimarray-reference":
      good = good and words[1] == "1"
    elif head == "numpy" and good:
      result.numpy = words[1]
    elif head == "scipy" and good:
      result.scipy = words[1]
    elif head == "scikit-learn" and good:
      result.scikitLearn = words[1]
    elif head == "function" and good:
      result.function = words[1]
    elif head == "case" and good:
      if open: result.problems.add "case " & current.label & " has no out line"
      current = emptyCase(result.function)
      current.label = words[1]
      open = true
    elif head == "tol" and good and open:
      current.tol = parseDecimal(words[1], good)
    elif head == "whole" and good and open:
      current.whole = parseDecimal(words[1], good)
    elif head == "signal" and good and open:
      current.signal = parseDecimal(words[1], good)
    elif head == "in" and open:
      var arg = emptyArg(if good: words[1] else: "", "array")
      arg.arr = parseArray(words, 2, good)
      current.args.add arg
    elif head == "arg" and open and words.len >= 3:
      var arg = emptyArg(words[1], words[2])
      good = true
      if arg.kind == "none": discard
      elif words.len < 4: good = false
      elif arg.kind == "int": arg.intValue = parseDecimal(words[3], good)
      elif arg.kind == "bool": arg.boolValue = words[3] == "1"
      elif arg.kind == "float": arg.floatValue = float64FromHex(words[3], good)
      elif arg.kind == "complex":
        arg.floatValue = float64FromHex(words[3], good)
        if good and words.len == 5: arg.imagValue = float64FromHex(words[4], good)
        else: good = false
      elif arg.kind == "ints": arg.ints = parseShape(words[3], good)
      elif arg.kind == "str": arg.str = words[3]
      else: good = false
      current.args.add arg
    elif head == "out" and open:
      current.expected = parseArray(words, 1, good)
      if current.answers.len > 0: good = false
      if good: result.cases.add current
      open = false
    elif head == "answer" and open:
      var arg = emptyArg(if good: words[1] else: "", "array")
      if words.len == 4 and words[2] == "str":
        arg.kind = "str"
        arg.str = words[3]
      else:
        arg.arr = parseArray(words, 2, good)
      current.answers.add arg
    elif line == "end" and open:
      good = current.answers.len > 0
      if good: result.cases.add current
      open = false
    else:
      good = false
    if not good:
      result.problems.add "line " & $number & " is not understood: " & head
  if open: result.problems.add "case " & current.label & " has no out line"

# ---------------------------------------------------------------------------------------------
# asking for an argument

proc findArg(c: RefCase; name: string): int =
  result = -1
  var k = 0
  while k < c.args.len:
    if c.args[k].name == name: return k
    k = k + 1

proc hasArg*(c: RefCase; name: string): bool = findArg(c, name) >= 0

proc arg*(c: RefCase; name: string): RefArg =
  ## The argument called `name`; one of kind "none" when the call did not give it.
  let k = findArg(c, name)
  if k >= 0: result = c.args[k]
  else: result = emptyArg(name, "none")

proc arrayArg*(c: RefCase; name: string): RefArray = arg(c, name).arr

proc answer*(c: RefCase; name: string): RefArray =
  ## The answer called `name`, of a case that has several; an array with no dtype when there is none.
  result = RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[])
  for a in c.answers:
    if a.name == name: result = a.arr

proc answerText*(c: RefCase; name: string): string =
  ## The answer called `name` when it is a word, such as why a fit stopped; empty when there is none.
  result = ""
  for a in c.answers:
    if a.name == name: result = a.str

# ---------------------------------------------------------------------------------------------
# the comparison

proc shapeText(shape: seq[int]): string =
  result = "("
  var k = 0
  while k < shape.len:
    if k > 0: result.add ", "
    result.add $shape[k]
    k = k + 1
  result.add ")"

proc ulpText(d: float): string =
  if d >= farUlp: result = "far apart"
  else: result = $int64(d) & " ulp apart"     # an `int` has 32 bits on JavaScript

proc nearAsNumbers*(gotRe, gotIm, wantRe, wantIm: float; single: bool; epsilons: int): bool =
  ## Whether a complex number is within `epsilons` epsilons of the modulus of the one wanted. An
  ## infinity or a NaN in a part is wanted as it is, and so is a zero that has only zeros
  ## beside it, with its sign: on a cut the sign says which side.
  if isNaN(wantRe) or isNaN(wantIm) or wantRe - wantRe != 0.0 or wantIm - wantIm != 0.0:
    let re = sameBits(gotRe, wantRe) or ulpDistance(gotRe, wantRe, single) <= float(epsilons)
    let im = sameBits(gotIm, wantIm) or ulpDistance(gotIm, wantIm, single) <= float(epsilons)
    return re and im
  let re = if wantRe < 0.0: -wantRe else: wantRe
  let im = if wantIm < 0.0: -wantIm else: wantIm
  let size = if re > im: re else: im
  if size == 0.0: return sameBits(gotRe, wantRe) and sameBits(gotIm, wantIm)
  if (wantRe == 0.0 and gotRe == 0.0 and not sameBits(gotRe, wantRe)) or
     (wantIm == 0.0 and gotIm == 0.0 and not sameBits(gotIm, wantIm)): return false
  # divided by the larger part first, so that no square overflows
  let x = gotRe / size - wantRe / size
  let y = gotIm / size - wantIm / size
  let allowed = float(epsilons) * scale2(1.0, if single: -23 else: -52)
  let modulus = (re / size) * (re / size) + (im / size) * (im / size)
  result = x * x + y * y <= allowed * allowed * modulus

proc largest*(a: RefArray): float =
  ## The largest size of a number of an array of floats: of a complex one, its modulus. A number that is
  ## not finite is passed over.
  result = 0.0
  let step = if isComplexDtype(a.dtype): 2 else: 1
  var k = 0
  while k + step <= a.f.len:
    let re = a.f[k]
    let im = if step == 2: a.f[k + 1] else: 0.0
    let size = sqrt(re * re + im * im)
    if size - size == 0.0 and size > result: result = size
    k = k + step

proc nearInSignal(got, want: RefArray; k: int; allowed: float): bool =
  ## Whether the number that holds the float `k` is within `allowed` of the one wanted. A number that is not
  ## finite is wanted as it is.
  let first = if isComplexDtype(want.dtype): k - k mod 2 else: k
  var far = 0.0
  var at = first
  while at < want.f.len and (at == first or (at == first + 1 and isComplexDtype(want.dtype))):
    if want.f[at] - want.f[at] != 0.0: return sameBits(got.f[k], want.f[k])
    let d = got.f[at] - want.f[at]
    far = far + d * d
    at = at + 1
  result = far <= allowed * allowed

proc compare*(c: RefCase; got: RefArray): Verdict =
  ## Is `got` what NumPy returned for this case? The dtype and the shape must be the same;
  ## the elements the same bits, or, for a float dtype of a case with a tolerance, within
  ## `tol` units in the last place; a complex number of a case with `whole` as `nearAsNumbers` says;
  ## a number of a case with `signal` within that many epsilons of the largest one wanted.
  result = Verdict(ok: true, elements: 0, differing: 0, notSameBits: 0, maxUlp: 0.0, messages: @[])
  let want = c.expected
  let where = c.function & " " & c.label
  if got.dtype != want.dtype:
    result.ok = false
    result.messages.add where & ": dtype " & got.dtype & ", NumPy's is " & want.dtype
    return
  if got.shape != want.shape:
    result.ok = false
    result.messages.add where & ": shape " & shapeText(got.shape) & ", NumPy's is " & shapeText(want.shape)
    return
  if got.f.len != want.f.len or got.i.len != want.i.len or got.u.len != want.u.len:
    result.ok = false
    result.messages.add where & ": the number of elements does not fit the shape"
    return
  let single = isSingle(want.dtype)
  let tolerance = float(c.tol)
  let allowed = if c.signal > 0: float(c.signal) * scale2(1.0, if single: -23 else: -52) * largest(want) else: 0.0
  result.elements = want.f.len + want.i.len + want.u.len
  var k = 0
  while k < want.f.len:
    if not sameBits(got.f[k], want.f[k]):
      result.notSameBits = result.notSameBits + 1
      let d = ulpDistance(got.f[k], want.f[k], single)
      if d > result.maxUlp: result.maxUlp = d
      var far = d > tolerance or c.tol == 0
      if far and c.whole > 0 and isComplexDtype(want.dtype):
        let first = k - k mod 2
        far = not nearAsNumbers(got.f[first], got.f[first + 1], want.f[first], want.f[first + 1], single, c.whole)
      if far and c.signal > 0: far = not nearInSignal(got, want, k, allowed)
      if far:
        result.differing = result.differing + 1
        if result.messages.len < maxMessages:
          result.messages.add where & " [" & $k & "]: " & hexOfFloat(got.f[k], single) &
            ", NumPy's is " & hexOfFloat(want.f[k], single) & " (" & ulpText(d) & ")"
    k = k + 1
  k = 0
  while k < want.i.len:
    if got.i[k] != want.i[k]:
      result.differing = result.differing + 1
      if result.messages.len < maxMessages:
        result.messages.add where & " [" & $k & "]: " & $got.i[k] & ", NumPy's is " & $want.i[k]
    k = k + 1
  k = 0
  while k < want.u.len:
    if got.u[k] != want.u[k]:
      result.differing = result.differing + 1
      if result.messages.len < maxMessages:
        result.messages.add where & " [" & $k & "]: " & $got.u[k] & ", NumPy's is " & $want.u[k]
    k = k + 1
  if result.differing > 0:
    result.ok = false
    if result.differing > result.messages.len:
      result.messages.add where & ": " & $result.differing & " of " & $result.elements & " elements differ"

proc apart*(got, want: RefArray): float =
  ## How far two answers of an optimiser are from each other: the largest difference between their
  ## numbers, over the largest number of `want`. An optimiser gives all its numbers together, so
  ## they are measured together: a coefficient near zero is not asked for more digits than its
  ## neighbours. `farUlp` when a dtype or a shape is another, or a number is not finite.
  if got.dtype != want.dtype or got.shape != want.shape or not isFloatDtype(want.dtype) or
     got.f.len != want.f.len: return farUlp
  result = 0.0
  var top = 0.0
  var k = 0
  while k < want.f.len:
    let d = got.f[k] - want.f[k]
    if d - d != 0.0: return farUlp
    if d > result: result = d
    if -d > result: result = -d
    if want.f[k] > top: top = want.f[k]
    if -want.f[k] > top: top = -want.f[k]
    k = k + 1
  if top > 0.0: result = result / top
