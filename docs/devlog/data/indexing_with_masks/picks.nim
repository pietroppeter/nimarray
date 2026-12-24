## A try-out of indexing with arrays, for the proposed decision 0048: a mask, an array of
## integers and the ellipsis between nimarray's brackets. It is not in the library: it is
## written over the library's public functions, so no backend knows about it. Kept simple:
## the write through an array of integers goes one item at a time.
##
## `formulas_try.nim` imports it; both run on Nim 2, on Nimony and on JavaScript.
import nimarray except `[]`, `[]=`, toIndex, `…`, ellipsis
from nimarray/brackets import nil
include nimarray/compat/canfail

type
  PickKind = enum pkIndex, pkRest, pkArray

  Pick* = object
    ## What stands between the brackets: one of the library's indices, the ellipsis, or an
    ## array (a list with one item, since a reference is never nil on Nimony).
    kind: PickKind
    index: Index
    by: seq[Array]

  Rest* = object
    ## The type of the ellipsis.
    n: int

const
  … * = Rest(n: 0)
    ## All the axes not named. `…` is one character, and to Nim an identifier like any other.
  ellipsis* = Rest(n: 0)
    ## The same in letters, for a plain keyboard.

var asked* {.threadvar.}: int
  ## How many times the numbers had to be known to go on: what a backend that records must
  ## run its recording for, before the answer is read.

# the library's indices, as they are; its own `toIndex` of an array takes one integer only
proc toIndex*(i: int): Index = brackets.toIndex(i)
proc toIndex*(i: BackwardsIndex): Index = brackets.toIndex(i)
proc toIndex*(i: HSlice[int, int]): Index = brackets.toIndex(i)
proc toIndex*(i: HSlice[int, BackwardsIndex]): Index = brackets.toIndex(i)
proc toIndex*(i: HSlice[BackwardsIndex, BackwardsIndex]): Index = brackets.toIndex(i)
proc toIndex*(i: HSlice[BackwardsIndex, int]): Index = brackets.toIndex(i)
when not defined(nimony):   # Nimony finds the one beside the type `Index` by itself
  proc toIndex*(i: Index): Index = brackets.toIndex(i)
proc toIndex*(m: Array): Pick = Pick(kind: pkArray, index: wholeAxis, by: @[m])
proc toIndex*(l: seq[int]): Pick {.canFail.} = Pick(kind: pkArray, index: wholeAxis, by: @[asarray(l)])
proc toIndex*(r: Rest): Pick = Pick(kind: pkRest, index: wholeAxis, by: @[])
proc pick*(i: Index): Pick = Pick(kind: pkIndex, index: i, by: @[])
proc pick*(p: Pick): Pick = p

proc isMask(a: Array): bool = dtype(a) == dtBool

proc covers(p: Pick): int =
  ## How many axes of the array an entry uses up.
  result = 1
  if p.kind == pkIndex and p.index.kind == ikNewAxis: result = 0
  if p.kind == pkArray and isMask(p.by[0]): result = ndim(p.by[0])

proc spelledOut(a: Array; picks: openArray[Pick]): seq[Pick] {.canFail.} =
  ## The ellipsis replaced by the whole axes it stands for.
  result = @[]
  var used = 0
  var dots = 0
  for p in picks:
    if p.kind == pkRest: dots = dots + 1
    else: used = used + covers(p)
  if dots > 1: fail("two ellipses between the brackets")
  for p in picks:
    if p.kind == pkRest:
      var k = ndim(a) - used
      while k > 0:
        result.add pick(wholeAxis)
        k = k - 1
    else: result.add p

proc merged(a: Array; axis, count: int): Array {.canFail.} =
  ## `count` axes from `axis` on, made one.
  var s: seq[int] = @[]
  var k = 0
  var n = 1
  for d in shape(a):
    if k == axis and count == 0: s.add 1
    if k >= axis and k < axis + count:
      n = n * d
      if k == axis + count - 1: s.add n
    else: s.add d
    k = k + 1
  result = reshape(a, s)

proc whereTrue(m: Array): Array {.canFail.} =
  ## The positions of a mask's trues, the mask read as one row. The one place that needs the
  ## numbers: how many positions there are is not known without them.
  asked = asked + 1
  let flat = if ndim(m) == 1: m else: reshape(m, @[-1])
  result = nonzero(flat)[0]

proc onto(m, a: Array): Array {.canFail.} =
  ## A list written between the brackets, on the backend of the array it indexes.
  result = if backend(m) == backend(a): m else: asarray(values(m), backend(a))

proc refuseApart(picks: seq[Pick]) {.canFail.} =
  ## Fails when an array and another array, or a number, have an axis kept between them: it is
  ## where NumPy puts the new axis first (NEP 21).
  var arrays = false
  for p in picks:
    if p.kind == pkArray: arrays = true
  if not arrays: return
  var last = -1
  var k = 0
  for p in picks:
    if p.kind == pkArray or p.index.kind == ikOne:
      if last >= 0 and last != k - 1:
        fail("an array between the brackets, and a kept axis before the next index: take them one after the other")
      last = k
    k = k + 1

proc read*(a: Array; picks: openArray[Pick]): Array {.canFail.} =
  ## What `a[...]` reads. Numbers, ranges, `_` and `newaxis` go to the library's `index`; an
  ## array is a `take` along its own axis, which stays where it is.
  var basic: seq[Index] = @[]
  var arrays: seq[Array] = @[]   # side by side
  var at = 0                     # the axis where they start, once `basic` is applied
  var covered = 0                # how many axes they take
  var axis = 0
  let all = spelledOut(a, picks)
  refuseApart(all)
  for p in all:
    if p.kind == pkArray:
      if arrays.len == 0: at = axis
      let n = covers(p)
      arrays.add onto(p.by[0], a)
      var k = 0
      while k < n:
        basic.add wholeAxis
        k = k + 1
      covered = covered + n
      axis = axis + n
    else:
      basic.add p.index
      if p.index.kind != ikOne: axis = axis + 1
  result = index(a, basic)
  if arrays.len == 0: return result
  let s = shape(result)
  if arrays.len == 1:
    let m = arrays[0]
    if isMask(m):
      var k = 0
      for d in shape(m):
        if d != s[at + k]: fail("a mask of length " & $d & " on an axis of length " & $s[at + k])
        k = k + 1
      return take(merged(result, at, covered), whereTrue(m), at)
    return take(result, m, at)
  # several arrays of integers side by side: one item for each place they agree on
  for m in arrays:
    if isMask(m): fail("a mask beside another array: take them one after the other")
  var places = arrays[0]
  var k = 1
  while k < arrays.len:
    places = places * s[at + k] + arrays[k]
    k = k + 1
  result = take(merged(result, at, arrays.len), places, at)

proc valued*(v, a: Array): Array = v
proc valued*(v: float; a: Array): Array {.canFail.} = filled(dtype(a), @[], fit(scalar(v), dtype(a)), backend(a))
proc valued*(v: int; a: Array): Array {.canFail.} = filled(dtype(a), @[], fit(scalar(v), dtype(a)), backend(a))

proc put*(a: Array; picks: openArray[Pick]; value: Array) {.canFail.} =
  ## What `a[...] = value` writes.
  let all = spelledOut(a, picks)
  var arrays = 0
  for p in all:
    if p.kind == pkArray: arrays = arrays + 1
  if arrays == 0:
    var basic: seq[Index] = @[]
    for p in all: basic.add p.index
    assign(a, basic, value)
    return
  let v = astype(value, dtype(a), copy = false)
  if all.len == 1 and isMask(all[0].by[0]):
    var m = all[0].by[0]
    # one value for every true: the shape of nothing depends on the numbers
    if ndim(v) == 0:
      while ndim(m) < ndim(a): m = expandDims(m, ndim(m))
      write(a, where(m, v, a))
      return
    if ndim(m) == ndim(a):
      # a value per true, in order: the true number k takes value k
      asked = asked + 1
      let flat = reshape(m, @[-1])
      let n = int(toFloat(countNonzero(m)))
      if ndim(v) != 1 or shape(v)[0] != n:
        fail("a mask with " & $n & " trues, and " & $shape(v) & " values")
      if n == 0: return
      let order = clip(cumulativeSum(astype(flat, dtInt64)) - 1, 0, n - 1)
      write(a, where(m, reshape(take(v, order, 0), shape(a)), a))
      return
  # integers: the positions of the items, then one item at a time
  asked = asked + 1
  let places = read(reshape(arange(size(a)), shape(a)), picks)
  let given = reshape(broadcastTo(v, shape(places)), @[-1])
  let to1 = values(places)
  var flat = reshape(a, @[-1], copy = false)
  var k = 0
  while k < to1.i.len:
    setItem(flat, [int(to1.i[k])], item(given, [k]))
    k = k + 1

template `[]`*(a: Array; i: untyped): Array = read(a, [pick(ix(i))])
template `[]`*(a: Array; i, j: untyped): Array = read(a, [pick(ix(i)), pick(ix(j))])
template `[]`*(a: Array; i, j, k: untyped): Array = read(a, [pick(ix(i)), pick(ix(j)), pick(ix(k))])
template `[]=`*(a: Array; i, value: untyped) = put(a, [pick(ix(i))], valued(value, a))
template `[]=`*(a: Array; i, j, value: untyped) = put(a, [pick(ix(i)), pick(ix(j))], valued(value, a))
