## How many pieces of memory an operation on a small array asks for: on ten numbers they are most of
## the time, and a needless copy of a shape changes no value, so nothing else would notice it.
## Nim counts them with `-d:nimAllocStats`, which `tests/all.nim.cfg` turns on; elsewhere (on
## JavaScript, on Nimony) this file has nothing to run.
when defined(nimAllocStats) and not defined(js) and not defined(nimony):
  import nimarray
  import std/strutils

  proc asked(): int =
    ## The pieces asked for so far: Nim keeps the count, and only prints it.
    parseInt(($getAllocStats()).split("allocCount: ")[1].split(',')[0])

  template atMost(pieces: int; e: untyped) =
    block:
      discard e
      let first = asked()
      let before = asked()           # reading the count asks for a few pieces too
      let answer = e
      let took = asked() - before - (before - first)
      doAssert took <= pieces, astToStr(e) & " asks for " & $took & " pieces of memory, " & $pieces & " expected"
      discard answer

  proc check() =
    let a = asarray(@[1.0, 2.0, 3.0, 4.0])
    let t = reshape(arange(12.0), @[3, 4])
    # A new array is six: the array, the backend's, its shape, its strides, the buffer, the
    # numbers. A view is the first four. The rest is what the way there costs.
    atMost 6: -a
    atMost 6: sqrt(a)
    atMost 7: a + a
    atMost 8: a * a + a              # the second operation writes over the first
    atMost 16: a + 1.0               # with an array made for the number
    atMost 16: a < 3.0
    atMost 18: sum(a)
    atMost 5: t[1]
    atMost 5: t[_, 1]
    atMost 7: t[1, 2]
    atMost 8: a[1 .. 2]
    atMost 8: t.T
  # a backend from outside may ask for more
  when not defined(nimarrayBackends): check()
