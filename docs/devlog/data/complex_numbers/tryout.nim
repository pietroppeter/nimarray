## Complex arrays, as a try-out over the nimarray of today: the numbers lie in pairs, as one
## more axis of length 2 on a float array, and formulas of SciPy are typed on them. Every line
## of a formula prints what NumPy gives (tryout.py), on Nim, on JavaScript and on Nimony; run it with
##   nim c -r --path:src docs/devlog/data/complex_numbers/tryout.nim
import std/complex except exp, abs   # the type, which the two compilers both have
import nimarray
when defined(nimony): import std/[syncio, strutils, math]
else: import std/[strutils, math]
include nimarray/compat/canfail

type
  Number = Complex[float]
  ComplexArray = object
    pairs: Array      ## the shape of the array, then an axis of 2: real part, imaginary part

# ---- one number

proc `'j`(digits: string): Number =
  result = Number(re: 0.0, im: 0.0)
  try: result.im = parseFloat(digits)
  except: discard

# ---- in and out: a part is a view, every other float of the same memory

proc real(z: ComplexArray): Array {.canFail.} =
  result = (if z.pairs.ndim == 3: z.pairs[_, _, 0] else: z.pairs[_, 0])

proc imag(z: ComplexArray): Array {.canFail.} =
  result = (if z.pairs.ndim == 3: z.pairs[_, _, 1] else: z.pairs[_, 1])

proc complex(re, im: Array): ComplexArray {.canFail.} =
  ## From two parts, which broadcast together.
  let zero = asarray(0.0)
  let r = re + im * zero
  result = ComplexArray(pairs: stack(@[r, im + re * zero], axis = r.ndim))

# ---- the operations the formulas ask for

proc `*`(a: Number; x: Array): ComplexArray {.canFail.} = complex(x * a.re, x * a.im)
proc `*`(a: Number; x: float): Number = Number(re: a.re * x, im: a.im * x)
proc `*`(a, b: ComplexArray): ComplexArray {.canFail.} =
  complex(a.real * b.real - a.imag * b.imag, a.real * b.imag + a.imag * b.real)
proc `*`(a: ComplexArray; x: Array): ComplexArray {.canFail.} = complex(a.real * x, a.imag * x)
proc `/`(a: ComplexArray; x: float): ComplexArray {.canFail.} = ComplexArray(pairs: a.pairs / x)
proc `+`(x: float; a: ComplexArray): ComplexArray {.canFail.} = complex(x + a.real, a.imag)
proc `/`(x: float; a: ComplexArray): ComplexArray {.canFail.} =
  let d = a.real * a.real + a.imag * a.imag      # good enough here; the kernel will be NumPy's
  complex(x * a.real / d, 0.0 - x * a.imag / d)
proc conj(a: ComplexArray): ComplexArray {.canFail.} = complex(a.real, -a.imag)
proc exp(a: ComplexArray): ComplexArray {.canFail.} =
  let r = exp(a.real)
  complex(r * cos(a.imag), r * sin(a.imag))
proc abs(a: ComplexArray): Array {.canFail.} = sqrt(a.real * a.real + a.imag * a.imag)
proc sum(a: ComplexArray; axis: int): ComplexArray {.canFail.} =
  ComplexArray(pairs: sum(a.pairs, axis = axis))

# ---- the formulas

proc show(name: string; x: Array) {.canFail.} =
  var line = name & ":"
  for v in toFloats(reshape(x, @[-1])): line.add " " & $int(round(v * 1.0e6))
  echo line

proc run() {.canFail.} =
  block:   # a low-pass filter: how much of each frequency passes (scipy.signal.freqs)
    let w = asarray(@[0.0, 0.5, 1.0, 2.0])
    let s = 1'j * w
    let h = 1.0 / (1.0 + s)
    show "filter", abs(h)
  block:   # points round a circle (scipy.signal, the chirp z-transform)
    let k = asarray(@[0.0, 1.0, 2.0, 3.0, 4.0])
    let z = exp(2'j * PI * k / 5.0)
    show "circle real", z.real
    show "circle imag", z.imag
  block:   # a Fourier transform by its definition, and the strength of each frequency
    let n = asarray(@[0.0, 1.0, 2.0, 3.0])
    let x = asarray(@[1.0, 2.0, 0.0, -1.0])
    let turns = exp(-2'j * PI * (n[_, newaxis] * n) / 4.0)
    let X = sum(turns * x, axis = 1)
    show "fourier real", X.real
    show "fourier imag", X.imag
    show "power", (X * conj(X)).real

try: run()
except: echo "failed"
