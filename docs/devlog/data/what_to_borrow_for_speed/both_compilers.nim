## A LAPACK written in C, called from one Nim source that both compilers take: the product of a table with itself, answered by
## NumPy's own copy (lapack_lite). measure.sh builds that copy as liblite.a and runs this on Nim 2 and on Nimony.
when defined(nimony): import std/syncio

type Floats = ptr UncheckedArray[float]

proc dgemm(turnA, turnB: cstring; n, m, k: ptr int32; alpha: ptr float; a: Floats; aDown: ptr int32; b: Floats; bDown: ptr int32;
           beta: ptr float; c: Floats; cDown: ptr int32): int32 {.importc: "lite_dgemm_", cdecl.}

proc main() =
  var table: array[4, float] = [1.0, 2.0, 3.0, 4.0]
  var answer: array[4, float] = [0.0, 0.0, 0.0, 0.0]
  var (n, once, nothing) = (2'i32, 1.0, 0.0)
  let x = cast[Floats](addr table[0])
  discard dgemm(cstring"N", cstring"N", addr n, addr n, addr n, addr once, x, addr n, x, addr n, addr nothing,
                cast[Floats](addr answer[0]), addr n)
  echo answer[0], " ", answer[1], " ", answer[2], " ", answer[3]

main()
