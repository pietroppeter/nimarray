## still: the smallest array that can do the calculation of the post, a toy.
##
## What nimarray decides when the program runs, `Still` decides when it is compiled: the type of
## its numbers and its shape. Its numbers lie inside it, so an array takes no memory but them, and
## asks nobody for it.
type Still*[R, C: static int; T] = object
  ## `R` rows and `C` columns of `T`, one row after the other.
  data*: array[R * C, T]

func `[]`*[R, C: static int; T](a: Still[R, C, T]; r, c: int): T {.inline.} = a.data[r * C + c]

func minus*[R, C: static int; T](a: Still[R, C, T]; b: Still[R, 1, T]): Still[R, C, T] =
  ## `a - b`, where `b` has one column that is used for all of `a`'s.
  for r in 0 ..< R:
    for c in 0 ..< C: result.data[r * C + c] = a[r, c] - b[r, 0]

func meanOfRows*[R, C: static int; T](a: Still[R, C, T]): Still[R, 1, T] =
  for r in 0 ..< R:
    var sum: T
    for c in 0 ..< C: sum += a[r, c]
    result.data[r] = sum / T(C)

func sumOfColumns*[R, C: static int; T](a: Still[R, C, T]): Still[1, C, T] =
  for c in 0 ..< C:
    for r in 0 ..< R: result.data[c] += a[r, c]
