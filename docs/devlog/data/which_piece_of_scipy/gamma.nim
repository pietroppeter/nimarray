## port-part-of: xsf/cephes/gamma.h, igam.h and lanczos.h (the functions under scipy.special 1.18.1), which translate Stephen L. Moshier's Cephes
##
## Third candidate: how likely is a wait of `x`? SciPy's `scipy.stats.gamma`, its density, its
## distribution and the time by which a share of the waits is over, on the functions of
## `scipy.special` under them. Written twice: with arrays, and with a loop over plain numbers.
## Only for shapes from 1.1 to 20: SciPy has two more formulas and a table of 625 numbers for the rest.
import std/math
import nimarray
import roots

include nimarray/compat/canfail

const
  lgA = @[8.11614167470508450300E-4, -5.95061904284301438324E-4, 7.93650340457716943945E-4,
          -2.77777777730099687205E-3, 8.33333333333331927722E-2]
  lgB = @[-1.37825152569120859100E3, -3.88016315134637840924E4, -3.31612992738871184744E5,
          -1.16237097492762307383E6, -1.72173700820839662146E6, -8.53555664245765465627E5]
  lgC = @[1.0, -3.51815701436523470549E2, -1.70642106651881159223E4, -2.20528590553854454839E5,
          -1.13933444367982507207E6, -2.53252307177582951285E6, -2.01889141433532773231E6]
  logRootTau = 0.91893853320467274178        # log(sqrt(2 pi))
  epsHalf = 1.1102230246251565404e-16
  lanczosG = 6.024680040776729583740234375
  lanczosNum = @[56906521.91347156388090791033559122686859, 103794043.1163445451906271053616070238554,
                 86363131.28813859145546927288977868422342, 43338889.32467613834773723740590533316085,
                 14605578.08768506808414169982791359218571, 3481712.15498064590882071018964774556468,
                 601859.6171681098786670226533699352302507, 75999.29304014542649875303443598909137092,
                 6955.999602515376140356310115515198987526, 449.9445569063168119446858607650988409623,
                 19.51992788247617482847860966235652136208, 0.5098416655656676188125178644804694509993,
                 0.006061842346248906525783753964555936883222]
  lanczosDen = @[0.0, 39916800.0, 120543840.0, 150917976.0, 105258076.0, 45995730.0, 13339535.0, 2637558.0,
                 357423.0, 32670.0, 1925.0, 66.0, 1.0]

# ---- With arrays

proc polynomial(x: Array; c: seq[float]): Array {.canFail.} =
  result = fullLike(x, c[0])
  for i in 1 ..< c.len: result = result * x + c[i]

proc gammaln*(x: Array): Array {.canFail.} =
  ## The logarithm of the gamma function, for positive `x` below 1000.
  result = zerosLike(x)
  let small = x < 13
  let s = x[small]
  var z = onesLike(s)
  var p = zerosLike(s)
  var u = s
  while toBool(any(u >= 3)):                 # Γ(x) = (x-1) Γ(x-1), down to between 2 and 3
    let m = u >= 3
    p[m] -= 1.0
    u = where(m, s + p, u)
    z[m] *= u[m]
  while toBool(any(u < 2)):
    let m = u < 2
    z[m] /= u[m]
    p[m] += 1.0
    u = where(m, s + p, u)
  let r = u - 2
  result[small] = log(z) + r * polynomial(r, lgB) / polynomial(r, lgC)
  let l = x[not small]
  result[not small] = (l - 0.5) * log(l) - l + logRootTau + polynomial(1 / (l * l), lgA) / l

proc front(a, x: Array): Array {.canFail.} =
  # x^a e^-x / Γ(a)
  result = zerosLike(x)
  let far = abs(a - x) > 0.4 * abs(a)
  let near = not far
  result[far] = exp(a[far] * log(x[far]) - x[far] - gammaln(a[far]))
  let b = a[near]
  let f = b + lanczosG - 0.5
  let y = 1 / b
  result[near] = sqrt(f / exp(1.0)) / (polynomial(y, lanczosNum) / polynomial(y, lanczosDen)) * (exp(b - x[near]) * (x[near] / f) ^ b)

proc series(a, x: Array): Array {.canFail.} =
  # the part up to x, a sum of smaller and smaller terms
  var r = a
  var c = onesLike(a)
  var total = onesLike(a)
  var going = x > 0
  while toBool(any(going)):
    r = r + 1
    c = c * (x / r)
    total = where(going, total + c, total)
    going = going and c > epsHalf * total
  result = total * front(a, x) / a

proc fraction(a, x: Array): Array {.canFail.} =
  # the part beyond x, a fraction inside a fraction inside a fraction
  var y = 1 - a
  var z = x + y + 1
  var c = 0.0
  var p2 = onesLike(x)
  var q2 = x
  var p1 = x + 1
  var q1 = z * x
  var answer = p1 / q1
  var going = isfinite(x)
  while toBool(any(going)):
    c = c + 1
    y = y + 1
    z = z + 2
    let yc = y * c
    let p = p1 * z - p2 * yc
    let q = q1 * z - q2 * yc
    let r = p / q
    let off = abs((answer - r) / r)
    answer = where(going, r, answer)
    let shrink = where(abs(p) > 4.503599627370496e15, asarray(2.22044604925031308085e-16), asarray(1.0))
    p2 = p1 * shrink
    p1 = p * shrink
    q2 = q1 * shrink
    q1 = q * shrink
    going = going and off > epsHalf
  result = answer * front(a, x)

proc gammainc*(a, x: Array): Array {.canFail.} =
  ## The share of the waits that are over at `x`, for shapes `a` from 1.1 to 20.
  let both = broadcastArrays([a, x])
  let a = reshape(both[0], @[-1])
  let x = reshape(both[1], @[-1])
  let beyond = x > 1 and x > a
  let within = not beyond
  let share = zerosLike(x)
  share[within] = series(a[within], x[within])
  share[beyond] = 1 - fraction(a[beyond], x[beyond])
  share[x == 0] = 0.0
  result = reshape(share, shape(both[0]))

proc gammaPdf*(x, a: Array): Array {.canFail.} =
  ## The density of `scipy.stats.gamma`.
  result = exp((a - 1) * log(x) - x - gammaln(a))

proc gammaPpf*(q, a: Array): Array {.canFail.} =
  ## The time by which the share `q` of the waits is over: the first candidate finds it in the third.
  let f = proc (x: Array; args: seq[Array]): Array {.closure, canFail.} = result = gammainc(args[1], x) - args[0]
  result = findRoot(f, asarray(0.0), asarray(200.0), @[q, a]).x

# ---- With one number, and a loop outside

proc polynomial(x: float; c: openArray[float]): float =
  result = c[0]
  for i in 1 ..< c.len: result = result * x + c[i]

proc gammaln*(x: float): float =
  ## The same, for one number.
  if x < 13:
    var z = 1.0
    var p = 0.0
    var u = x
    while u >= 3:
      p -= 1
      u = x + p
      z *= u
    while u < 2:
      z = z / u
      p += 1
      u = x + p
    if u == 2: return ln(z)
    let r = x + (p - 2)
    result = ln(z) + r * polynomial(r, lgB) / polynomial(r, lgC)
  else:
    result = (x - 0.5) * ln(x) - x + logRootTau + polynomial(1 / (x * x), lgA) / x

proc front(a, x: float): float =
  if abs(a - x) > 0.4 * abs(a): return exp(a * ln(x) - x - gammaln(a))
  let f = a + lanczosG - 0.5
  let y = 1 / a
  result = sqrt(f / exp(1.0)) / (polynomial(y, lanczosNum) / polynomial(y, lanczosDen)) * (exp(a - x) * pow(x / f, a))

proc gammainc*(a, x: float): float =
  ## The same, for one number.
  if x == 0: return 0.0
  if x > 1 and x > a:
    var y = 1 - a
    var z = x + y + 1
    var c = 0.0
    var p2 = 1.0
    var q2 = x
    var p1 = x + 1
    var q1 = z * x
    result = p1 / q1
    while true:
      c += 1
      y += 1
      z += 2
      let p = p1 * z - p2 * (y * c)
      let q = q1 * z - q2 * (y * c)
      let r = p / q
      let off = abs((result - r) / r)
      result = r
      p2 = p1
      p1 = p
      q2 = q1
      q1 = q
      if abs(p) > 4.503599627370496e15:
        p2 *= 2.22044604925031308085e-16
        p1 *= 2.22044604925031308085e-16
        q2 *= 2.22044604925031308085e-16
        q1 *= 2.22044604925031308085e-16
      if off <= epsHalf: break
    result = 1 - result * front(a, x)
  else:
    var r = a
    var c = 1.0
    result = 1.0
    while true:
      r += 1
      c *= x / r
      result += c
      if c <= epsHalf * result: break
    result = result * front(a, x) / a

proc gammaincLoop*(a, x: Array): Array {.canFail.} =
  ## `gammainc`, with the numbers taken out of the arrays and a loop over them.
  let both = broadcastArrays([a, x])
  let allA = toFloats(reshape(both[0], @[-1]))
  let allX = toFloats(reshape(both[1], @[-1]))
  var shares: seq[float] = @[]
  for i in 0 ..< allA.len: shares.add gammainc(allA[i], allX[i])
  result = reshape(asarray(shares), shape(both[0]))
