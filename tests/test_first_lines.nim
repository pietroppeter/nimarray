## The lines a user types first: a list in plain brackets wherever a list goes, a backend without a
## dtype before it, and `like`, which takes both from another array (decision 0094).
import nimarray
import std/assertions
when defined(nimony): import std/syncio
include nimarray/compat/canfail

template says(a: Array; text: string; d: DType; b: Backend = bkCpu) =
  block:
    let x = a
    assert $x == text, $x
    assert dtype(x) == d, $x
    assert backend(x) == b, $x

template lies(a: Array; text: string) =
  block:
    let x = a
    assert $x == text, $x

proc lists() {.canFail.} =
  says asarray([1.0, 2.0]), "[1.0, 2.0]", dtFloat64
  says asarray(@[1.0, 2.0]), "[1.0, 2.0]", dtFloat64
  says asarray([1, 2]), "[1, 2]", dtInt64
  says asarray([true, false]), "[true, false]", dtBool
  says asarray([1 + 2'j]), $asarray(@[1 + 2'j]), dtComplex128
  # as deep as the array has axes, and a seq and a list in brackets mixed
  says asarray([[1.0, 2.0], [3.0, 4.0]]), "[[1.0, 2.0], [3.0, 4.0]]", dtFloat64
  says asarray(@[[1, 2], [3, 4], [5, 6]]), "[[1, 2], [3, 4], [5, 6]]", dtInt64
  says asarray([@[1, 2], @[3, 4]]), "[[1, 2], [3, 4]]", dtInt64
  says asarray([[[1, 2], [3, 4]]]), "[[[1, 2], [3, 4]]]", dtInt64
  assert shape(asarray([[[[[1], [2]]]]])) == @[1, 1, 1, 2, 1]
  # nothing in it: the type says how deep it is
  let none: seq[float] = @[]
  let noRow: seq[seq[int]] = @[]
  let noTable: seq[seq[seq[bool]]] = @[]
  assert shape(asarray(none)) == @[0]
  assert shape(asarray(noRow)) == @[0, 0]
  assert dtype(asarray(noTable)) == dtBool
  assert shape(asarray(@[none, none])) == @[2, 0]
  # not a rectangle, at any depth
  assert fails(asarray(@[@[1, 2, 3], @[4, 5]]))
  assert fails(asarray(@[@[@[1], @[2]], @[@[3]]]))
  assert fails(asarray(@[@[@[1], @[2]], @[@[3], @[4, 5]]]))

proc numbers() {.canFail.} =
  # a list takes the dtype it is given, or fails: as one number does, and as in NumPy 2
  says asarray([1, 2], dtFloat32), "[1.0, 2.0]", dtFloat32
  says asarray([1, 2], dtUint8), "[1, 2]", dtUint8
  says asarray([0, 2], dtBool), "[false, true]", dtBool
  says asarray([true, false], dtFloat64), "[1.0, 0.0]", dtFloat64
  says asarray([1, 2], dtComplex64), $asarray(@[1 + 0'j, 2 + 0'j], dtComplex64), dtComplex64
  assert fails(asarray([1, 300], dtInt8))
  assert fails(asarray([1, -1], dtUint8))
  assert fails(asarray([1.5], dtInt64))
  assert fails(asarray(@[@[1], @[300]], dtInt8))

proc places() {.canFail.} =
  # a dtype, a backend, or both, by place and by name
  for b in [bkCpu, bkTape]:
    says asarray([1.0], b), "[1.0]", dtFloat64, b
    says asarray([1.0], backend = b), "[1.0]", dtFloat64, b
    says asarray([1.0], dtype = dtFloat32), "[1.0]", dtFloat32
    says asarray([1.0], dtFloat32, b), "[1.0]", dtFloat32, b
    says asarray([1.0], dtype = dtFloat32, backend = b), "[1.0]", dtFloat32, b
    says asarray([1.0], backend = b, dtype = dtFloat32), "[1.0]", dtFloat32, b
    says asarray([[1, 2]], dtFloat32, backend = b), "[[1.0, 2.0]]", dtFloat32, b
    says asarray(2.0, b), "2.0", dtFloat64, b
    says asarray(2, backend = b), "2", dtInt64, b
    says asarray(true, b), "true", dtBool, b
    says asarray(2, dtype = dtFloat32, backend = b), "2.0", dtFloat32, b
    says zeros([2], b), "[0.0, 0.0]", dtFloat64, b
    says zeros(2, b), "[0.0, 0.0]", dtFloat64, b
    says zeros(2, backend = b), "[0.0, 0.0]", dtFloat64, b
    says zeros([1, 2], backend = b), "[[0.0, 0.0]]", dtFloat64, b
    says zeros([2], dtype = dtInt8), "[0, 0]", dtInt8
    says zeros([2], dtInt8, backend = b), "[0, 0]", dtInt8, b
    says zeros([2], dtype = dtInt8, backend = b), "[0, 0]", dtInt8, b
    says ones([2], backend = b), "[1.0, 1.0]", dtFloat64, b
    says ones([2], dtype = dtInt8), "[1, 1]", dtInt8
    says ones(2, b), "[1.0, 1.0]", dtFloat64, b
    says empty([2], backend = b), "[0.0, 0.0]", dtFloat64, b
    says full([2], 7, b), "[7, 7]", dtInt64, b
    says full([2], 7, backend = b), "[7, 7]", dtInt64, b
    says full([2], 7, dtype = dtFloat32), "[7.0, 7.0]", dtFloat32
    says full([2], 0.5, dtype = dtFloat32, backend = b), "[0.5, 0.5]", dtFloat32, b
    says full([2], fillValue = true, backend = b), "[true, true]", dtBool, b
    says arange(3, b), "[0, 1, 2]", dtInt64, b
    says arange(3, backend = b), "[0, 1, 2]", dtInt64, b
    says arange(3, dtype = dtInt8, backend = b), "[0, 1, 2]", dtInt8, b
    says arange(1, 3, backend = b), "[1, 2]", dtInt64, b
    says arange(3.0, b), "[0.0, 1.0, 2.0]", dtFloat64, b

proc beside() {.canFail.} =
  for b in [bkCpu, bkTape]:
    let x = asarray([0.5, 1.5], dtFloat32, b)
    says asarray([1.0, 2.0], like = x), "[1.0, 2.0]", dtFloat32, b
    says asarray([[1, 2]], like = x), "[[1.0, 2.0]]", dtFloat32, b
    says asarray(3, like = x), "3.0", dtFloat32, b
    says asarray(3.5, like = x), "3.5", dtFloat32, b
    says asarray(true, like = x), "1.0", dtFloat32, b
    says asarray(arange(2), like = x), "[0.0, 1.0]", dtFloat32, b
    says zeros([1, 2], like = x), "[[0.0, 0.0]]", dtFloat32, b
    says zeros(2, like = x), "[0.0, 0.0]", dtFloat32, b
    says ones([2], like = x), "[1.0, 1.0]", dtFloat32, b
    says ones(2, like = x), "[1.0, 1.0]", dtFloat32, b
    says empty([2], like = x), "[0.0, 0.0]", dtFloat32, b
    says full([2], 7, like = x), "[7.0, 7.0]", dtFloat32, b
    says full([2], fillValue = 0.5, like = x), "[0.5, 0.5]", dtFloat32, b
    says arange(2, like = x), "[0.0, 1.0]", dtFloat32, b
    says arange(1, 3, like = x), "[1.0, 2.0]", dtFloat32, b
    says arange(0.0, 1.0, 0.5, like = x), "[0.0, 0.5]", dtFloat32, b
    says linspace(0.0, 1.0, 3, like = x), "[0.0, 0.5, 1.0]", dtFloat32, b
    says eye(2, like = x), "[[1.0, 0.0], [0.0, 1.0]]", dtFloat32, b
    says eye(1, 2, k = 1, like = x), "[[0.0, 1.0]]", dtFloat32, b
  # an array already there is itself
  let x = arange(3)
  assert sharesMemory(x, asarray(x, like = x))
  # and nothing is lost on the way
  assert fails(asarray([1.5], like = x))
  assert fails(asarray(1.5, like = x))

proc shapesAndAxes() {.canFail.} =
  let a = reshape(arange(6), [2, 3])
  lies a, "[[0, 1, 2], [3, 4, 5]]"
  lies reshape(a, [3, -1]), "[[0, 1], [2, 3], [4, 5]]"
  lies reshape(a, [3, 2], copy = true), "[[0, 1], [2, 3], [4, 5]]"
  lies reshape(a, shape = [3, 2], copy = true), "[[0, 1], [2, 3], [4, 5]]"
  lies permuteDims(a, [1, 0]), "[[0, 3], [1, 4], [2, 5]]"
  lies permuteDims(a, axes = [1, 0]), "[[0, 3], [1, 4], [2, 5]]"
  lies broadcastTo(arange(2), [2, 2]), "[[0, 1], [0, 1]]"
  lies sum(a, axis = [0, 1]), "15"
  lies sum(a, [0, 1]), "15"
  lies sum(a, axis = [0, 1], keepdims = true), "[[15]]"
  lies sum(a, axis = [0], dtype = dtInt32), "[3, 5, 7]"
  lies sum(a, axis = [0], dtype = dtInt32, keepdims = true), "[[3, 5, 7]]"
  lies prod(a, axis = [0, 1]), "0"
  lies prod(a, axis = [0], keepdims = true), "[[0, 4, 10]]"
  lies max(a, axis = [0, 1]), "5"
  lies max(a, axis = [1], keepdims = true), "[[2], [5]]"
  lies min(a, axis = [0, 1]), "0"
  lies min(a, axis = [1], keepdims = true), "[[0], [3]]"
  lies any(a, axis = [0, 1]), "true"
  lies any(a, axis = [0], keepdims = true), "[[true, true, true]]"
  lies all(a, axis = [0, 1]), "false"
  lies all(a, axis = [0], keepdims = true), "[[false, true, true]]"
  lies mean(a, axis = [0, 1]), "2.5"
  lies mean(a, axis = [1], keepdims = true), "[[1.0], [4.0]]"
  lies variance(a, axis = [0], correction = 0.0), "[2.25, 2.25, 2.25]"
  lies std(a, axis = [0], keepdims = true), "[[1.5, 1.5, 1.5]]"
  lies countNonzero(a, axis = [0, 1]), "5"
  lies countNonzero(a, axis = [1], keepdims = true), "[[2], [3]]"
  lies flip(a, axis = [0, 1]), "[[5, 4, 3], [2, 1, 0]]"
  lies moveaxis(a, [0, 1], [1, 0]), "[[0, 3], [1, 4], [2, 5]]"
  lies roll(a, [1, 1], axis = [0, 1]), "[[5, 3, 4], [2, 0, 1]]"
  lies roll(a, 1, axis = [0, 1]), "[[5, 3, 4], [2, 0, 1]]"
  lies tile(arange(2), [2, 1]), "[[0, 1], [0, 1]]"
  lies take(arange(5), [3, 1]), "[3, 1]"
  lies take(a, [2, 0], axis = 1), "[[2, 0], [5, 3]]"
  lies tensordot(a, a, axes = ([0, 1], [0, 1])), "55"
  lies tensordot(a, a, axes = (@[0, 1], @[0, 1])), "55"
  # no axes at all
  let empty: seq[int] = @[]
  lies reshape(asarray([7]), []), "7"
  lies reshape(asarray([7]), empty), "7"
  lies full([], 7), "7"

proc randomly() {.canFail.} =
  assert shape(randomState(0).rand([2, 3])) == @[2, 3]
  assert shape(randomState(0).normal(0.0, 1.0, [2, 3])) == @[2, 3]
  assert shape(randomState(0).normal(0.0, 1.0, size = [2, 3], backend = bkTape)) == @[2, 3]
  assert shape(randomState(0).randint(0, 9, [2, 3], dtype = dtInt32)) == @[2, 3]
  assert shape(randomState(0).randint(0, 9, size = [2, 3], backend = bkTape)) == @[2, 3]
  assert shape(randomState(0).choice(5, [2, 2], replace = false)) == @[2, 2]
  assert shape(randomState(0).choice(5, size = [2, 2], backend = bkTape)) == @[2, 2]
  assert shape(randomState(0).choice(arange(5), [2, 2], replace = false)) == @[2, 2]
  assert shape(randomState(0).choice(arange(2), size = [2, 2], p = asarray([0.5, 0.5]))) == @[2, 2]
  assert shape(randomState(0).uniform(0.0, 1.0, size = [2], backend = bkTape)) == @[2]
  assert shape(randomState(0).randomSample(size = [2], backend = bkTape)) == @[2]
  assert shape(randomState(0).standardNormal(size = [2], backend = bkTape)) == @[2]
  assert shape(randomState(0).exponential(1.0, size = [2], backend = bkTape)) == @[2]
  lies randomState([1, 2]).rand([2]), $randomState(@[1, 2]).rand(2)

proc check() {.canFail.} =
  lists()
  numbers()
  places()
  beside()
  shapesAndAxes()
  randomly()

when failuresCanBeCaught:
  try: check()
  except ArrayError as e: quit "test_first_lines: " & e.msg
else: check()
echo "first lines: ok"
