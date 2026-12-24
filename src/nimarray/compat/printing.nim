## upstream: Nimony, std/syncio
## What lets `echo a` print an array on Nimony, as it does on Nim 2.
##
## Nim 2's `echo` turns each argument into text with `$`. Nimony's (in `std/syncio`) writes
## each argument with `write(stdout, x)`, and has a `write` for strings, numbers, bools and
## enums only. So this module gives Nimony a `write` for an `Array`, for a `Scalar` and for
## the lists the library hands back (`shape(a)`, `toInts(a)`, `toFloats(a)`, `toBools(a)`, `toRows(a)`),
## the limits of a dtype and a list of dtypes.
## On Nim 2 it is empty. A compatibility module (decision 0006).
when defined(nimony):
  import std/syncio
  import ../dtypes, ../backend, ../scalars, ../complexnumbers, ../limits

  proc write*(f: File; a: Array) =
    ## Writes the array as `$a` gives it, so `echo a` works.
    write(f, $a)

  proc write*(f: File; s: Scalar) =
    ## Writes one element as `$s` gives it.
    write(f, $s)

  proc write*(f: File; z: Complex[float]) =
    ## Writes a complex number as `$z` gives it.
    write(f, $z)

  proc write*(f: File; s: seq[Complex[float]]) =
    ## Writes a list of complex numbers as Nim 2 does: `@[1.0+2.0j, 3.0+0.0j]`.
    write(f, "@[")
    var k = 0
    while k < s.len:
      if k > 0: write(f, ", ")
      write(f, $s[k])
      k = k + 1
    write(f, "]")

  proc write*(f: File; s: seq[int]) =
    ## Writes a list of whole numbers, such as a shape, as `$s` gives it.
    write(f, $s)

  proc write*(f: File; s: seq[float]) =
    ## Writes a list of floats as `$s` gives it.
    write(f, $s)

  proc write*(f: File; s: seq[bool]) =
    ## Writes a list of bools as `$s` gives it.
    write(f, $s)

  proc write*(f: File; s: seq[seq[float]]) =
    ## Writes rows of floats, what `toRows` gives, as `$s` gives them.
    write(f, $s)

  proc write*(f: File; info: FloatInfo) =
    ## Writes the limits of a dtype of floats, what `finfo` gives, as `$info` gives them.
    write(f, $info)

  proc write*(f: File; info: IntInfo) =
    ## Writes the limits of a dtype of integers, what `iinfo` gives, as `$info` gives them.
    write(f, $info)

  proc write*(f: File; s: seq[DType]) =
    ## Writes a list of dtypes as Nim 2 does: `@[dtInt8, dtInt16]`.
    write(f, "@[")
    var k = 0
    while k < s.len:
      if k > 0: write(f, ", ")
      write(f, $s[k])
      k = k + 1
    write(f, "]")
