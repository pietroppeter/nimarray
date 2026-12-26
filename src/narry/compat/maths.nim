## Internal: the maths functions that the three targets do not spell alike, under one name
## each. A compatibility module (decision 0006). Nim's `std/math` has no `expm1` and no
## `log1p` (Nimony's has both), C and JavaScript each have them in their own library; and
## JavaScript's `pow` differs from C's, and from NumPy's, when the base is 1 or -1.
## upstream: Nim, std/math (`expm1`, `log1p`)
import std/math

when defined(js):
  proc expm1*(x: float): float {.importjs: "Math.expm1(#)".}
    ## e to the power of `x`, minus 1, without losing the digits of a small `x`.
  proc log1p*(x: float): float {.importjs: "Math.log1p(#)".}
    ## The natural logarithm of 1 + `x`, without losing the digits of a small `x`.
elif not defined(nimony):
  proc expm1*(x: float): float {.importc: "expm1", header: "<math.h>".}
    ## e to the power of `x`, minus 1, without losing the digits of a small `x`.
  proc log1p*(x: float): float {.importc: "log1p", header: "<math.h>".}
    ## The natural logarithm of 1 + `x`, without losing the digits of a small `x`.
else:
  export expm1, log1p

proc power*(x, y: float): float {.inline.} =
  ## `x` to the power of `y`, as C and NumPy say: 1 to any power is 1, a NaN included, and -1
  ## to an infinite power is 1. JavaScript answers NaN to both.
  when defined(js):
    if x == 1.0 or (x == -1.0 and y - y != 0.0 and y == y): result = 1.0
    else: result = pow(x, y)
  else: result = pow(x, y)

proc hasMinus*(x: float): bool {.inline.} =
  ## Whether there is a minus in front of `x`, also of a zero. Of a NaN, never, whatever its sign:
  ## two processors give the same NaN different ones.
  when defined(js): result = (if x == 0.0: 1.0 / x < 0.0 else: x < 0.0)
  else:
    # both questions are asked of every number, as bytes, so that a loop has nothing to jump over
    result = (uint8(x == x) and uint8(copySign(1.0, x) < 0.0)) == 1'u8

proc withSignOf*(x, y: float): float {.inline.} =
  ## `x` with the sign of `y`, a zero's included. On C it moves one bit, with no test to jump over.
  when defined(js): result = (if hasMinus(x) == hasMinus(y): x else: -x)
  else: result = copySign(x, y)
