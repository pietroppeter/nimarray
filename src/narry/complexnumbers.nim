## One complex number, for a program that uses arrays of them: `1 + 2'j` as Python writes `1 + 2j`,
## the arithmetic between numbers, and their text.
##
## The type is the one of Nim's `std/complex`, `Complex[float]`, with its two fields `re` and `im`:
## a number made here can go to a library that takes one, and back. What is computed with it
## is not `std/complex`'s: the arithmetic is the one of the arrays, which is NumPy's, so that a
## number and an array of one number answer alike (decision 0052).
import std/math
import std/complex except exp, abs
import complexkernels
import compat/floattext
import std/strutils

export complex.Complex

# ---- Making one

proc complex*(re, im: float): Complex[float] =
  ## The number with these two parts. (For arrays, `complex(re, im)` makes an array.)
  ##
  ## ```nim
  ## let z = complex(1.5, -2.0)
  ## echo z, " ", z.re, " ", z.im
  ## ```
  ## ```text
  ## 1.5-2.0j 1.5 -2.0
  ## ```
  result = number(re, im)

proc `'j`*(digits: string): Complex[float] =
  ## The imaginary number, written after its digits: `2'j` is Python's `2j`. It cannot be `2j`,
  ## which is no number in Nim, and it is `j` because `i` is what loops count with.
  ##
  ## ```nim
  ## let z = 3 + 4'j
  ## echo z, " ", abs(z), " ", 1'j * 1'j
  ## ```
  ## ```text
  ## 3.0+4.0j 5.0 -1.0+0.0j
  ## ```
  result = number(0.0, NaN)
  try: result.im = parseFloat(digits)
  except: discard                          # never: the compiler has read the digits as a number

# ---- Arithmetic

proc `+`*(a, b: Complex[float]): Complex[float] =
  ## The sum. An integer or a float may stand on either side, here and in the operators below.
  ##
  ## ```nim
  ## echo 1 + 2'j + 0.5
  ## ```
  ## ```text
  ## 1.5+2.0j
  ## ```
  result = number(a.re + b.re, a.im + b.im)

proc `+`*(a: Complex[float]; b: float): Complex[float] =
  result = a + complex(b, 0.0)

proc `+`*(a: float; b: Complex[float]): Complex[float] =
  result = complex(a, 0.0) + b

proc `+`*(a: Complex[float]; b: int): Complex[float] =
  result = a + complex(float(b), 0.0)

proc `+`*(a: int; b: Complex[float]): Complex[float] =
  result = complex(float(a), 0.0) + b

proc `-`*(a, b: Complex[float]): Complex[float] =
  ## The difference.
  ##
  ## ```nim
  ## echo 1 - 2'j
  ## ```
  ## ```text
  ## 1.0-2.0j
  ## ```
  result = number(a.re - b.re, a.im - b.im)

proc `-`*(a: Complex[float]; b: float): Complex[float] =
  result = a - complex(b, 0.0)

proc `-`*(a: float; b: Complex[float]): Complex[float] =
  result = complex(a, 0.0) - b

proc `-`*(a: Complex[float]; b: int): Complex[float] =
  result = a - complex(float(b), 0.0)

proc `-`*(a: int; b: Complex[float]): Complex[float] =
  result = complex(float(a), 0.0) - b

proc `-`*(a: Complex[float]): Complex[float] =
  result = number(-a.re, -a.im)

proc `*`*(a, b: Complex[float]): Complex[float] =
  ## The product.
  ##
  ## ```nim
  ## echo (1 + 2'j) * (3 - 1'j)
  ## ```
  ## ```text
  ## 5.0+5.0j
  ## ```
  result = product(a, b, false)

proc `*`*(a: Complex[float]; b: float): Complex[float] =
  result = a * complex(b, 0.0)

proc `*`*(a: float; b: Complex[float]): Complex[float] =
  result = complex(a, 0.0) * b

proc `*`*(a: Complex[float]; b: int): Complex[float] =
  result = a * complex(float(b), 0.0)

proc `*`*(a: int; b: Complex[float]): Complex[float] =
  result = complex(float(a), 0.0) * b

proc `/`*(a, b: Complex[float]): Complex[float] =
  ## The quotient, by NumPy's way, which does not overflow on the way.
  ##
  ## ```nim
  ## echo (1 + 2'j) / 2'j
  ## ```
  ## ```text
  ## 1.0-0.5j
  ## ```
  result = quotient(a, b, false)

proc `/`*(a: Complex[float]; b: float): Complex[float] =
  result = a / complex(b, 0.0)

proc `/`*(a: float; b: Complex[float]): Complex[float] =
  result = complex(a, 0.0) / b

proc `/`*(a: Complex[float]; b: int): Complex[float] =
  result = a / complex(float(b), 0.0)

proc `/`*(a: int; b: Complex[float]): Complex[float] =
  result = complex(float(a), 0.0) / b

func `==`*(a, b: Complex[float]): bool =
  ## Whether both parts are equal. There is no `<`: complex numbers have no order.
  ##
  ## ```nim
  ## echo 1'j * 1'j == complex(-1.0, 0.0)
  ## ```
  ## ```text
  ## true
  ## ```
  result = a.re == b.re and a.im == b.im

# ---- Functions

proc abs*(z: Complex[float]): float =
  ## The modulus: how far the number is from zero.
  ##
  ## ```nim
  ## echo abs(3 - 4'j)
  ## ```
  ## ```text
  ## 5.0
  ## ```
  result = modulus(z, false)

proc conj*(z: Complex[float]): Complex[float] =
  ## The conjugate: the same number with the other sign on the imaginary part.
  ##
  ## ```nim
  ## echo conj(3 - 4'j)
  ## ```
  ## ```text
  ## 3.0+4.0j
  ## ```
  result = number(z.re, -z.im)

proc exp*(z: Complex[float]): Complex[float] =
  ## e to the power of `z`: of an imaginary number, the point of the circle of radius 1 at that
  ## angle.
  ##
  ## ```nim
  ## let z = exp(1'j * pi)
  ## echo z.re, " ", abs(z.im) < 1e-15
  ## ```
  ## ```text
  ## -1.0 true
  ## ```
  result = exponential(z)

proc `$`*(z: Complex[float]): string =
  ## The number as text, both parts always there: `1.0-2.0j`.
  ##
  ## ```nim
  ## echo 2'j
  ## ```
  ## ```text
  ## 0.0+2.0j
  ## ```
  let im = floatText(z.im)
  result = floatText(z.re) & (if im[0] == '-': "" else: "+") & im & "j"
