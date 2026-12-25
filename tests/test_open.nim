## The set of backends is open when a program is built (decision 0037): a backend's own array
## in and out of an `Array`, and, when the tests are built with the backend of tests/outside
## (`--path:tests/outside -d:nimarrayBackends=tally`), that backend beside the library's own.
import std/assertions
import nimarray
import nimarray/compat/cpubackend
when declared(bkTally):
  import tally

include nimarray/compat/canfail

proc main() {.canFail.} =
  # a backend's own array: out with `own`, back with `asarray`, and nothing is copied
  let a = asarray(@[1.0, 2.0, 3.0])
  let inside = own(a, CpuArray)
  assert shape(inside) == @[3] and sharesMemory(asarray(inside), a)
  assert fails(own(to(a, bkTape), CpuArray))
  # the names follow the list: the library's own first, in their order
  assert ord(bkCpu) == 0 and ord(bkTape) == 1 and name(bkCpu) == "cpu" and name(bkTape) == "tape"
  var count = 0
  for backend in Backend: count = count + 1
  when declared(bkTally):
    assert count == 3 and ord(bkTally) == 2 and name(bkTally) == "tally"
    assert has(bkTally, capIndexed) and has(bkTally, capViews) and has(bkTally, capMultiplied)
    let t = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTally)
    assert backend(t) == bkTally and backend(t + t) == bkTally and $(t + t) == "[2.0, 4.0, 6.0]"
    # what only this backend has: the tally of the requests that made an array
    assert own(t, TallyArray).asked == 0
    assert own(t + t, TallyArray).asked == 1          # one request: an addition
    assert own(sum(t), TallyArray).asked == 1         # one request: a reduction
    assert own(t[1 .. 2], TallyArray).asked == 1      # one request: a slice
    assert own(mean(t), TallyArray).asked > own(sum(t), TallyArray).asked
    # it is a backend like the others: no mixing, a move by name, a view that shares
    assert fails(t + a) and fails(own(a, TallyArray))
    assert backend(to(a, bkTally)) == bkTally and toFloat(item(to(sum(t), bkCpu), newSeq[int](0))) == 6.0
    assert sharesMemory(t[0 .. 1], t)
    var w = copy(t)
    w[0] = 7.0
    assert $w == "[7.0, 2.0, 3.0]" and $t == "[1.0, 2.0, 3.0]"
  elif not defined(nimarrayBackends):
    assert count == 2

try:
  main()
except ArrayError as e:
  assert false, e.msg
