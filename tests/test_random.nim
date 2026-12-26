## Random numbers: what the referee's values do not say. The values are the referee's business
## (tests/test_referee.nim: NumPy's draws, case by case, on every backend). Here: that a
## generator is a reference, that every draw has the dtype, the shape and the backend it says,
## what fails, and that `shuffle` writes in place.
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc sameInts(a, b: seq[int]): bool =
  result = a.len == b.len
  if result:
    var k = 0
    while k < a.len:
      if a[k] != b[k]: result = false
      k = k + 1

proc sameNumbers(a, b: Array): bool {.canFail.} =
  let x = values(a)
  let y = values(b)
  result = x.dtype == y.dtype and sameInts(x.shape, y.shape)
  if result:
    var k = 0
    while k < x.f.len:
      if x.f[k] != y.f[k]: result = false
      k = k + 1
    k = 0
    while k < x.i.len:
      if x.i[k] != y.i[k]: result = false
      k = k + 1
    k = 0
    while k < x.u.len:
      if x.u[k] != y.u[k]: result = false
      k = k + 1

proc drawTwice(rng: RandomState): Array {.canFail.} =
  discard rng.randomSample(3)
  result = rng.randomSample(3)

proc main() {.canFail.} =
  # NumPy's first numbers, by hand: the referee has thousands, these say what is being tested
  assert randomState(0).randomSample() == 0.5488135039273248
  assert sameInts(toInts(randomState(42).randint(0, 10, 5)), @[6, 3, 7, 4, 6])
  assert sameInts(toInts(randomState(0).permutation(8)), @[6, 2, 1, 7, 3, 0, 5, 4])

  # the same seed, the same numbers; another seed, others
  assert sameNumbers(randomState(7).randomSample(20), randomState(7).randomSample(20))
  assert not sameNumbers(randomState(7).randomSample(20), randomState(8).randomSample(20))
  # the three ways to give a seed agree where they mean the same
  assert sameNumbers(randomState(7).rand(5), randomState(7'u32).rand(5))
  assert not sameNumbers(randomState(7).rand(5), randomState(@[7]).rand(5))     # NumPy's too differ

  # a generator is a reference: a copy of the variable is the same generator, and a
  # procedure that is given one moves it on
  let rng = randomState(3)
  let other = rng
  let first = rng.randomSample(3)
  let second = other.randomSample(3)
  let both = randomState(3).randomSample(6)
  assert sameNumbers(first, both[0 .. 2]) and sameNumbers(second, both[3 .. 5])
  let passed = randomState(3)
  assert sameNumbers(drawTwice(passed), both[3 .. 5])
  # seeding again starts over, and forgets the normal number that was kept
  let again = randomState(5)
  let n1 = again.standardNormal()
  again.seed(5)
  assert again.standardNormal() == n1

  for backend in Backend:
    let r = randomState(1)
    # floats are float64 where the backend has it, of the shape asked for, on the backend asked for
    let a = r.randomSample(@[2, 3], backend)
    assert dtype(a) == fitted(dtFloat64, backend) and sameInts(shape(a), @[2, 3]) and backend(a) == backend
    assert sameInts(shape(r.rand(4, backend)), @[4]) and sameInts(shape(r.rand(2, 5, backend)), @[2, 5])
    assert sameInts(shape(r.randn(@[2, 1, 2], backend)), @[2, 1, 2])
    assert backend(r.normal(0.0, 1.0, 3, backend)) == backend
    assert sameInts(shape(r.uniform(0.0, 1.0, @[0], backend)), @[0])
    assert sameInts(shape(r.exponential(1.0, @[], backend)), @[])
    # every float of randomSample is in [0, 1), every one of uniform in its range
    for x in values(r.randomSample(500, backend)).f: assert x >= 0.0 and x < 1.0
    for x in values(r.uniform(-2.0, 3.0, 500, backend)).f: assert x >= -2.0 and x < 3.0
    # integers have the dtype asked for and stay in the range
    for d in [dtInt8, dtInt16, dtInt32, dtInt64]:
      if not held(d, backend): continue
      let b = r.randint(-5, 6, @[200], d, backend)
      assert dtype(b) == d and backend(b) == backend
      for x in values(b).i: assert x >= -5'i64 and x < 6'i64
    for d in [dtUint8, dtUint16, dtUint32, dtUint64]:
      if not held(d, backend): continue
      let b = r.randint(3, 9, 200, d, backend)
      assert dtype(b) == d
      for x in values(b).u: assert x >= 3'u64 and x < 9'u64
    assert dtype(r.randint(0, 2, 10, dtBool, backend)) == dtBool
    assert sameInts(shape(r.randint(10, @[2, 2], backend = backend)), @[2, 2])
    # a permutation holds each number once, on the backend asked for or the array's own
    let p = r.permutation(50, backend)
    assert dtype(p) == fitted(dtInt64, backend) and backend(p) == backend
    assert sameInts(toInts(sort(p)), toInts(arange(50)))
    let m = reshape(arange(12, backend = backend), @[4, 3])
    let pm = r.permutation(m)
    assert backend(pm) == backend and sameInts(shape(pm), @[4, 3])
    assert toInt(sum(pm)) == 66                                  # the rows moved, nothing was lost
    assert toInt(sum(m[0, _])) == 3                              # and the argument is as it was
    # choices: the shape asked for, no repeats when not replacing, the array's dtype and backend
    let c = r.choice(20, @[2, 5], false, backend)
    assert sameInts(shape(c), @[2, 5]) and backend(c) == backend
    assert size(uniqueValues(c)) == 10
    let letters = asarray(@[1.5, 2.5, 3.5], backend = backend)
    let cl = r.choice(letters, 7)
    assert dtype(cl) == fitted(dtFloat64, backend) and backend(cl) == backend and sameInts(shape(cl), @[7])
    assert sameInts(shape(r.choice(letters)), @[])
    let sure = asarray(@[0.0, 1.0, 0.0], backend = backend)
    assert toFloat(r.choice(letters, sure)) == 2.5               # a probability of 1 is always drawn
    assert sameInts(toInts(r.choice(3, 4, sure)), @[1, 1, 1, 1])

    # shuffle writes in place: every array on the same numbers sees it; a backend that
    # cannot be written to refuses
    let deck = arange(10, backend = backend)
    if has(backend, capIndexed):
      let view = deck[0 .. 9]
      randomState(0).shuffle(deck)
      assert sameInts(toInts(view), toInts(randomState(0).permutation(10)))
      let half = deck[0 .. 4]
      randomState(0).shuffle(half)                               # shuffling a view shuffles that part
      assert toInt(sum(deck)) == 45
    else:
      assert refuses(randomState(0).shuffle(deck))

  # what fails
  assert fails(randomState(-1))
  assert fails(randomState(@[1, -2]))
  let none: seq[int] = @[]
  assert fails(randomState(none))
  let r = randomState(0)
  assert fails(r.randint(5, 5)) and fails(r.randint(7, 3)) and fails(r.randint(0))
  assert fails(r.randint(0, 300, 4, dtUint8)) and fails(r.randint(-1, 3, 4, dtUint8))
  assert fails(r.randint(0, 3, 4, dtBool)) and fails(r.randint(0, 3, 4, dtFloat64))
  assert fails(r.randomSample(@[2, -1]))
  assert fails(r.normal(0.0, -1.0)) and fails(r.exponential(-1.0))
  assert fails(r.uniform(-1.0e308, 1.0e308))                     # a range that is not finite
  assert fails(r.permutation(-1)) and fails(r.permutation(asarray(3.0)))
  assert fails(r.choice(0)) and fails(r.choice(3, 4, replace = false))
  assert fails(r.choice(3, asarray(@[0.5, 0.5])))                # two probabilities for three
  assert fails(r.choice(2, asarray(@[0.5, 0.6])))                # they do not sum to 1
  assert fails(r.choice(2, asarray(@[1.5, -0.5])))
  assert fails(r.choice(3, 2, asarray(@[1.0, 0.0, 0.0]), replace = false))   # one above 0, two asked
  assert fails(r.choice(reshape(arange(4), @[2, 2]), 2))
  # a draw that failed drew nothing
  let before = randomState(9)
  assert fails(before.randint(0, 300, 4, dtUint8))
  assert before.randomSample() == randomState(9).randomSample()

when failuresCanBeCaught:
  try:
    main()
  except ArrayError as e:
    assert false, "the test failed where it should not: " & e.msg
else:
  main()
