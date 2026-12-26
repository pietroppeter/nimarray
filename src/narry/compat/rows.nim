## Internal: a row of numbers as a loop reads it: the numbers of a seq, with nothing between the loop and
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
    ## import narry/compat/rows
    ## echo rowOf(@[1.5, 2.5])[1]
    ## ```
    ## ```text
    ## 2.5
    ## ```

  proc rowToWrite*[T](s: var seq[T]): Row[T] = rowOf(s)

  proc `[]`*[T](r: Row[T]; i: int): T {.importjs: "#[#]".}
  proc `[]=`*[T](r: Row[T]; i: int; v: T) {.importjs: "#[#] = #".}

  proc asPlace*(x: int): int {.importjs: "(#|0)".}
    ## `x`, a place in a row or a length, said to be a whole number. JavaScript has one kind of number, and an engine works out by itself which
    ## ones are whole. It loses count when a place has been through an object or a division, keeps it as a fraction, and turns it back into
    ## a place for every item of a loop. So a loop says it once, before it starts.

  proc holes[T](s: seq[T]; n: int) {.importjs: "# = new Array(#)".}

  proc unwritten*[T](n: Natural; zeros = false): seq[T] =
    ## A seq of `n` numbers that the caller is about to write, every one: on C they are whatever
    ## was in memory, on JavaScript they are holes, and either saves a walk to make them zeros.
    ## `zeros` asks for zeros.
    ##
    ## ```nim
    ## import narry/compat/rows
    ## echo unwritten[float](3).len
    ## ```
    ## ```text
    ## 3
    ## ```
    # Not `result = newSeq[T](n)`, nor an `if` that gives a seq: JavaScript code made by Nim copies
    # a seq that comes from a call into a variable, item by item.
    if zeros: newSeq(result, n)
    else:
      result.holes(n)
      # An engine stores numbers with a fraction, small whole numbers and everything else in
      # three ways, and moves the whole array when a value of another way comes in: the first
      # item says which one it will be.
      if n > 0: rowOf(result)[0] = (when T is SomeFloat: T(0.5) else: default(T))
else:
  template asPlace*(x: int): int = x
    ## A place in a row, as it is: only JavaScript has to be told that it is whole.

  proc unwritten*[T](n: int; zeros = false): seq[T] {.inline.} =
    result = newSeqUninit[T](n)
    if zeros and n > 0:
      zeroMem(addr result[0], n * sizeof(T))

  type Row*[T] = ptr UncheckedArray[T]
    ## The numbers of a seq, for a loop. No index is checked.

  const nowhere = 8       # an address that is not nil, which Nimony asks for, and is never read

  proc rowOf*[T](s: seq[T]): Row[T] {.inline.} =
    ## The row of a seq that is only read. An empty seq has no first number, and its row is
    ## nowhere: there is nothing in it to read.
    ##
    ## ```nim
    ## import narry/compat/rows
    ## echo rowOf(@[1.5, 2.5])[1]
    ## ```
    ## ```text
    ## 2.5
    ## ```
    result = (if s.len == 0: cast[ptr UncheckedArray[T]](nowhere) else: cast[ptr UncheckedArray[T]](addr s[0]))

  proc rowToWrite*[T](s: var seq[T]): Row[T] {.inline.} =
    ## The row of a seq that is written to.
    ##
    ## ```nim
    ## import narry/compat/rows
    ## var numbers = @[1.5, 2.5]
    ## rowToWrite(numbers)[0] = 9.0
    ## echo numbers
    ## ```
    ## ```text
    ## @[9.0, 2.5]
    ## ```
    result = (if s.len == 0: cast[ptr UncheckedArray[T]](nowhere) else: cast[ptr UncheckedArray[T]](addr s[0]))

when not defined(js):
  proc asBytes*(r: Row[bool]): Row[uint8] {.inline.} = cast[Row[uint8]](r)
    ## A row of bools as the bytes they are, 1 for true and 0 for false.

func staysInside*(len, first, n, step: int): bool =
  ## Whether a run of `n` items from `first`, `step` apart, stays in a row of `len` numbers: one
  ## question for a whole run, in place of one for each item. Between its two ends a run cannot
  ## leave.
  ##
  ## ```nim
  ## import narry/compat/rows
  ## echo staysInside(6, 0, 3, 2), " ", staysInside(6, 1, 3, 2), " ", staysInside(6, 0, 3, 3)
  ## echo staysInside(6, 5, 6, -1), " ", staysInside(6, 4, 6, -1)
  ## ```
  ## ```text
  ## true true false
  ## true false
  ## ```
  let last = first + (n - 1) * step
  result = n <= 0 or (first >= 0 and first < len and last >= 0 and last < len)
