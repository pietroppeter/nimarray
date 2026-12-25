## A row of numbers as a loop reads it: the numbers of a seq, with nothing between the loop and
## them. A compatibility module (decision 0006), because what is in the way differs. On C, for
## Nim 2 and for Nimony, a row is the address of the first number: no index is checked, and
## no reference is followed for each item (decision 0054). On JavaScript it is the array of
## numbers itself: a seq handed on as `var` would be read there through a pair, the array and
## a position.
##
## Whoever takes a row answers for its two ends: `staysInside` is the check to make before a run,
## in every build. And a row that will be written to is taken with `rowToWrite`, so that the
## compiler knows the seq changes: without it `var b = a` may be one seq with two names.

when defined(js):
  type Row*[T] {.importc.} = ref object
    ## The numbers of a seq, for a loop. No index is checked.

  proc rowOf*[T](s: seq[T]): Row[T] {.importjs: "#".}
    ## The row of a seq that is only read.
    ##
    ## ```nim
    ## import nimarray/compat/rows
    ## echo rowOf(@[1.5, 2.5])[1]
    ## ```
    ## ```text
    ## 2.5
    ## ```

  proc rowToWrite*[T](s: var seq[T]): Row[T] = rowOf(s)

  proc `[]`*[T](r: Row[T]; i: int): T {.importjs: "#[#]".}
  proc `[]=`*[T](r: Row[T]; i: int; v: T) {.importjs: "#[#] = #".}
else:
  type Row*[T] = ptr UncheckedArray[T]
    ## The numbers of a seq, for a loop. No index is checked.

  proc rowOf*[T](s: seq[T]): Row[T] {.inline.} =
    ## The row of a seq that is only read, and is not empty: an empty one has no first number.
    ##
    ## ```nim
    ## import nimarray/compat/rows
    ## echo rowOf(@[1.5, 2.5])[1]
    ## ```
    ## ```text
    ## 2.5
    ## ```
    result = cast[ptr UncheckedArray[T]](addr s[0])

  proc rowToWrite*[T](s: var seq[T]): Row[T] {.inline.} =
    ## The row of a seq that is written to, and is not empty.
    ##
    ## ```nim
    ## import nimarray/compat/rows
    ## var numbers = @[1.5, 2.5]
    ## rowToWrite(numbers)[0] = 9.0
    ## echo numbers
    ## ```
    ## ```text
    ## @[9.0, 2.5]
    ## ```
    result = cast[ptr UncheckedArray[T]](addr s[0])

func staysInside*(len, first, n, step: int): bool =
  ## Whether a run of `n` items from `first`, `step` apart, stays in a row of `len` numbers: one
  ## question for a whole run, in place of one for each item. Between its two ends a run cannot
  ## leave.
  ##
  ## ```nim
  ## import nimarray/compat/rows
  ## echo staysInside(6, 0, 3, 2), " ", staysInside(6, 1, 3, 2), " ", staysInside(6, 0, 3, 3)
  ## echo staysInside(6, 5, 6, -1), " ", staysInside(6, 4, 6, -1)
  ## ```
  ## ```text
  ## true true false
  ## true false
  ## ```
  let last = first + (n - 1) * step
  result = n <= 0 or (first >= 0 and first < len and last >= 0 and last < len)
