## Indexing with brackets, written as Nim writes it (decisions 0026 and 0027).
##
## - `a[1]` is a row, and the axis goes; `a[1, 2]` is one element, as an array with no axes.
## - `a[0 .. 1]` is a range, and **`..` includes its end**, as everywhere in Nim: two rows.
##   Python's `a[0:1]` is one row. `a[0 ..< 2]` leaves the end out and is the same two rows.
## - `^1` is the last item, `^2` the one before. A negative number is not an index.
## - `_` is a whole axis: `a[_, 0]` is a column. `a[0 .. ^1, 0]` is the same in plain Nim.
## - `_` is also an end left open: `a[2 .. _]` is from row 2 on, `a[_ .. 2]` up to row 2,
##   included (`a[_ ..< 2]` leaves it out).
## - A step comes after a bar: `a[0 .. 5 | 2]`, `a[_ | 2]`, and backwards `a[^1 .. 0 | -1]`.
## - `newaxis` adds an axis of length 1.
## - An index out of the axis fails, as on a `seq`: nothing is clipped as Python clips a slice.
##
## What the brackets give is a view (decision 0012): it shares the numbers. `a[1, _] = x`
## writes into them, an array or one number, and fails on a read-only array.
##
## The brackets are templates, one form for each number of indices, up to six. Each index goes
## through `ix` (`compat/syntax.nim`), which looks at it before its type is known: that is
## what lets `_` be written.
import dtypes, values, scalars, shapes, backend, functions
import compat/syntax
export syntax
import compat/failing
include compat/canfail

type
  IndexKind* = enum
    ## What one index between the brackets is: one item (the axis goes), a range, a whole
    ## axis, or a new axis.
    ikOne, ikRange, ikWhole, ikNewAxis

  Index* = object
    ## One index between the brackets, as a value: what `ix` makes of `1`, `^1`, `0 .. 2`,
    ## `_` or `newaxis`. `first` and `last` are both included, as in Nim; each may count from
    ## the end (`^`). An end written `_` is open: it is where the walk along the axis starts
    ## or stops, which `index` finds from the length and the sign of the step.
    kind*: IndexKind
    first*, last*, step*: int
    firstFromEnd*, lastFromEnd*: bool
    firstOpen*, lastOpen*: bool

const
  wholeAxis* = Index(kind: ikWhole, first: 0, last: 0, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: false)
    ## A whole axis, as an index: what `_` between the brackets stands for.
  newaxis* = Index(kind: ikNewAxis, first: 0, last: 0, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: false)
    ## A new axis of length 1, as an index: `a[newaxis]` is `expandDims(a, 0)`, and
    ## `a[_, newaxis]` turns a list into a column. NumPy's `np.newaxis`.

# ---- Indices as values

proc toIndex*(i: int): Index =
  ## An index as a value: a whole number, `^1`, a range of either, or an index already made.
  ## It is what the brackets call on each of their indices; `index` takes the values.
  ##
  ## ```nim
  ## let a = reshape(arange(12), @[3, 4])
  ## echo index(a, [toIndex(1), toIndex(0 .. ^2)])
  ## echo toIndex(^1).firstFromEnd, " ", toIndex(0 ..< 3).last
  ## ```
  ## ```text
  ## [4, 5, 6]
  ## true 2
  ## ```
  result = Index(kind: ikOne, first: i, last: 0, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: false)

proc toIndex*(i: BackwardsIndex): Index =
  result = Index(kind: ikOne, first: int(i), last: 0, step: 1, firstFromEnd: true, lastFromEnd: false, firstOpen: false, lastOpen: false)

proc toIndex*(s: HSlice[int, int]): Index =
  result = Index(kind: ikRange, first: s.a, last: s.b, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: false)

proc toIndex*(s: HSlice[int, BackwardsIndex]): Index =
  result = Index(kind: ikRange, first: s.a, last: int(s.b), step: 1, firstFromEnd: false, lastFromEnd: true, firstOpen: false, lastOpen: false)

proc toIndex*(s: HSlice[BackwardsIndex, BackwardsIndex]): Index =
  result = Index(kind: ikRange, first: int(s.a), last: int(s.b), step: 1, firstFromEnd: true, lastFromEnd: true, firstOpen: false, lastOpen: false)

proc toIndex*(s: HSlice[BackwardsIndex, int]): Index =
  result = Index(kind: ikRange, first: int(s.a), last: s.b, step: 1, firstFromEnd: true, lastFromEnd: false, firstOpen: false, lastOpen: false)

proc toIndex*(i: Index): Index =
  result = i

proc toIndex*(i: Array): Index {.canFail.} =
  ## An array of one integer, with no axes, as an index: what `a[2]` of an array of indices
  ## gives. It is what Python's `__index__` does.
  ##
  ## ```nim
  ## let order = argsort(asarray(@[30, 10, 20]))
  ## echo asarray(@[30, 10, 20])[order[0]], " ", fails(toIndex(order)), " ", fails(toIndex(asarray(1.0)))
  ## ```
  ## ```text
  ## 10 true true
  ## ```
  if not isInteger(dtype(i)) or ndim(i) != 0:
    fail("an array of " & name(dtype(i)) & " of shape " & shapeText(shape(i)) & " as an index between " &
         "the brackets: it takes one integer, an array with no axes. `take` and `where` read many")
  result = toIndex(toInt(i))

proc before*(last: int): int =
  ## The end of a range that leaves its end out: `0 ..< 3` is `0 .. before(3)`, and
  ## `0 ..< ^1` is `0 .. before(^1)`, everything but the last item. The brackets rewrite `..<`
  ## with it, so that it means the same on both compilers.
  ##
  ## ```nim
  ## let a = arange(5)
  ## echo before(3), " ", a[0 ..< 3], " ", a[1 ..< ^1], " ", a[0 ..< 0]
  ## ```
  ## ```text
  ## 2 [0, 1, 2] [1, 2, 3] []
  ## ```
  result = last - 1

proc before*(last: BackwardsIndex): BackwardsIndex =
  result = BackwardsIndex(int(last) + 1)

proc startingAt*(first: int): Index =
  ## A range with no end written, from `first` to the end of the axis: what `a[2 .. _]` is.
  ## With a negative step the walk goes down, and ends at the first item.
  ##
  ## ```nim
  ## let a = arange(6)
  ## echo index(a, [startingAt(2)]), " ", a[2 .. _], " ", a[^2 .. _]
  ## echo a[1 .. _ | 2], " ", a[2 .. _ | -1]
  ## ```
  ## ```text
  ## [2, 3, 4, 5] [2, 3, 4, 5] [4, 5]
  ## [1, 3, 5] [2, 1, 0]
  ## ```
  result = Index(kind: ikRange, first: first, last: 0, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: true)

proc startingAt*(first: BackwardsIndex): Index =
  result = Index(kind: ikRange, first: int(first), last: 0, step: 1, firstFromEnd: true, lastFromEnd: false, firstOpen: false, lastOpen: true)

proc upTo*(last: int): Index =
  ## A range with no start written, from the start of the axis up to `last`, included: what
  ## `a[_ .. 2]` is. `a[_ ..< 2]` leaves the end out: it is `upTo(before(2))`. With a negative
  ## step the walk goes down, and starts at the last item.
  ##
  ## ```nim
  ## let a = arange(6)
  ## echo index(a, [upTo(2)]), " ", a[_ .. 2], " ", a[_ ..< 2], " ", a[_ .. ^2]
  ## echo a[_ .. 4 | 2], " ", a[_ .. 3 | -1]
  ## ```
  ## ```text
  ## [0, 1, 2] [0, 1, 2] [0, 1] [0, 1, 2, 3, 4]
  ## [0, 2, 4] [5, 4, 3]
  ## ```
  result = Index(kind: ikRange, first: 0, last: last, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: true, lastOpen: false)

proc upTo*(last: BackwardsIndex): Index =
  result = Index(kind: ikRange, first: 0, last: int(last), step: 1, firstFromEnd: false, lastFromEnd: true, firstOpen: true, lastOpen: false)

proc stepped*(i: Index; step: int): Index {.canFail.} =
  ## The range or whole axis `i`, taking one item every `step`: what the bar is,
  ## `a[0 .. 5 | 2]`. A negative step walks backwards, from `first` down to `last`:
  ## `a[^1 .. 0 | -1]`, or `a[_ | -1]` for a whole axis reversed.
  ##
  ## ```nim
  ## let a = arange(7)
  ## echo index(a, [stepped(toIndex(0 .. 5), 2)]), " ", a[0 .. 5 | 2]
  ## echo a[_ | 3], " ", a[^1 .. 0 | -2], " ", a[_ | -1]
  ## ```
  ## ```text
  ## [0, 2, 4] [0, 2, 4]
  ## [0, 3, 6] [6, 4, 2, 0] [6, 5, 4, 3, 2, 1, 0]
  ## ```
  if step == 0: fail("a step of 0 between the brackets")
  if i.kind == ikOne or i.kind == ikNewAxis: fail("a step after one index: a step goes after a range, or after `_`")
  result = i
  result.step = step

# ---- Reading

proc index*(a: Array; indices: openArray[Index]): Array {.canFail.} =
  ## What the brackets read: `a[i, j]` is `index(a, [toIndex(i), toIndex(j)])`. Each index
  ## takes the next axis: one item (the axis goes), a range (both ends included), the whole
  ## axis, or a new axis. Axes without an index are kept whole. A view: nothing is copied.
  ##
  ## ```nim
  ## let a = reshape(arange(12), @[3, 4])
  ## echo index(a, [toIndex(^1), toIndex(1 .. 2)])
  ## echo shape(index(a, [wholeAxis, newaxis, toIndex(0)]))
  ## ```
  ## ```text
  ## [9, 10]
  ## @[3, 1]
  ## ```
  result = a
  var axis = 0
  for i in indices:
    if i.kind == ikNewAxis:
      result = expandDims(result, axis)
      axis = axis + 1
      continue
    if axis >= ndim(result):
      fail("too many indices between the brackets for an array of " & $ndim(a) & " axes")
    let n = shape(result)[axis]
    case i.kind
    of ikOne:
      if i.first < 0:
        fail("index " & $i.first & ": a negative number is not an index between the brackets. " &
             "The last item is ^1")
      let at = if i.firstFromEnd: n - i.first else: i.first
      if at < 0 or at >= n:
        fail("index " & (if i.firstFromEnd: "^" else: "") & $i.first &
             " is out of bounds for an axis of length " & $n)
      result = squeeze(slice(result, axis, at, at + 1, 1), axis)
    of ikWhole:
      if i.step != 1: result = slice(result, axis, unset, unset, i.step)
      axis = axis + 1
    of ikRange:
      # `0 ..< 0` is `0 .. -1`: an empty range, as on a seq. Any other negative number fails
      if i.first < 0 or i.last < -1 or (i.lastFromEnd and i.last < 0):
        fail("a negative number is not an index between the brackets. The last item is ^1")
      var first = if i.firstFromEnd: n - i.first else: i.first
      var last = if i.lastFromEnd: n - i.last else: i.last
      # an open end is where the walk starts or stops: the other way round when it goes down
      if i.firstOpen: first = (if i.step > 0: 0 else: n - 1)
      if i.lastOpen: last = (if i.step > 0: n - 1 else: 0)
      let text = (if i.firstOpen: "_" elif i.firstFromEnd: "^" & $i.first else: $i.first) & " .. " &
                 (if i.lastOpen: "_" elif i.lastFromEnd: "^" & $i.last else: $i.last)
      if i.step > 0:
        # first, first + step, ... up to last; `2 .. 1` is empty, as on a seq
        if first < 0 or first > n or last < -1 or last >= n:
          fail("the range " & text & " is out of bounds for an axis of length " & $n)
        if last < first: result = slice(result, axis, 0, 0, 1)
        else: result = slice(result, axis, first, last + 1, i.step)
      else:
        # backwards: first, first - |step|, ... down to last
        if last < 0 or last > n or first < -1 or first >= n:
          fail("the range " & text & " | " & $i.step & " is out of bounds for an axis of length " & $n)
        if first < last: result = slice(result, axis, 0, 0, 1)
        elif last == 0: result = slice(result, axis, first, unset, i.step)
        else: result = slice(result, axis, first, last - 1, i.step)
      axis = axis + 1
    of ikNewAxis: discard

# ---- Writing

proc assign*(a: Array; indices: openArray[Index]; value: Array) {.canFail.} =
  ## What the brackets write: `a[i, j] = value` is `assign(a, [toIndex(i), toIndex(j)], value)`.
  ## The value is an array, whose shape broadcasts to the part written, or one number, which
  ## fills it. It takes the array's dtype; a float into an array of integers fails (NumPy cuts
  ## its fraction off silently). Every array that shares the numbers sees the write. Fails on
  ## a read-only array, and on a backend whose arrays are not written to.
  ##
  ## ```nim
  ## let a = zeros(@[2, 3], dtInt64)
  ## assign(a, [toIndex(0)], asarray(@[1, 2, 3]))
  ## assign(a, [toIndex(1), toIndex(1 .. 2)], 9)
  ## echo a
  ## ```
  ## ```text
  ## [[1, 2, 3], [0, 9, 9]]
  ## ```
  if kind(dtype(value)) == dkFloat and (kind(dtype(a)) == dkSigned or kind(dtype(a)) == dkUnsigned):
    fail("writing " & name(dtype(value)) & " into an array of " & name(dtype(a)) &
         " would lose the fractions: convert the value first, with astype")
  let part = index(a, indices)
  write(part, astype(value, dtype(part), copy = false))

proc assign*(a: Array; indices: openArray[Index]; value: float) {.canFail.} =
  let part = index(a, indices)
  write(part, filled(dtype(part), @[], fit(scalar(value), dtype(part)), backend(part)))

proc assign*(a: Array; indices: openArray[Index]; value: int) {.canFail.} =
  let part = index(a, indices)
  write(part, filled(dtype(part), @[], fit(scalar(value), dtype(part)), backend(part)))

proc assign*(a: Array; indices: openArray[Index]; value: bool) {.canFail.} =
  let part = index(a, indices)
  write(part, filled(dtype(part), @[], fit(scalar(value), dtype(part)), backend(part)))

# ---- The brackets

template `[]`*(a: Array; i: untyped): Array =
  ## The brackets, as Nim writes them (decisions 0026 and 0027). A whole number takes one item
  ## and its axis goes; `..` is a range **with its end**; `^1` is the last; `_` is a whole
  ## axis, or the end of a range left open (`1 .. _`); a step comes after a bar; `newaxis` adds an axis. The answer is a view: it shares
  ## the numbers. Up to six indices; `index` takes any number.
  ##
  ## **Coming from Python**: `a[0 .. 2]` is three rows, where `a[0:2]` is two (write
  ## `a[0 ..< 2]` for those); the last row is `a[^1]`, and `a[-1]` fails; `a[:, 0]` is
  ## `a[_, 0]` and `a[1:]` is `a[1 .. _]`; a range that runs past the end fails, where Python's slice stops quietly.
  ##
  ## ```nim
  ## let a = reshape(arange(12), @[3, 4])
  ## echo a[1], " ", a[1, 2], " ", a[^1, ^1]
  ## echo a[0 .. 1, 1 .. 2], " ", a[0 ..< 2, 1 ..< 3]
  ## echo a[_, 0], " ", a[0 .. ^1, 0]
  ## echo a[1 .. _, 0], " ", a[_ ..< 2, 0]
  ## echo a[_ | 2, 1 .. ^1 | 2]
  ## echo shape(a[_, newaxis]), " ", fails(a[-1]), " ", fails(a[0 .. 3])
  ## ```
  ## ```text
  ## [4, 5, 6, 7] 6 11
  ## [[1, 2], [5, 6]] [[1, 2], [5, 6]]
  ## [0, 4, 8] [0, 4, 8]
  ## [4, 8] [0, 4]
  ## [[1, 3], [9, 11]]
  ## @[3, 1, 4] true true
  ## ```
  index(a, [ix(i)])

template `[]`*(a: Array; i, j: untyped): Array = index(a, [ix(i), ix(j)])
template `[]`*(a: Array; i, j, k: untyped): Array = index(a, [ix(i), ix(j), ix(k)])
template `[]`*(a: Array; i, j, k, l: untyped): Array = index(a, [ix(i), ix(j), ix(k), ix(l)])
template `[]`*(a: Array; i, j, k, l, m: untyped): Array = index(a, [ix(i), ix(j), ix(k), ix(l), ix(m)])
template `[]`*(a: Array; i, j, k, l, m, n: untyped): Array =
  index(a, [ix(i), ix(j), ix(k), ix(l), ix(m), ix(n)])

template `[]=`*(a: Array; i, value: untyped) =
  ## Writes through the brackets: `a[1, _] = x` puts `x` where `a[1, _]` reads. `x` is an
  ## array whose shape broadcasts to that part, or one number, which fills it. It is a write
  ## into the numbers, so every array that shares them sees it; it fails on a read-only array
  ## (`a.writeable = false`).
  ##
  ## ```nim
  ## let a = zeros(@[3, 4], dtInt64)
  ## let b = a                      # shares
  ## a[0] = arange(4)
  ## a[1 .. 2, ^1] = 7
  ## a[^1, 0] = 1
  ## echo b
  ## ```
  ## ```text
  ## [[0, 1, 2, 3], [0, 0, 0, 7], [1, 0, 0, 7]]
  ## ```
  assign(a, [ix(i)], value)

template `[]=`*(a: Array; i, j, value: untyped) = assign(a, [ix(i), ix(j)], value)
template `[]=`*(a: Array; i, j, k, value: untyped) = assign(a, [ix(i), ix(j), ix(k)], value)
template `[]=`*(a: Array; i, j, k, l, value: untyped) = assign(a, [ix(i), ix(j), ix(k), ix(l)], value)
template `[]=`*(a: Array; i, j, k, l, m, value: untyped) =
  assign(a, [ix(i), ix(j), ix(k), ix(l), ix(m)], value)
template `[]=`*(a: Array; i, j, k, l, m, n, value: untyped) =
  assign(a, [ix(i), ix(j), ix(k), ix(l), ix(m), ix(n)], value)
