## One array type, two backends (decision 0015): what is the same on both, what only one has,
## and what fails. The values are the referee's business (tests/test_referee.nim).
import std/assertions
import nimarray
import nimarray/concepts
import nimarray/backends/[cpu, tape]

# the concepts, checked where a reader can see it: a generic over each, used with each backend
proc isStored[B: Stored](a: B): bool = true
proc isElementwise[B: Elementwise](a: B): bool = true
proc isIndexed[B: Indexed](a: B): bool = true
proc isViewed[B: Viewed](a: B): bool = true
assert isStored(emptyCpuArray()) and isElementwise(emptyCpuArray()) and isIndexed(emptyCpuArray())
assert isViewed(emptyCpuArray())
assert isStored(default(TapeArray)) and isElementwise(default(TapeArray))
# a type of our own that has only what `Stored` asks, one requirement at a time
type Bare = object
  n: int
proc dtype(a: Bare): DType = dtBool
proc shape(a: Bare): seq[int] = @[a.n]
proc load(a: var Bare; v: Values) = a.n = len(v)
proc values(a: Bare): Values = emptyValues(dtBool, @[0])
proc copy(a: Bare): Bare = a
assert isStored(Bare(n: 3))

include nimarray/compat/canfail

# On Nimony a procedure that can fail says so, and a call to it sits in a `try`: so the rest
# of the test is a procedure, called once at the end.
proc main() {.canFail.} =
  for backend in Backend:
    # the same program on each backend: the functions do not name one
    let a = asarray(@[1.0, 4.0, 9.0], dtFloat64, backend)
    let b = asarray(@[1, 2, 3], dtInt32, backend)
    let c = sqrt(a) + b
    assert backend(c) == backend
    assert dtype(c) == dtFloat64            # int32 with float64: NumPy's answer
    assert shape(c).len == 1 and shape(c)[0] == 3
    let v = values(c)
    assert v.f[0] == 2.0 and v.f[1] == 4.0 and v.f[2] == 6.0
    # a comparison is an array of bools
    let d = less(a, c)
    assert dtype(d) == dtBool and values(d).i[0] == 1 and values(d).i[2] == 0
    # a function does not change its inputs (decision 0014)
    assert values(a).f[1] == 4.0 and values(b).i[2] == 3
    # int8 wraps around, as NumPy's does
    let w = asarray(@[127, -128], dtInt8, backend) + asarray(@[1, -1], dtInt8, backend)
    assert values(w).i[0] == -128 and values(w).i[1] == 127
    # two shapes broadcast, on every backend
    let one = asarray(@[10.0], dtFloat64, backend)
    assert values(a + one).f[2] == 19.0 and values(one + a).f[0] == 11.0
    # what fails: two shapes that do not broadcast, a dtype a function is not defined for, and
    # uint64 with a signed integer (decision 0012)
    assert fails(a + asarray(@[1.0, 2.0], dtFloat64, backend))
    assert fails(sqrt(b))
    assert fails(asarray(@[1], dtUint64, backend) + asarray(@[1], dtInt64, backend))

  # capabilities: the tape is neither indexed nor viewed, the CPU backend is both
  assert has(bkCpu, capIndexed) and not has(bkTape, capIndexed)
  assert has(bkCpu, capViews) and not has(bkTape, capViews)
  assert has(bkCpu, capElementwise) and has(bkTape, capElementwise)
  var t = asarray(@[1.0, 2.0, 3.0])
  assert toFloat(item(t, @[1])) == 2.0
  setItem(t, @[1], scalar(20.0))
  assert values(t).f[1] == 20.0
  assert fails(item(t, @[3]))
  var onTape = to(t, bkTape)
  assert backend(onTape) == bkTape and values(onTape).f[1] == 20.0
  assert fails(item(onTape, @[0])) and refuses(setItem(onTape, @[0], scalar(1.0)))
  assert fails(reshape(onTape, @[3, 1])) and fails(slice(onTape, 0, 1)) and fails(strides(onTape))
  assert fails(permuteDims(onTape, @[0])) and fails(broadcastTo(onTape, @[2, 3]))
  assert not onTape.writeable and not sharesMemory(onTape, onTape)
  assert values(copy(onTape)).f[1] == 20.0
  # two backends in one call: an error with a clear message, not a silent move
  assert fails(t + onTape)
  assert values(t + to(onTape, bkCpu)).f[1] == 40.0

try:
  main()
except ArrayError as e:
  assert false, e.msg
