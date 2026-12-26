## Indexing with brackets, written as Nim writes it (decisions 0026 and 0027), and with an
## array between them (decision 0048).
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
## - `…` (or `ellipsis`) is every axis not named: `a[…, 0]`.
## - An index out of the axis fails, as on a `seq`: nothing is clipped as Python clips a slice.
## - An array of bools is a mask, `a[a > 0]`: the items where it is true. An array or a list of
##   integers is positions, `a[@[2, 0]]`. Two of them could mean pairs or a block, so between the
##   brackets they fail: `P.pointsAt(rows, columns)` takes pairs, `P.blockAt(rows, columns)` a block.
##
## What the brackets give is a view (decision 0012): it shares the numbers. `a[1, _] = x`
## writes into them, an array or one number, and fails on a read-only array. **What a mask or
## positions read is a copy.** `a[mask] = x` and `a[mask] += x` still change `a`.
##
## The brackets are templates, one form for each number of indices, up to six. Each index goes
## through `ix` (`compat/syntax.nim`), which looks at it before its type is known: that is
## what lets `_` be written.
import dtypes, values, scalars, complexnumbers, shapes, backend, functions, defaults
import compat/syntax
export syntax
import compat/failing
include compat/canfail

type
  IndexKind* = enum
    ## What one index between the brackets is: one item (the axis goes), a range, a whole
    ## axis, a new axis, the ellipsis (all the axes not named), or an array: a mask, or positions.
    ikOne, ikRange, ikWhole, ikNewAxis, ikRest, ikArray

  IndexWay* = enum
    ## What an array between the brackets does beside another one: nothing, since two of them
    ## fail; they go in pairs (`pointsAt`); or each row meets each column (`blockAt`).
    wayAlone, wayPairs, wayBlock

  Index* = object
    ## One index between the brackets, as a value: what `ix` makes of `1`, `^1`, `0 .. 2`,
    ## `_` or `newaxis`. `first` and `last` are both included, as in Nim; each may count from
    ## the end (`^`). An end written `_` is open: it is where the walk along the axis starts
    ## or stops, which `index` finds from the length and the sign of the step.
    kind*: IndexKind
    first*, last*, step*: int
    firstFromEnd*, lastFromEnd*: bool
    firstOpen*, lastOpen*: bool
    way*: IndexWay
    by*: seq[Array]
      ## `ikArray`: the array, alone in the list. Empty for every other kind.

proc specialIndex*(kind: IndexKind): Index =
  ## An index that needs no number, by its kind: what `wholeAxis`, `newaxis` and `…` are.
  ##
  ## ```nim
  ## echo index(arange(3), [specialIndex(ikWhole)])
  ## ```
  ## ```text
  ## [0, 1, 2]
  ## ```
  result = Index(kind: kind, first: 0, last: 0, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: false, way: wayAlone, by: @[])

template wholeAxis*: Index =
  ## A whole axis, as an index: what `_` between the brackets stands for.
  ##
  ## ```nim
  ## echo index(reshape(arange(4), [2, 2]), [wholeAxis, toIndex(0)])
  ## ```
  ## ```text
  ## [0, 2]
  ## ```
  specialIndex(ikWhole)

template newaxis*: Index =
  ## A new axis of length 1, as an index: `a[newaxis]` is `expandDims(a, 0)`, and
  ## `a[_, newaxis]` turns a list into a column. NumPy's `np.newaxis`.
  ##
  ## ```nim
  ## echo arange(3)[_, newaxis]
  ## ```
  ## ```text
  ## [[0], [1], [2]]
  ## ```
  specialIndex(ikNewAxis)

template `…`*: Index =
  ## The ellipsis, as an index: every axis that the other indices do not name, whole.
  ## `a[…, 0]` is the first item along the last axis, however many axes come before. It is one
  ## character (U+2026), not three dots; `ellipsis` is the same in letters. Python's `...`.
  ##
  ## ```nim
  ## let a = reshape(arange(24), [2, 3, 4])
  ## echo a[…, 0], " ", shape(a[0, …]), " ", shape(a[…, newaxis])
  ## ```
  ## ```text
  ## [[0, 4, 8], [12, 16, 20]] @[3, 4] @[2, 3, 4, 1]
  ## ```
  specialIndex(ikRest)

template ellipsis*: Index =
  ## `…`, for a keyboard that does not have it.
  ##
  ## ```nim
  ## echo reshape(arange(4), [2, 2])[ellipsis, 0]
  ## ```
  ## ```text
  ## [0, 2]
  ## ```
  specialIndex(ikRest)

# ---- Indices as values

proc toIndex*(i: int): Index =
  ## An index as a value: a whole number, `^1`, a range of either, or an index already made.
  ## It is what the brackets call on each of their indices; `index` takes the values.
  ##
  ## ```nim
  ## let a = reshape(arange(12), [3, 4])
  ## echo index(a, [toIndex(1), toIndex(0 .. ^2)])
  ## echo toIndex(^1).firstFromEnd, " ", toIndex(0 ..< 3).last
  ## ```
  ## ```text
  ## [4, 5, 6]
  ## true 2
  ## ```
  result = Index(kind: ikOne, first: i, last: 0, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: false, way: wayAlone, by: @[])

proc toIndex*(i: BackwardsIndex): Index =
  result = Index(kind: ikOne, first: int(i), last: 0, step: 1, firstFromEnd: true, lastFromEnd: false, firstOpen: false, lastOpen: false, way: wayAlone, by: @[])

proc toIndex*(s: HSlice[int, int]): Index =
  result = Index(kind: ikRange, first: s.a, last: s.b, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: false, way: wayAlone, by: @[])

proc toIndex*(s: HSlice[int, BackwardsIndex]): Index =
  result = Index(kind: ikRange, first: s.a, last: int(s.b), step: 1, firstFromEnd: false, lastFromEnd: true, firstOpen: false, lastOpen: false, way: wayAlone, by: @[])

proc toIndex*(s: HSlice[BackwardsIndex, BackwardsIndex]): Index =
  result = Index(kind: ikRange, first: int(s.a), last: int(s.b), step: 1, firstFromEnd: true, lastFromEnd: true, firstOpen: false, lastOpen: false, way: wayAlone, by: @[])

proc toIndex*(s: HSlice[BackwardsIndex, int]): Index =
  result = Index(kind: ikRange, first: int(s.a), last: s.b, step: 1, firstFromEnd: true, lastFromEnd: false, firstOpen: false, lastOpen: false, way: wayAlone, by: @[])

proc toIndex*(i: Index): Index =
  result = i

proc toIndex*(i: Array): Index {.canFail.} =
  ## An array as an index. Its dtype says what it is (decision 0048): bools are a mask,
  ## integers are positions, and anything else fails. An array of one integer, with no axes, is
  ## that integer: what `order[0]` of an array of positions gives (Python's `__index__`).
  ##
  ## ```nim
  ## let a = asarray([30, 10, 20])
  ## echo index(a, [toIndex(a > 15)]), " ", index(a, [toIndex(argsort(a))])
  ## echo a[argsort(a)[0]], " ", fails(toIndex(asarray([1.0])))
  ## ```
  ## ```text
  ## [30, 20] [10, 20, 30]
  ## 10 true
  ## ```
  if dtype(i) != dtBool and not isInteger(dtype(i)):
    fail("an array of " & name(dtype(i)) & " between the brackets: it takes bools, which are a mask, " &
         "or integers, which are positions")
  if dtype(i) != dtBool and ndim(i) == 0: result = toIndex(toInt(i))
  else:
    result = Index(kind: ikArray, first: 0, last: 0, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: false, way: wayAlone, by: @[i])

proc toIndex*(i: openArray[int]): Index {.canFail.} =
  var list: seq[int] = @[]
  for k in i: list.add k
  result = toIndex(asarray(list))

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
  result = Index(kind: ikRange, first: first, last: 0, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: false, lastOpen: true, way: wayAlone, by: @[])

proc startingAt*(first: BackwardsIndex): Index =
  result = Index(kind: ikRange, first: int(first), last: 0, step: 1, firstFromEnd: true, lastFromEnd: false, firstOpen: false, lastOpen: true, way: wayAlone, by: @[])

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
  result = Index(kind: ikRange, first: 0, last: last, step: 1, firstFromEnd: false, lastFromEnd: false, firstOpen: true, lastOpen: false, way: wayAlone, by: @[])

proc upTo*(last: BackwardsIndex): Index =
  result = Index(kind: ikRange, first: 0, last: int(last), step: 1, firstFromEnd: false, lastFromEnd: true, firstOpen: true, lastOpen: false, way: wayAlone, by: @[])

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
  if i.kind != ikRange and i.kind != ikWhole: fail("a step after one index: a step goes after a range, or after `_`")
  result = i
  result.step = step

# ---- Reading

proc plainIndex(a: Array; indices: openArray[Index]): Array {.canFail.} =
  ## The indices that make a view: everything but the ellipsis and the arrays.
  result = a
  let lengths = shape(a)
  var axis = 0                 # in `result`
  var own = 0                  # in `a`
  for i in indices:
    if i.kind == ikNewAxis:
      result = expandDims(result, axis)
      axis = axis + 1
      continue
    if own >= lengths.len:
      fail("too many indices between the brackets for an array of " & $lengths.len & " axes")
    let n = lengths[own]
    own = own + 1
    case i.kind
    of ikOne:
      if i.first < 0:
        fail("index " & $i.first & ": a negative number is not an index between the brackets. " &
             "The last item is ^1")
      let at = if i.firstFromEnd: n - i.first else: i.first
      if at < 0 or at >= n:
        fail("index " & (if i.firstFromEnd: "^" else: "") & $i.first &
             " is out of bounds for an axis of length " & $n)
      result = pick(result, axis, at)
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
    of ikNewAxis, ikRest, ikArray: discard

type
  Picked = object
    ## What the brackets read when an array is among the indices. `part` is a view, with every
    ## other index applied: the arrays pick from its axes `at`, `at + 1`, ..., `axes` of them.
    part: Array
    by: seq[Array]
    at, axes: int

proc isMask(a: Array): bool = dtype(a) == dtBool

proc picksItems*(indices: openArray[Index]): bool =
  ## Whether an array is among the indices, so that what they read is a copy, and not a view.
  ##
  ## ```nim
  ## echo picksItems([toIndex(1), wholeAxis]), " ", picksItems([toIndex(@[1, 2])])
  ## ```
  ## ```text
  ## false true
  ## ```
  result = false
  for i in indices:
    if i.kind == ikArray: result = true

proc spelledOut(a: Array; indices: openArray[Index]): seq[Index] {.canFail.} =
  ## The ellipsis replaced by the whole axes it stands for.
  result = @[]
  var used = 0
  var dots = 0
  for i in indices:
    case i.kind
    of ikRest: dots = dots + 1
    of ikNewAxis: discard
    of ikArray: used = used + (if isMask(i.by[0]): ndim(i.by[0]) else: 1)
    of ikOne, ikRange, ikWhole: used = used + 1
  if dots > 1: fail("two ellipses between the brackets: only one can stand for the axes not named")
  if used > ndim(a):
    fail("too many indices between the brackets for an array of " & $ndim(a) & " axes")
  for i in indices:
    if i.kind == ikRest:
      var k = ndim(a) - used
      while k > 0:
        result.add wholeAxis
        k = k - 1
    else: result.add i

proc wayOf(indices: openArray[Index]): IndexWay {.canFail.} =
  ## How the arrays between the brackets go together. Two of them in plain brackets fail: NumPy
  ## reads pairs there, Julia and R a block, and narry does not guess (decision 0048).
  result = wayAlone
  var arrays = 0
  for i in indices:
    if i.kind == ikArray:
      arrays = arrays + 1
      result = i.way
  if arrays < 2: result = wayAlone
  elif result == wayAlone:
    fail("two arrays between the brackets can mean two things. For the items (rows[0], columns[0]), " &
         "(rows[1], columns[1]) and so on, write a.pointsAt(rows, columns), and setPointsAt to write " &
         "them. For every row with every column, write a.blockAt(rows, columns), and setBlockAt")

proc refuseApart(indices: openArray[Index]) {.canFail.} =
  ## Fails when something is kept between an array and another array, or a number: it is where
  ## NumPy puts the new axis first, whatever its place (NEP 21).
  var last = -1
  var k = 0
  for i in indices:
    if i.kind == ikArray or i.kind == ikOne:
      if last >= 0 and last != k - 1:
        fail("an axis kept between an array of positions and another index: take them one after " &
             "the other, as in a[0][_, rows], or write a.blockAt(rows, _, columns) for a block")
      last = k
    k = k + 1

proc crossing(p: var Picked; by: openArray[Array]; at: openArray[int]) {.canFail.} =
  ## A block as pairs: each array of positions gets an axis of length 1 for every axis of the ones
  ## after it, so that broadcasting puts each row beside each column. An axis kept between
  ## two arrays is all its positions.
  var lists: seq[Array] = @[]
  let s = shape(p.part)
  let final = at[at.len - 1]
  var axis = p.at
  var next = 0
  while axis <= final:
    if at[next] == axis:
      if isMask(by[next]):
        if ndim(by[next]) != 1: fail("a mask of " & $ndim(by[next]) & " axes in a block: it takes a mask of one axis")
        if size(by[next]) != s[axis]:
          fail("a mask of length " & $size(by[next]) & " on an axis of length " & $s[axis])
        lists.add nonzero(by[next])[0]
      else: lists.add by[next]
      next = next + 1
    else: lists.add arange(s[axis], backend = p.part.backend)
    axis = axis + 1
  p.axes = lists.len
  p.by = @[]
  var k = 0
  while k < lists.len:
    var longer = shape(lists[k])
    var after = k + 1
    while after < lists.len:
      for n in shape(lists[after]): longer.add 1
      after = after + 1
    p.by.add reshape(lists[k], longer)
    k = k + 1

proc picked(a: Array; indices: openArray[Index]): Picked {.canFail.} =
  ## The indices taken apart, and the arrays checked against the axes they pick from.
  let way = wayOf(indices)
  if way != wayBlock: refuseApart(indices)
  var plain: seq[Index] = @[]
  result = Picked(part: a, by: @[], at: 0, axes: 0)
  var axis = 0
  var at: seq[int] = @[]
  for i in spelledOut(a, indices):
    if i.kind == ikArray:
      if result.by.len == 0: result.at = axis
      # a list written between the brackets goes to the backend of the array it picks from
      let by = if i.by[0].backend == a.backend: i.by[0]
               else: to(astype(i.by[0], fitted(i.by[0].dtype, a.backend), copy = false), a.backend)
      let covers = if isMask(by): ndim(by) else: 1
      var k = 0
      while k < covers:
        plain.add wholeAxis
        k = k + 1
      result.by.add by
      at.add axis
      result.axes = result.axes + covers
      axis = axis + covers
    else:
      plain.add i
      if i.kind != ikOne: axis = axis + 1
  result.part = plainIndex(a, plain)
  if way == wayBlock:
    let by = result.by
    crossing(result, by, at)
    return
  for by in result.by:
    if isMask(by):
      if result.by.len > 1:
        fail("a mask does not go in pairs with another array: a.blockAt(mask, columns) takes the " &
             "columns of the rows where the mask is true")
      let s = shape(result.part)
      var k = 0
      for n in shape(by):
        if n != s[result.at + k]:
          fail("a mask of length " & $n & " on an axis of length " & $s[result.at + k])
        k = k + 1

proc places(p: Picked): Array {.canFail.} =
  ## Where the items picked are, counted along the axes picked from as if they were one. A mask
  ## is itself, as one row: the backend looks for its trues.
  if isMask(p.by[0]): return reshape(p.by[0], @[-1])
  if p.by.len == 1: return p.by[0]
  # in pairs: they broadcast together. `take` from 0, 1, 2, ... counts a negative position from
  # the end and refuses one out of its own axis, also on a backend that computes later
  let s = shape(p.part)
  result = p.by[0]
  var k = 0
  for by in p.by:
    let n = s[p.at + k]
    let own = take(arange(n, backend = by.backend), by, axis = 0)
    if k == 0: result = own
    else: result = add(multiply(result, filled(fitted(dtInt64, by.backend), @[], scalar(n), by.backend)), own)
    k = k + 1

proc took(x: Array; p: Picked): Array {.canFail.} =
  if isMask(p.by[0]): result = takeWhere(x, places(p), p.at)
  else: result = take(x, places(p), p.at)

proc read(p: Picked): Array {.canFail.} =
  ## The items picked, in a new array: `take` along the axes picked from, made one.
  let s = shape(p.part)
  if p.axes == 1: return took(p.part, p)
  var one: seq[int] = @[]
  var n = 1
  var k = 0
  while k < p.at:
    one.add s[k]
    k = k + 1
  while k < p.at + p.axes:
    n = n * s[k]
    k = k + 1
  one.add n
  while k < s.len:
    one.add s[k]
    k = k + 1
  result = took(reshape(p.part, one), p)

proc index*(a: Array; indices: openArray[Index]): Array {.canFail.} =
  ## What the brackets read: `a[i, j]` is `index(a, [toIndex(i), toIndex(j)])`. Each index
  ## takes the next axis: one item (the axis goes), a range (both ends included), the whole
  ## axis, or a new axis. Axes without an index are kept whole. A view: nothing is copied.
  ##
  ## An array between the brackets (decision 0048) picks items of its own axis, in a new array:
  ## the answer is then a copy. A mask keeps the places where it is true, and covers as many
  ## axes as it has; an array of integers takes one item per position, in its own shape, and a
  ## negative position counts from the end. Two arrays fail here: `inPairs` and `inBlock` say
  ## how they go together, and `pointsAt` and `blockAt` are written with them. How
  ## many places a mask keeps depends on the numbers, so a backend that records has to run
  ## for it; positions are recorded.
  ##
  ## ```nim
  ## let a = reshape(arange(12), [3, 4])
  ## echo index(a, [toIndex(^1), toIndex(1 .. 2)])
  ## echo shape(index(a, [wholeAxis, newaxis, toIndex(0)]))
  ## echo index(a, [toIndex(a > 8)]), " ", index(a, inPairs([toIndex(@[2, 0]), toIndex(@[3, 3])]))
  ## ```
  ## ```text
  ## [9, 10]
  ## @[3, 1]
  ## [9, 10, 11] [11, 3]
  ## ```
  var plain = true
  for i in indices:
    if i.kind == ikRest or i.kind == ikArray: plain = false
  if plain: result = plainIndex(a, indices)
  elif picksItems(indices): result = read(picked(a, indices))
  else: result = plainIndex(a, spelledOut(a, indices))

proc placeToWrite*(a: Array; indices: openArray[Index]): Array {.canFail.} =
  ## The part of `a` that is about to be written: `index`, for the left side of a write. It
  ## fails when an array is among the indices, since what an array picks is a copy, and a
  ## write into the copy would be lost: `a[mask][0] = 1` in NumPy changes nothing and says
  ## nothing. The brackets call it (`placed`); one pair of brackets writes, `a[mask] = 1`.
  ##
  ## ```nim
  ## let a = arange(6)
  ## write(placeToWrite(a, [toIndex(0 .. 1)]), asarray([9, 9]))
  ## echo a, " ", refuses((a[a > 5][0] = 1))
  ## ```
  ## ```text
  ## [9, 9, 2, 3, 4, 5] true
  ## ```
  if picksItems(indices):
    fail("a write into what an array between the brackets picked: that is a copy, and the write " &
         "would be lost. Write through one pair of brackets, a[mask] = x")
  result = index(a, indices)

# ---- Two lists of positions

proc inWay(indices: openArray[Index]; way: IndexWay): seq[Index] =
  result = @[]
  for i in indices:
    var one = i
    one.way = way
    result.add one

proc inPairs*(indices: openArray[Index]): seq[Index] =
  ## The indices, with their arrays of positions taken in pairs: `a.pointsAt(i, j)` is
  ## `index(a, inPairs([toIndex(i), toIndex(j)]))`.
  ##
  ## ```nim
  ## let a = reshape(arange(12), [3, 4])
  ## echo index(a, inPairs([toIndex(@[0, 1]), toIndex(@[3, 0])]))
  ## ```
  ## ```text
  ## [3, 4]
  ## ```
  result = inWay(indices, wayPairs)

proc inBlock*(indices: openArray[Index]): seq[Index] =
  ## The indices, with their arrays of positions taken as a block: `a.blockAt(i, j)` is
  ## `index(a, inBlock([toIndex(i), toIndex(j)]))`.
  ##
  ## ```nim
  ## let a = reshape(arange(12), [3, 4])
  ## echo index(a, inBlock([toIndex(@[0, 1]), toIndex(@[3, 0])]))
  ## ```
  ## ```text
  ## [[3, 0], [7, 4]]
  ## ```
  result = inWay(indices, wayBlock)

template pointsAt*(a: Array; i, j: untyped): Array =
  ## The items at pairs of positions: `a.pointsAt(rows, columns)` is the item (rows[0], columns[0]),
  ## then (rows[1], columns[1]) and so on. It is what NumPy reads in `a[rows, columns]`. The lists
  ## broadcast together, and a number, a range or `_` may stand beside them, as between the brackets.
  ## The answer is a copy; `a.pointsAt(rows, columns) += 1` still changes `a`, and `setPointsAt` writes.
  ##
  ## ```nim
  ## let a = reshape(arange(12), [3, 4])
  ## echo a.pointsAt([0, 1, 2], [3, 0, 1])
  ## echo fails(a[@[0, 1, 2], @[3, 0, 1]])
  ## ```
  ## ```text
  ## [3, 4, 9]
  ## true
  ## ```
  index(a, inPairs([ix(i), ix(j)]))

template pointsAt*(a: Array; i, j, k: untyped): Array = index(a, inPairs([ix(i), ix(j), ix(k)]))
template pointsAt*(a: Array; i, j, k, l: untyped): Array = index(a, inPairs([ix(i), ix(j), ix(k), ix(l)]))

template blockAt*(a: Array; i, j: untyped): Array =
  ## Every row with every column: `a.blockAt(rows, columns)` is a table with a row for each of
  ## `rows` and a column for each of `columns`. It is what Julia and R read in `a[rows, columns]`, and
  ## NumPy in `a[np.ix_(rows, columns)]`. A mask of one axis may stand for a list, and `_`, a range or a
  ## number between the lists. The answer is a copy; `a.blockAt(rows, columns) += 1` still
  ## changes `a`, and `setBlockAt` writes.
  ##
  ## ```nim
  ## let a = reshape(arange(12), [3, 4])
  ## echo a.blockAt([2, 0], [3, 0])
  ## echo a.blockAt(a[_, 0] > 0, [1, 2])
  ## ```
  ## ```text
  ## [[11, 8], [3, 0]]
  ## [[5, 6], [9, 10]]
  ## ```
  index(a, inBlock([ix(i), ix(j)]))

template blockAt*(a: Array; i, j, k: untyped): Array = index(a, inBlock([ix(i), ix(j), ix(k)]))
template blockAt*(a: Array; i, j, k, l: untyped): Array = index(a, inBlock([ix(i), ix(j), ix(k), ix(l)]))

# ---- Writing

proc maskOver(p: Picked): Array {.canFail.} =
  ## The mask in a shape that broadcasts to the part it picks from.
  var s: seq[int] = @[]
  var k = 0
  while k < p.at:
    s.add 1
    k = k + 1
  for n in shape(p.by[0]): s.add n
  while s.len < ndim(p.part): s.add 1
  result = reshape(p.by[0], s)

proc writePicked(p: Picked; value: Array) {.canFail.} =
  ## Writes into the items the arrays pick. One value through a mask is a choice for every
  ## item, which needs no count. Anything else is a write at positions.
  if isMask(p.by[0]) and ndim(value) == 0:
    writeWhere(p.part, maskOver(p), value)
    return
  if not has(p.part.backend, capIndexed):
    fail("the backend " & name(p.part.backend) & " takes one value through a mask between the " &
         "brackets, and no other write: `where(mask, x, a)` gives a new array")
  let at = places(p)
  let s = shape(p.part)
  var want: seq[int] = @[]
  var k = 0
  while k < p.at:
    want.add s[k]
    k = k + 1
  if isMask(p.by[0]): want.add int(item(countNonzero(at), []).i)
  else:
    for n in shape(at): want.add n
  k = p.at + p.axes
  while k < s.len:
    want.add s[k]
    k = k + 1
  var fits = false
  discard broadcastStrides(shape(value), rowStrides(shape(value)), want, fits)
  if not fits:
    fail((if isMask(p.by[0]): "a mask with " & $want[p.at] & " trues" else: "the positions between the brackets") &
         " picks a shape " & shapeText(want) & ", and the values have the shape " & shapeText(shape(value)))
  scatter(p.part, at, p.at, p.axes, broadcastTo(value, want))

proc assign*(a: Array; indices: openArray[Index]; value: Array) {.canFail.} =
  ## What the brackets write: `a[i, j] = value` is `assign(a, [toIndex(i), toIndex(j)], value)`.
  ## The value is an array, whose shape broadcasts to the part written, or one number, which
  ## fills it. It takes the array's dtype; a float into an array of integers fails (NumPy cuts
  ## its fraction off silently). Every array that shares the numbers sees the write. Fails on
  ## a read-only array, and on a backend whose arrays are not written to.
  ##
  ## Through a mask it writes one value for every true, or one value per true, in order;
  ## through positions, one value per position, and a position named twice keeps the last.
  ## One value through a mask can be recorded, so it works on every backend with `capMasked`.
  ##
  ## ```nim
  ## let a = zeros([2, 3], dtInt64)
  ## assign(a, [toIndex(0)], asarray([1, 2, 3]))
  ## assign(a, [toIndex(1), toIndex(1 .. 2)], 9)
  ## echo a
  ## assign(a, [toIndex(a == 9)], asarray([7, 8]))
  ## echo a
  ## ```
  ## ```text
  ## [[1, 2, 3], [0, 9, 9]]
  ## [[1, 2, 3], [0, 7, 8]]
  ## ```
  if kind(dtype(value)) == dkFloat and (kind(dtype(a)) == dkSigned or kind(dtype(a)) == dkUnsigned):
    fail("writing " & name(dtype(value)) & " into an array of " & name(dtype(a)) &
         " would lose the fractions: convert the value first, with astype")
  let given = astype(value, dtype(a), copy = false)      # complex into real fails here
  if picksItems(indices): writePicked(picked(a, indices), given)
  else: write(index(a, indices), given)

proc assignWhere*(a: Array; indices: openArray[Index]; value: Array) {.canFail.} =
  ## `a[mask] = value[mask]`, with a value for every item that the other indices leave, or one
  ## that broadcasts to them: `where(mask, value, a)`, written into `a`. No shape depends on the
  ## numbers, so a backend that records can take it.
  ##
  ## ```nim
  ## let a = arange(5)
  ## assignWhere(a, [toIndex(a > 2)], a * 10)
  ## echo a
  ## ```
  ## ```text
  ## [0, 1, 2, 30, 40]
  ## ```
  let p = picked(a, indices)
  if p.by.len != 1 or not isMask(p.by[0]): fail("assignWhere takes one mask between the brackets")
  writeWhere(p.part, maskOver(p), astype(value, dtype(a), copy = false))

proc single(value: Scalar; a: Array): Array {.canFail.} =
  ## One number to write into `a`, as an array with no axes, when `a` can hold it.
  result = filled(dtype(a), @[], fit(value, dtype(a)), backend(a))

proc assign*(a: Array; indices: openArray[Index]; value: float) {.canFail.} =
  assign(a, indices, single(scalar(value), a))

proc assign*(a: Array; indices: openArray[Index]; value: int) {.canFail.} =
  assign(a, indices, single(scalar(value), a))

proc assign*(a: Array; indices: openArray[Index]; value: Complex[float]) {.canFail.} =
  assign(a, indices, single(scalar(value), a))

proc assign*(a: Array; indices: openArray[Index]; value: bool) {.canFail.} =
  assign(a, indices, single(scalar(value), a))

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
  ## let a = reshape(arange(12), [3, 4])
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
  ## let a = zeros([3, 4], dtInt64)
  ## let b = a                      # shares
  ## a[0] = arange(4)
  ## a[1 .. 2, ^1] = 7
  ## a[^1, 0] = 1
  ## echo b
  ## ```
  ## ```text
  ## [[0, 1, 2, 3], [0, 0, 0, 7], [1, 0, 0, 7]]
  ## ```
  assign(placed(a, i), [ix(i)], value)

template `[]=`*(a: Array; i, j, value: untyped) = assign(placed(a, i), [ix(i), ix(j)], value)
template `[]=`*(a: Array; i, j, k, value: untyped) = assign(placed(a, i), [ix(i), ix(j), ix(k)], value)
template `[]=`*(a: Array; i, j, k, l, value: untyped) = assign(placed(a, i), [ix(i), ix(j), ix(k), ix(l)], value)
template `[]=`*(a: Array; i, j, k, l, m, value: untyped) =
  assign(placed(a, i), [ix(i), ix(j), ix(k), ix(l), ix(m)], value)
template `[]=`*(a: Array; i, j, k, l, m, n, value: untyped) =
  assign(placed(a, i), [ix(i), ix(j), ix(k), ix(l), ix(m), ix(n)], value)

template setPointsAt*(a: Array; i, j, value: untyped) =
  ## Writes where `a.pointsAt(i, j)` reads: one value for every point, or a value for each. A point
  ## named twice keeps the last. NumPy's `a[rows, columns] = value`.
  ##
  ## ```nim
  ## let a = zeros([3, 4], dtInt64)
  ## a.setPointsAt([0, 1, 2], [3, 0, 1], asarray([7, 8, 9]))
  ## a.pointsAt([0, 1], [3, 0]) += 10
  ## echo a
  ## ```
  ## ```text
  ## [[0, 0, 0, 17], [18, 0, 0, 0], [0, 9, 0, 0]]
  ## ```
  assign(placed(a, i), inPairs([ix(i), ix(j)]), value)

template setPointsAt*(a: Array; i, j, k, value: untyped) =
  assign(placed(a, i), inPairs([ix(i), ix(j), ix(k)]), value)
template setPointsAt*(a: Array; i, j, k, l, value: untyped) =
  assign(placed(a, i), inPairs([ix(i), ix(j), ix(k), ix(l)]), value)

template setBlockAt*(a: Array; i, j, value: untyped) =
  ## Writes where `a.blockAt(i, j)` reads: one value, or an array that broadcasts to the block.
  ##
  ## ```nim
  ## let a = zeros([3, 4], dtInt64)
  ## a.setBlockAt([2, 0], [3, 0], asarray([1, 2]))
  ## a.blockAt([0, 1], [1, 2]) += 5
  ## echo a
  ## ```
  ## ```text
  ## [[2, 5, 5, 1], [0, 5, 5, 0], [2, 0, 0, 1]]
  ## ```
  assign(placed(a, i), inBlock([ix(i), ix(j)]), value)

template setBlockAt*(a: Array; i, j, k, value: untyped) =
  assign(placed(a, i), inBlock([ix(i), ix(j), ix(k)]), value)
template setBlockAt*(a: Array; i, j, k, l, value: untyped) =
  assign(placed(a, i), inBlock([ix(i), ix(j), ix(k), ix(l)]), value)
