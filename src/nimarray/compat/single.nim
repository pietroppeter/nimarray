## Rounding to a float32. A compatibility module (decision 0006): C rounds a float32 by itself,
## JavaScript has one number type, a 64-bit float, and `nim js` does not round one, so there it
## is asked of `Math.fround` (the page Nim 2 and Nimony, finding `js-float32`).

when defined(js):
  proc fround(x: float): float {.importjs: "Math.fround(#)".}

proc toSingle*(x: float): float =
  ## `x` rounded to the nearest float32, as a float64 of the same value.
  ##
  ## ```nim
  ## echo toSingle(0.1)
  ## ```
  ## ```text
  ## 0.10000000149011612
  ## ```
  when defined(js): result = fround(x)
  else: result = float(float32(x))
