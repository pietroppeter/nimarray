## Rounding to a float32. A compatibility module (decision 0006): C rounds a float32 by itself,
## JavaScript has one number type, a 64-bit float, and `nim js` does not round one, so there it
## is asked of `Math.fround` (the page Nim 2 and Nimony, finding `js-float32`).
##
## Both are inline: every item of a loop over float32 passes here, and one call in a loop is enough
## for a C compiler to do the items one at a time.

when defined(js):
  proc fround(x: float): float {.importjs: "Math.fround(#)".}

proc toSingle*(x: float): float {.inline.} =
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

when defined(js):
  proc single*(x: float): float32 {.importjs: "Math.fround(#)".}
    ## `x` rounded to the nearest float32, as a `float32`: what is stored in a float32 buffer.
    ## (On JavaScript a `float32` is still a 64-bit number, so it is rounded by hand, where it is asked: not
    ## through a procedure, which an engine may leave a call.)
else:
  proc single*(x: float): float32 {.inline.} = float32(x)
    ## `x` rounded to the nearest float32, as a `float32`: what is stored in a float32 buffer.
    ##
    ## ```nim
    ## echo float(single(0.1))
    ## ```
    ## ```text
    ## 0.10000000149011612
    ## ```
