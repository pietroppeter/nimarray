## Internal: the numbers of a buffer, one after the other in memory, with one owner. A compatibility module
## (decision 0006), because what holds them differs. On JavaScript they are a seq. On C, for Nim 2 and for Nimony, they
## are a piece of memory and its length, where a seq would do but for one thing: the numbers of a seq
## come after a header of its own, so a seq can never stand on memory that somebody else has made, such as an array of C
## or of NumPy. These can (`borrowedNumbers`), and then whoever made the memory is told when nobody reads it any more.
import rows, failing, handing
include canfail

when defined(js):
  type Numbers*[T] = seq[T]
    ## The numbers of a buffer.

  proc newNumbers*[T](n: int; zeros = false): Numbers[T] =
    ## Numbers for the caller to write, every one; or zeros.
    ##
    ## ```nim
    ## import nimarray/compat/numbers
    ## echo newNumbers[float](3).len
    ## ```
    ## ```text
    ## 3
    ## ```
    # Not `= unwritten[T](n, zeros)`: JavaScript code made by Nim would copy what has just been made, item by item.
    hand(result, unwritten[T](n, zeros))

  proc noNumbers*[T](): Numbers[T] = @[]
    ## The numbers of an array that has none.
    ##
    ## ```nim
    ## import nimarray/compat/numbers
    ## echo noNumbers[float]().len
    ## ```
    ## ```text
    ## 0
    ## ```
else:
  when defined(nimony):
    import std/assertions          # `assert` lives there

  type
    Release* = proc (owner: pointer) {.cdecl, raises: [].}
      ## What to call when memory that was borrowed is not read any more.

    Numbers*[T] = object
      ## The numbers of a buffer. They are never copied by accident: it does not compile.
      first: Row[T]
      count: int
      lent: bool               # the memory is somebody else's, who is told when it is not read any more
      release: Release
      owner: pointer

  proc nobody(owner: pointer) {.cdecl, raises: [].} = discard

  proc `=wasMoved`*[T](x: var Numbers[T]) {.inline.} =
    x.count = 0
    x.lent = false
  proc `=destroy`*[T](x: Numbers[T]) =
    if x.lent: x.release(x.owner)
    elif x.count > 0:
      when defined(nimony): dealloc(cast[pointer](x.first))
      else: deallocShared(x.first)
  proc `=copy`*[T](dest: var Numbers[T]; source: Numbers[T]) {.error.}
  proc `=dup`*[T](x: Numbers[T]): Numbers[T] {.error.}

  const nowhere = 8            # the address of no numbers at all, never read (`rows.nim` has the same)

  proc noNumbers*[T](): Numbers[T] {.inline.} =
    result = Numbers[T](first: cast[Row[T]](nowhere), count: 0, lent: false, release: nobody, owner: cast[pointer](nowhere))

  proc newNumbers*[T](n: int; zeros = false): Numbers[T] {.inline, canFail.} =
    let bytes = n * sizeof(T)
    var place = nowhere
    if n > 0:
      when defined(nimony): place = (if zeros: cast[int](alloc0(bytes)) else: cast[int](alloc(bytes)))
      else: place = (if zeros: cast[int](allocShared0(bytes)) else: cast[int](allocShared(bytes)))
      if place == 0: fail("no memory for " & $n & " numbers")
    result = Numbers[T](first: cast[Row[T]](place), count: n, lent: false, release: nobody, owner: cast[pointer](nowhere))

  proc borrowedNumbers*[T](first: pointer; n: int; release: Release; owner: pointer): Numbers[T] =
    ## Numbers that are already there, at `first`: nothing is copied. `release(owner)` is called when nobody reads them
    ## any more.
    result = Numbers[T](first: (if n > 0: cast[Row[T]](first) else: cast[Row[T]](nowhere)), count: n, lent: true,
                        release: release, owner: owner)

  proc len*[T](x: Numbers[T]): int {.inline.} = x.count
    ## How many there are.
  proc rowOf*[T](x: Numbers[T]): Row[T] {.inline.} = x.first
    ## The row of numbers that are only read.
  proc rowToWrite*[T](x: var Numbers[T]): Row[T] {.inline.} = x.first
    ## The row of numbers that are written to.
  proc `[]`*[T](x: Numbers[T]; i: int): T {.inline.} =
    ## One number, for a place that is not in a loop.
    assert i >= 0 and i < x.count
    x.first[i]
  proc `[]=`*[T](x: var Numbers[T]; i: int; v: T) {.inline.} =
    assert i >= 0 and i < x.count
    x.first[i] = v

template at*[T](x: Numbers[T]; i: int): pointer =
  ## The address of one number.
  cast[pointer](addr rowOf(x)[i])
