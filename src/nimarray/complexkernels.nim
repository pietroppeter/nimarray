## port-part-of: numpy/_core/src/npymath/npy_math_complex.c.src
## Internal: the kernels of complex numbers, with NumPy's answers: each operation on one or two
## numbers at a time, a number being two floats (decision 0052).
##
## The functions follow NumPy's `npy_math_complex.c.src`, which has most of them from the
## library msun of FreeBSD, by David Schultz and Stephen Montgomery-Smith; the quotient, the
## reciprocal and the sign follow `numpy/_core/src/umath/loops.c.src`, `expm1`, `log1p`, `log2` and
## `log10` its `funcs.inc.src`, and the sum its `loops_utils.h.src` (see NOTICE at the root).
##
## Two ways to compute a `complex64`:
## - what NumPy's processors agree on to the bit (the arithmetic, small whole powers, the sum) is
##   computed as C does with `float`: every single operation rounded, `narrow` asks for it;
## - the functions that go through an `exp` or an `atan2` are computed once, with 64 bits, and
##   rounded at the end. It is nearer to the true value than NumPy's own answer, which moves with
##   the C library, and it needs one set of thresholds.
import std/[math, complex]
import ops
import compat/[single, maths, contraction]

type
  Number* = Complex[float]
    ## Two floats, `re` and `im`.

const
  infinity = Inf
  notANumber = NaN
  LogOf2 = 0.6931471805599453
  Log10OfE = 0.4342944819032518
  Log2OfE = 1.4426950408889634
  HalfPi = 1.5707963267948966
  Epsilon = 2.220446049250313e-16
  RecipEpsilon = 4503599627370496.0        # 1 / Epsilon
  Largest = 1.7976931348623157e+308
  SmallestNormal = 2.2250738585072014e-308
  ScaledExpLower = 709.78271289338397      # exp overflows above this. NumPy's source has 710.4758...,
                                           # which leaves a gap; its wheels use the C library's cexp
  ScaledExpUpper = 1454.9159319953251      # and exp(x) times the smallest number above this

proc number*(re, im: float): Number {.inline.} = Number(re: re, im: im)

proc fabs(x: float): float {.inline.} = (if x < 0.0: -x elif x == 0.0: 0.0 else: x)
proc isNan(x: float): bool {.inline.} = x != x
proc isFinite(x: float): bool {.inline.} = x - x == 0.0
proc isInf(x: float): bool {.inline.} = x == infinity or x == -infinity
proc minus(x: float): bool {.inline.} =
  ## The sign bit, also of a zero. A NaN counts as positive.
  if x == 0.0: result = 1.0 / x < 0.0
  else: result = x < 0.0
proc signed(size, sign: float): float {.inline.} =
  ## C's `copysign`.
  result = (if minus(size) == minus(sign): size else: -size)

template rounded(x: float; narrow: bool): float =
  ## `x`, rounded to a float32 when the kernel is asked to be `narrow`.
  (if narrow: toSingle(x) else: x)

# ---- Arithmetic, to the bit

proc plus*(a, b: float; narrow: bool): float {.inline.} =
  ## The sum of two parts, rounded as the array's dtype is.
  result = rounded(a + b, narrow)

proc productRe*(ar, ai, br, bi: float; narrow: bool): float {.inline.} =
  ## The real part of a product, from the four parts. The loops over arrays use this and `productIm`
  ## rather than `product`: on JavaScript every `Number` is an object made and thrown away, which is
  ## most of the time of a loop this short.
  result = rounded(rounded(ar * br, narrow) - rounded(ai * bi, narrow), narrow)

proc productIm*(ar, ai, br, bi: float; narrow: bool): float {.inline.} =
  ## The imaginary part.
  result = rounded(rounded(ar * bi, narrow) + rounded(ai * br, narrow), narrow)

proc product*(a, b: Number; narrow: bool): Number {.inline.} =
  ## The textbook product, which is also what `square` computes. Each of the four products is rounded by itself.
  result = Number(re: productRe(a.re, a.im, b.re, b.im, narrow), im: productIm(a.re, a.im, b.re, b.im, narrow))

proc quotient*(a, b: Number; narrow: bool): Number {.inline.} =
  ## NumPy's quotient: both sides are divided by the larger part of `b`, so that no square is
  ## taken, which would be infinite from 1e155 on (Robert L. Smith, 1962).
  let br = fabs(b.re)
  let bi = fabs(b.im)
  if br >= bi:
    if br == 0.0 and bi == 0.0:                # by zero: an infinity or a NaN in each part
      result = Number(re: rounded(a.re / br, narrow), im: rounded(a.im / bi, narrow))
    else:
      let ratio = rounded(b.im / b.re, narrow)
      let scale = rounded(1.0 / rounded(b.re + rounded(b.im * ratio, narrow), narrow), narrow)
      result = Number(re: rounded(rounded(a.re + rounded(a.im * ratio, narrow), narrow) * scale, narrow),
                      im: rounded(rounded(a.im - rounded(a.re * ratio, narrow), narrow) * scale, narrow))
  else:
    let ratio = rounded(b.re / b.im, narrow)
    let scale = rounded(1.0 / rounded(b.im + rounded(b.re * ratio, narrow), narrow), narrow)
    result = Number(re: rounded(rounded(rounded(a.re * ratio, narrow) + a.im, narrow) * scale, narrow),
                    im: rounded(rounded(rounded(a.im * ratio, narrow) - a.re, narrow) * scale, narrow))

proc reciprocal*(a: Number; narrow: bool): Number {.inline.} =
  ## 1 / a, with a division for each part where the quotient has a product.
  if fabs(a.im) <= fabs(a.re):
    let ratio = rounded(a.im / a.re, narrow)
    let size = rounded(a.re + rounded(a.im * ratio, narrow), narrow)
    result = Number(re: rounded(1.0 / size, narrow), im: rounded(-ratio / size, narrow))
  else:
    let ratio = rounded(a.re / a.im, narrow)
    let size = rounded(rounded(a.re * ratio, narrow) + a.im, narrow)
    result = Number(re: rounded(ratio / size, narrow), im: rounded(-1.0 / size, narrow))

proc direction*(a: Number; narrow: bool): Number =
  ## The standard's `sign`: the number divided by its modulus, on the circle of radius 1.
  let size = rounded(hypot(a.re, a.im), narrow)
  if isNan(size): result = Number(re: notANumber, im: notANumber)
  elif isInf(size):
    if isInf(a.re):
      if isInf(a.im): result = Number(re: notANumber, im: notANumber)
      else: result = Number(re: (if a.re > 0.0: 1.0 else: -1.0), im: 0.0)
    else: result = Number(re: 0.0, im: (if a.im > 0.0: 1.0 else: -1.0))
  elif size == 0.0: result = Number(re: 0.0, im: 0.0)
  else: result = Number(re: rounded(a.re / size, narrow), im: rounded(a.im / size, narrow))

# ---- Exponentials and logarithms

proc scaledExp(x, y: float; halved: bool): Number =
  ## exp(x + iy), or half of it, for an `x` whose exponential is too large but whose answer may
  ## not be: computed 2 to the 1799 times smaller, then multiplied back in two steps.
  const
    k = 1799.0
    half1 = 8.452712498170644e+270           # 2 to the 900
    half2 = 4.226356249085322e+270           # 2 to the 899
    half3 = 2.113178124542661e+270           # 2 to the 898
  let size = exp(x - k * LogOf2)
  let last = (if halved: half3 else: half2)
  result = Number(re: size * cos(y) * half1 * last, im: size * sin(y) * half1 * last)

proc expOf(z: Number): Number =
  let (r, i) = (z.re, z.im)
  if isFinite(r):
    if r >= ScaledExpLower and r <= ScaledExpUpper: result = scaledExp(r, i, false)
    elif isFinite(i):
      let x = exp(r)
      result = Number(re: x * cos(i), im: x * sin(i))
    else: result = Number(re: notANumber, im: notANumber)
  elif isNan(r):
    if i == 0.0: result = z
    else: result = Number(re: r, im: notANumber)
  elif r > 0.0:
    if i == 0.0: result = z
    elif isFinite(i): result = Number(re: r * cos(i), im: r * sin(i))
    else: result = Number(re: r, im: notANumber)
  elif isFinite(i): result = Number(re: 0.0 * cos(i), im: 0.0 * sin(i))
  else: result = Number(re: 0.0, im: 0.0)

proc logOf(z: Number): Number =
  let ax = fabs(z.re)
  let ay = fabs(z.im)
  var size = 0.0
  if ax > Largest / 4.0 or ay > Largest / 4.0:
    size = ln(hypot(ax / 2.0, ay / 2.0)) + LogOf2
  elif ax < SmallestNormal and ay < SmallestNormal:
    if ax > 0.0 or ay > 0.0:                   # the modulus would have few digits: 2 to the 53 larger
      size = ln(hypot(ax * 9007199254740992.0, ay * 9007199254740992.0)) - 53.0 * LogOf2
    else: size = -infinity
  else:
    let h = hypot(ax, ay)
    if h >= 0.71 and h <= 1.73:                # near 1 the logarithm is near 0: not through `h`
      let most = (if ax > ay: ax else: ay)
      let least = (if ax > ay: ay else: ax)
      size = log1p((most - 1.0) * (most + 1.0) + least * least) / 2.0
    else: size = ln(h)
  result = Number(re: size, im: arctan2(z.im, z.re))

proc expm1Of(z: Number; narrow: bool): Number =
  let a = rounded(sin(rounded(z.im / 2.0, narrow)), narrow)
  let wave = rounded(rounded(expm1(z.re), narrow) * rounded(cos(z.im), narrow), narrow)
  result = Number(re: rounded(wave - rounded(rounded(2.0 * a, narrow) * a, narrow), narrow),
                  im: rounded(rounded(exp(z.re), narrow) * rounded(sin(z.im), narrow), narrow))

proc log1pOf(z: Number; narrow: bool): Number =
  let right = rounded(z.re + 1.0, narrow)
  let size = rounded(hypot(right, z.im), narrow)
  result = Number(re: rounded(ln(size), narrow), im: rounded(arctan2(z.im, right), narrow))

proc sqrtOf(z: Number): Number =
  var a = z.re
  var b = z.im
  if a == 0.0 and b == 0.0: return Number(re: 0.0, im: b)
  if isInf(b): return Number(re: infinity, im: b)
  if isNan(a): return Number(re: a, im: notANumber)
  if isInf(a):
    if a < 0.0: return Number(re: fabs(b - b), im: signed(a, b))
    else: return Number(re: a, im: signed(b - b, b))
  # a sum of two parts this large would overflow
  let large = fabs(a) >= Largest / 2.414213562373095 or fabs(b) >= Largest / 2.414213562373095
  if large:
    a = a * 0.25
    b = b * 0.25
  if a >= 0.0:
    let t = sqrt((a + hypot(a, b)) * 0.5)
    result = Number(re: t, im: b / (2.0 * t))
  else:
    let t = sqrt((-a + hypot(a, b)) * 0.5)
    result = Number(re: fabs(b) / (2.0 * t), im: signed(t, b))
  if large: result = Number(re: result.re * 2.0, im: result.im * 2.0)

proc power*(a, b: Number; narrow: bool): Number =
  ## `a` to the power of `b`. A whole exponent between -100 and 100 is products, by squaring;
  ## any other goes through the logarithm.
  if b.re == 0.0 and b.im == 0.0: return Number(re: 1.0, im: 0.0)
  if a.re == 0.0 and a.im == 0.0:
    if b.re > 0.0: return Number(re: 0.0, im: 0.0)
    else: return Number(re: notANumber, im: notANumber)
  if b.im == 0.0 and b.re > -100.0 and b.re < 100.0 and floor(b.re) == b.re:
    var n = int(b.re)
    if n == 1: return a
    if n == 2: return product(a, a, narrow)
    if n == 3: return product(a, product(a, a, narrow), narrow)
    let negative = n < 0
    if negative: n = -n
    result = Number(re: 1.0, im: 0.0)
    var square = a
    while true:
      if n mod 2 == 1: result = product(result, square, narrow)
      n = n div 2
      if n == 0: break
      square = product(square, square, narrow)
    if negative: result = quotient(Number(re: 1.0, im: 0.0), result, narrow)
  else:
    let l = logOf(a)
    let e = expOf(product(l, b, false))
    result = Number(re: rounded(e.re, narrow), im: rounded(e.im, narrow))

# ---- Hyperbolic functions, and through them the sine, the cosine and the tangent

proc coshOf(z: Number): Number =
  let (x, y) = (z.re, z.im)
  let ax = fabs(x)
  if isFinite(x) and isFinite(y):
    if y == 0.0: result = Number(re: cosh(x), im: x * y)
    elif ax < 22.0: result = Number(re: cosh(x) * cos(y), im: sinh(x) * sin(y))
    elif ax < ScaledExpLower:
      let h = exp(ax) * 0.5
      result = Number(re: h * cos(y), im: signed(h, x) * sin(y))
    elif ax < ScaledExpUpper:
      let e = scaledExp(ax, y, true)
      result = Number(re: e.re, im: e.im * signed(1.0, x))
    else:
      let h = 8.9884656743115795e+307 * x
      result = Number(re: h * h * cos(y), im: h * sin(y))
  elif x == 0.0 and not isFinite(y): result = Number(re: notANumber, im: 0.0)
  elif y == 0.0 and not isFinite(x): result = Number(re: x * x, im: signed(0.0, x) * y)
  elif isFinite(x) or isNan(x): result = Number(re: notANumber, im: notANumber)
  elif not isFinite(y): result = Number(re: x * x, im: notANumber)
  else: result = Number(re: x * x * cos(y), im: x * sin(y))

proc sinhOf(z: Number): Number =
  let (x, y) = (z.re, z.im)
  let ax = fabs(x)
  if isFinite(x) and isFinite(y):
    if y == 0.0: result = Number(re: sinh(x), im: y)
    elif ax < 22.0: result = Number(re: sinh(x) * cos(y), im: cosh(x) * sin(y))
    elif ax < ScaledExpLower:
      let h = exp(ax) * 0.5
      result = Number(re: signed(h, x) * cos(y), im: h * sin(y))
    elif ax < ScaledExpUpper:
      let e = scaledExp(ax, y, true)
      result = Number(re: e.re * signed(1.0, x), im: e.im)
    else:
      let h = 8.9884656743115795e+307 * x
      result = Number(re: h * cos(y), im: h * h * sin(y))
  elif x == 0.0 and not isFinite(y): result = Number(re: 0.0, im: notANumber)
  elif y == 0.0 and not isFinite(x): result = z
  elif isFinite(x) or isNan(x): result = Number(re: notANumber, im: notANumber)
  elif not isFinite(y): result = Number(re: x * x, im: notANumber)
  else: result = Number(re: x * cos(y), im: infinity * sin(y))

proc tanhOf(z: Number): Number =
  ## W. Kahan's way (*Branch cuts for complex elementary functions*, 1987).
  let (x, y) = (z.re, z.im)
  if not isFinite(x):
    if isNan(x): return Number(re: x, im: (if y == 0.0: y else: x))
    return Number(re: signed(1.0, x), im: signed(0.0, (if isFinite(y): sin(y) * cos(y) else: y)))
  if not isFinite(y): return Number(re: notANumber, im: notANumber)
  if fabs(x) >= 22.0:
    let small = exp(-fabs(x))
    return Number(re: signed(1.0, x), im: 4.0 * sin(y) * cos(y) * small * small)
  let t = tan(y)
  let beta = 1.0 + t * t                       # 1 / cos(y) squared
  let s = sinh(x)
  let rho = sqrt(1.0 + s * s)                  # cosh(x)
  let size = 1.0 + beta * s * s
  result = Number(re: (beta * rho * s) / size, im: t / size)

# ---- The inverse functions
#
# After T. E. Hull, T. F. Fairgrieve and P. T. P. Tang, *Implementing the complex arcsine and
# arccosine functions using exception handling* (1997), as FreeBSD writes them.

const FourSqrtMin = 5.9666725849601654e-154

type
  HardWork = object
    rx, b, root, y: float
    usable: bool                               # whether `b` is, else the angle comes from `root` and `y`

proc f(a, b, h: float): float =
  ## (hypot(a, b) - b) / 2, without losing the digits of a small `a`. `h` is the hypot.
  if b < 0.0: result = (h - b) / 2.0
  elif b == 0.0: result = a / 2.0
  else: result = a * a / (h + b) / 2.0

proc hardWork(w: var HardWork; x, y: float) =
  ## For `x` and `y` not negative and not very large: `rx` is the real part of asinh(x + iy).
  let r = hypot(x, y + 1.0)
  let s = hypot(x, y - 1.0)
  var a = (r + s) / 2.0
  if a < 1.0: a = 1.0
  if a < 10.0:
    if y == 1.0 and x < Epsilon * Epsilon / 128.0: w.rx = sqrt(x)
    elif x >= Epsilon * fabs(y - 1.0):
      let less1 = f(x, 1.0 + y, r) + f(x, 1.0 - y, s)
      w.rx = log1p(less1 + sqrt(less1 * (a + 1.0)))
    elif y < 1.0: w.rx = x / sqrt((1.0 - y) * (1.0 + y))
    else: w.rx = log1p((y - 1.0) + sqrt((y - 1.0) * (y + 1.0)))
  else: w.rx = ln(a + sqrt(a * a - 1.0))
  w.y = y
  if y < FourSqrtMin:                          # y / a could be too small to write
    w.usable = false
    w.root = a * (2.0 / Epsilon)
    w.y = y * (2.0 / Epsilon)
    return
  w.b = y / a
  w.usable = true
  if w.b > 0.6417:                             # near 1 the arcsine loses digits
    w.usable = false
    if y == 1.0 and x < Epsilon / 128.0: w.root = sqrt(x) * sqrt((a + y) / 2.0)
    elif x >= Epsilon * fabs(y - 1.0):
      let lessY = f(x, y + 1.0, r) + f(x, y - 1.0, s)
      w.root = sqrt(lessY * (a + y))
    elif y > 1.0:
      w.root = x * (4.0 / Epsilon / Epsilon) * y / sqrt((y + 1.0) * (y - 1.0))
      w.y = y * (4.0 / Epsilon / Epsilon)
    else: w.root = sqrt((1.0 - y) * (1.0 + y))

proc largeLog(x, y: float): Number =
  ## log(x + iy) for a number far from zero, an infinite one included.
  var ax = fabs(x)
  var ay = fabs(y)
  if ax < ay:
    let t = ax
    ax = ay
    ay = t
  var size = 0.0
  if ax > Largest / 2.0: size = ln(hypot(x / E, y / E)) + 1.0
  elif ax > 3.3519519824856489e+153 or ay < 1.4916681462400413e-154: size = ln(hypot(x, y))
  else: size = ln(ax * ax + ay * ay) / 2.0
  result = Number(re: size, im: arctan2(y, x))

const Sqrt6Epsilon = 3.65002414998885671e-08

proc acosOf(z: Number): Number =
  let (x, y) = (z.re, z.im)
  let ax = fabs(x)
  let ay = fabs(y)
  if isNan(x) or isNan(y):
    if isInf(x): return Number(re: notANumber, im: -infinity)
    if isInf(y): return Number(re: notANumber, im: -y)
    if x == 0.0: return Number(re: HalfPi, im: notANumber)
    return Number(re: notANumber, im: notANumber)
  if ax > RecipEpsilon or ay > RecipEpsilon:
    let w = largeLog(x, y)
    let ry = w.re + LogOf2
    return Number(re: fabs(w.im), im: (if minus(y): ry else: -ry))
  if x == 1.0 and y == 0.0: return Number(re: 0.0, im: -y)
  if ax < Sqrt6Epsilon / 4.0 and ay < Sqrt6Epsilon / 4.0:
    return Number(re: HalfPi - (x - 6.1232339957367659e-17), im: -y)
  var w = HardWork(rx: 0.0, b: 0.0, root: 0.0, y: 0.0, usable: false)
  hardWork(w, ay, ax)
  var rx = 0.0
  if w.usable: rx = arccos(if minus(x): -w.b else: w.b)
  else: rx = arctan2(w.root, (if minus(x): -w.y else: w.y))
  result = Number(re: rx, im: (if minus(y): w.rx else: -w.rx))

proc acoshOf(z: Number): Number =
  let w = acosOf(z)
  if isNan(w.re) and isNan(w.im): result = Number(re: notANumber, im: notANumber)
  elif isNan(w.re): result = Number(re: fabs(w.im), im: w.re)
  elif isNan(w.im): result = Number(re: w.im, im: w.im)
  else: result = Number(re: fabs(w.im), im: signed(w.re, z.im))

proc asinhOf(z: Number): Number =
  let (x, y) = (z.re, z.im)
  let ax = fabs(x)
  let ay = fabs(y)
  if isNan(x) or isNan(y):
    if isInf(x): return Number(re: x, im: notANumber)
    if isInf(y): return Number(re: y, im: notANumber)
    if y == 0.0: return Number(re: notANumber, im: y)
    return Number(re: notANumber, im: notANumber)
  if ax > RecipEpsilon or ay > RecipEpsilon:
    let w = (if minus(x): largeLog(-x, -y) else: largeLog(x, y))
    return Number(re: signed(w.re + LogOf2, x), im: signed(w.im, y))
  if ax < Sqrt6Epsilon / 4.0 and ay < Sqrt6Epsilon / 4.0: return z
  var w = HardWork(rx: 0.0, b: 0.0, root: 0.0, y: 0.0, usable: false)
  hardWork(w, ax, ay)
  let ry = (if w.usable: arcsin(w.b) else: arctan2(w.y, w.root))
  result = Number(re: signed(w.rx, x), im: signed(ry, y))

proc partOfReciprocal(x, y: float): float =
  ## The real part of 1 / (x + iy), for a number far from zero, without a square that overflows.
  const
    apart = 134217728.0                        # 2 to the 27: beyond it the smaller part is not seen
    down = 2.409919865102884e-181              # 2 to the -600
  let ax = fabs(x)
  let ay = fabs(y)
  if isInf(x) or ax >= ay * apart: result = 1.0 / x
  elif isInf(y) or ay >= ax * apart: result = x / y / y
  elif ax <= 1e145: result = x / (x * x + y * y)
  else:
    let (sx, sy) = (x * down, y * down)
    result = sx / (sx * sx + sy * sy) * down

proc atanhOf(z: Number): Number =
  let (x, y) = (z.re, z.im)
  let ax = fabs(x)
  let ay = fabs(y)
  if y == 0.0 and ax <= 1.0: return Number(re: arctanh(x), im: y)
  if x == 0.0: return Number(re: x, im: arctan(y))
  if isNan(x) or isNan(y):
    if isInf(x): return Number(re: signed(0.0, x), im: notANumber)
    if isInf(y): return Number(re: 0.0, im: signed(HalfPi, y))
    return Number(re: notANumber, im: notANumber)
  if ax > RecipEpsilon or ay > RecipEpsilon:
    return Number(re: partOfReciprocal(x, y), im: signed(HalfPi, y))
  if ax < 2.5809568279517849e-8 / 2.0 and ay < 2.5809568279517849e-8 / 2.0: return z
  var rx = 0.0
  if ax == 1.0 and ay < Epsilon: rx = (LogOf2 - ln(ay)) / 2.0
  else:
    let gap = ax - 1.0
    let squares = (if ay < 1.4916681462400413e-154: gap * gap else: gap * gap + ay * ay)
    rx = log1p(4.0 * ax / squares) / 4.0
  var ry = 0.0
  if ax == 1.0: ry = arctan2(2.0, -ay) / 2.0
  elif ay < Epsilon: ry = arctan2(2.0 * ay, (1.0 - ax) * (1.0 + ax)) / 2.0
  else: ry = arctan2(2.0 * ay, (1.0 - ax) * (1.0 + ax) - ay * ay) / 2.0
  result = Number(re: signed(rx, x), im: signed(ry, y))

# ---- By operation

proc turned(z: Number): Number {.inline.} = Number(re: -z.im, im: z.re)       # times i
proc turnedBack(z: Number): Number {.inline.} = Number(re: z.im, im: -z.re)   # times -i
proc swapped(z: Number): Number {.inline.} = Number(re: z.im, im: z.re)

proc modulus*(re, im: float; narrow: bool): float {.inline.} =
  ## The distance from zero, without a square that overflows. Infinite when either part is, even
  ## beside a NaN.
  if isInf(re) or isInf(im): result = infinity
  else: result = rounded(hypot(re, im), narrow)

proc modulus*(z: Number; narrow: bool): float {.inline.} = modulus(z.re, z.im, narrow)

proc exponential*(z: Number): Number =
  ## e to the power of `z`.
  result = expOf(z)

proc unaryComplex*(op: UnaryOp; z: Number; narrow: bool): Number =
  ## One function of one complex number whose answer is complex.
  case op
  of uConj: return Number(re: z.re, im: -z.im)
  of uReciprocal: return reciprocal(z, narrow)
  of uSign: return direction(z, narrow)
  of uExpm1: return expm1Of(z, narrow)
  of uLog1p: return log1pOf(z, narrow)
  of uSqrt: result = sqrtOf(z)
  of uExp: result = expOf(z)
  of uLog: result = logOf(z)
  of uLog2:
    let l = logOf(z)
    result = Number(re: l.re * Log2OfE, im: l.im * Log2OfE)
  of uLog10:
    let l = logOf(z)
    result = Number(re: l.re * Log10OfE, im: l.im * Log10OfE)
  of uSin: result = turnedBack(sinhOf(turned(z)))
  of uCos: result = coshOf(turned(z))
  of uTan: result = turnedBack(tanhOf(turned(z)))
  of uSinh: result = sinhOf(z)
  of uCosh: result = coshOf(z)
  of uTanh: result = tanhOf(z)
  of uAsin: result = swapped(asinhOf(swapped(z)))
  of uAcos: result = acosOf(z)
  of uAtan: result = swapped(atanhOf(swapped(z)))
  of uAsinh: result = asinhOf(z)
  of uAcosh: result = acoshOf(z)
  of uAtanh: result = atanhOf(z)
  else: result = z
  if narrow: result = Number(re: toSingle(result.re), im: toSingle(result.im))

proc binaryComplex*(op: BinaryOp; a, b: Number; narrow: bool): Number {.inline.} =
  ## One operation on two complex numbers whose answer is complex.
  case op
  of bMultiply: result = product(a, b, narrow)
  of bDivide: result = quotient(a, b, narrow)
  of bPow: result = power(a, b, narrow)
  of bAdd: result = Number(re: rounded(a.re + b.re, narrow), im: rounded(a.im + b.im, narrow))
  of bSubtract: result = Number(re: rounded(a.re - b.re, narrow), im: rounded(a.im - b.im, narrow))
  else: result = a

proc askComplex*(op: UnaryOp; z: Number): bool {.inline.} =
  ## `isnan` and `isinf` when either part is, `isfinite` when both are.
  if op == uIsnan: result = isNan(z.re) or isNan(z.im)
  elif op == uIsinf: result = isInf(z.re) or isInf(z.im)
  else: result = isFinite(z.re) and isFinite(z.im)

# ---- The sum

proc pairwiseComplexSum*(a: seq[float]; at, step, n: int; narrow: bool): Number =
  ## The sum of `n` complex numbers of `a`, a seq of pairs: the first pair at `at`, each next one
  ## `step` floats further. NumPy's order is `pairwiseSum`'s, but it counts floats, two for each
  ## number: so there are four running sums, not eight, and a block has 64 numbers.
  if n < 4:
    result = Number(re: 0.0, im: 0.0)
    var k = 0
    while k < n:
      result.re = rounded(result.re + a[at + k * step], narrow)
      result.im = rounded(result.im + a[at + k * step + 1], narrow)
      k = k + 1
  elif n <= 64:
    var r0 = a[at]
    var i0 = a[at + 1]
    var r1 = a[at + step]
    var i1 = a[at + step + 1]
    var r2 = a[at + 2 * step]
    var i2 = a[at + 2 * step + 1]
    var r3 = a[at + 3 * step]
    var i3 = a[at + 3 * step + 1]
    let whole = n - n mod 4
    var k = 4
    while k < whole:
      let p = at + k * step
      r0 = rounded(r0 + a[p], narrow)
      i0 = rounded(i0 + a[p + 1], narrow)
      r1 = rounded(r1 + a[p + step], narrow)
      i1 = rounded(i1 + a[p + step + 1], narrow)
      r2 = rounded(r2 + a[p + 2 * step], narrow)
      i2 = rounded(i2 + a[p + 2 * step + 1], narrow)
      r3 = rounded(r3 + a[p + 3 * step], narrow)
      i3 = rounded(i3 + a[p + 3 * step + 1], narrow)
      k = k + 4
    result = Number(re: rounded(rounded(r0 + r1, narrow) + rounded(r2 + r3, narrow), narrow),
                    im: rounded(rounded(i0 + i1, narrow) + rounded(i2 + i3, narrow), narrow))
    while k < n:
      result.re = rounded(result.re + a[at + k * step], narrow)
      result.im = rounded(result.im + a[at + k * step + 1], narrow)
      k = k + 1
  else:
    var half = n div 2
    half = half - half mod 4
    let first = pairwiseComplexSum(a, at, step, half, narrow)
    let second = pairwiseComplexSum(a, at + half * step, step, n - half, narrow)
    result = Number(re: rounded(first.re + second.re, narrow), im: rounded(first.im + second.im, narrow))
