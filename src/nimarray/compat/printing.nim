## upstream: Nimony, std/syncio
## What lets `echo a` print an array on Nimony, as it does on Nim 2.
##
## Nim 2's `echo` turns each argument into text with `$`. Nimony's (in `std/syncio`) writes
## each argument with `write(stdout, x)`, and has a `write` for strings, numbers, bools and
## enums only. So this module gives Nimony a `write` for an `Array`, for a `Scalar` and for
## the lists the library hands back (`shape(a)`, `toInts(a)`, `toFloats(a)`, `toBools(a)`, `toRows(a)`).
## On Nim 2 it is empty. A compatibility module (decision 0006).
when defined(nimony):
  import std/syncio
  import ../backend, ../scalars

  proc write*(f: File; a: Array) =
    ## Writes the array as `$a` gives it, so `echo a` works.
    write(f, $a)

  proc write*(f: File; s: Scalar) =
    ## Writes one element as `$s` gives it.
    write(f, $s)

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
