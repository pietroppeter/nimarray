## Internal: the loops that sort, and that search in what is sorted.
import ../../dtypes, ../../ops, ../../kernels, ../../plain, ../../complexkernels, ../../shapes
import ../../compat/[failing, single, numbers, rows, wrapping, handing]
import buffers, loops
include ../../compat/canfail

when not defined(js) and not defined(nimony):
  # C's `sqrt` must tell a global variable about a negative number, and an operation may stop the
  # program at a NaN: nobody asks for either here, and without them a C compiler takes several
  # square roots at a time. No value changes.
  {.localPassC: "-fno-math-errno -fno-trapping-math".}

when not defined(nimony):
  {.push checks: off.}

proc comesFirst*[T: Plain](a, b: T; descending: bool): bool {.inline.} =
  ## Whether `a` must come before `b`. A NaN comes last, whether the smallest or the largest
  ## come first, as in NumPy.
  if descending: result = b < a or (b != b and a == a)
  else: result = a < b or (b != b and a == a)

proc laneSorted*[T: Plain](first, second: Row[T]; n: int; descending: bool): bool {.noinline.} =
  ## A merge sort of the `n` numbers of `first`, with `second` to work in: runs of 1, then of 2,
  ## then of 4 are merged, from one row to the other and back. Of two equal items the one that
  ## came first stays first (a stable sort, which is what makes the answer one answer). Which of
  ## two items is taken is added to a count and not jumped on: in numbers without an order a
  ## processor guesses such a jump wrong half of the times. Answers whether the numbers are in
  ## `second` at the end.
  var x = first
  var z = second
  result = false
  var width = 1
  while width < n:
    var lo = 0
    while lo < n:
      let mid = min(lo + width, n)
      let hi = min(lo + 2 * width, n)
      var a = lo
      var b = mid
      var o = lo
      while a < mid and b < hi:
        let u = x[a]
        let v = x[b]
        let later = comesFirst(v, u, descending)
        z[o] = (if later: v else: u)
        b = b + (if later: 1 else: 0)
        a = a + (if later: 0 else: 1)
        o = o + 1
      while a < mid:
        z[o] = x[a]
        a = a + 1
        o = o + 1
      while b < hi:
        z[o] = x[b]
        b = b + 1
        o = o + 1
      lo = hi
    let t = x
    x = z
    z = t
    result = not result
    width = width * 2

proc laneOrdered*[T: Plain](first, second: Row[T]; places, others: Row[int]; n: int; descending: bool): bool {.noinline.} =
  ## The same, and `places` goes where the numbers go: with the number beside its place, nothing
  ## is looked up far away.
  var x = first
  var z = second
  var px = places
  var pz = others
  result = false
  var width = 1
  while width < n:
    var lo = 0
    while lo < n:
      let mid = min(lo + width, n)
      let hi = min(lo + 2 * width, n)
      var a = lo
      var b = mid
      var o = lo
      while a < mid and b < hi:
        let u = x[a]
        let v = x[b]
        let later = comesFirst(v, u, descending)
        z[o] = (if later: v else: u)
        pz[o] = px[(if later: b else: a)]
        b = b + (if later: 1 else: 0)
        a = a + (if later: 0 else: 1)
        o = o + 1
      while a < mid:
        z[o] = x[a]
        pz[o] = px[a]
        a = a + 1
        o = o + 1
      while b < hi:
        z[o] = x[b]
        pz[o] = px[b]
        b = b + 1
        o = o + 1
      lo = hi
    let t = x
    x = z
    z = t
    let u = px
    px = pz
    pz = u
    result = not result
    width = width * 2

proc lanesSorted*[T: Plain](x, first, second: Row[T]; n, lane: int; descending: bool) {.noinline.} =
  ## Sorts each lane of `x`, one after the other in the row, in place.
  var base = 0
  while base < n:
    var k = 0
    while k < lane:
      first[k] = x[base + k]
      k = k + 1
    let sorted = (if laneSorted(first, second, lane, descending): second else: first)
    k = 0
    while k < lane:
      x[base + k] = sorted[k]
      k = k + 1
    base = base + lane

proc lanesOrdered*[T: Plain](x, first, second: Row[T]; order, others: Row[int]; z: Row[int64]; n, lane: int;
                            descending: bool) {.noinline.} =
  var base = 0
  while base < n:
    var k = 0
    while k < lane:
      first[k] = x[base + k]
      order[k] = k
      k = k + 1
    let sorted = (if laneOrdered(first, second, order, others, lane, descending): others else: order)
    k = 0
    while k < lane:
      z[base + k] = int64(sorted[k])
      k = k + 1
    base = base + lane

proc rowsSearched*[T: Plain](x, probes: Row[T]; n, count: int; right: bool; z: Row[int64]) {.noinline.} =
  var k = 0
  while k < count:
    let probe = probes[k]
    # left: the first item that is not before the probe; right: the first one after it
    template goesOn(at: int): bool =
      (if right: not comesFirst(probe, x[at], false) else: comesFirst(x[at], probe, false))
    # Halved without a jump: `lo` moves by half of what is left, or stays, and what is left does not
    # depend on the numbers. A processor guesses the way of a jump, and here half its guesses are wrong.
    var lo = 0
    var left = n
    while left > 1:
      let half = left div 2
      lo = lo + (if goesOn(lo + half - 1): half else: 0)
      left = left - half
    if left == 1: lo = lo + (if goesOn(lo): 1 else: 0)
    z[k] = int64(lo)
    k = k + 1

when not defined(nimony):
  {.pop.}

proc sortedLanes*[T: Plain](x: var Numbers[T]; n, lane: int; descending: bool) =
  var first: seq[T] = @[]
  hand(first, unwritten[T](lane))
  var second: seq[T] = @[]
  hand(second, unwritten[T](lane))
  lanesSorted(rowToWrite(x), rowToWrite(first), rowToWrite(second), n, lane, descending)

proc orderedLanes*[T: Plain](x: Numbers[T]; z: var Numbers[int64]; n, lane: int; descending: bool) =
  var first: seq[T] = @[]
  hand(first, unwritten[T](lane))
  var second: seq[T] = @[]
  hand(second, unwritten[T](lane))
  var order: seq[int] = @[]
  hand(order, unwritten[int](lane))
  var others: seq[int] = @[]
  hand(others, unwritten[int](lane))
  lanesOrdered(rowOf(x), rowToWrite(first), rowToWrite(second), rowToWrite(order), rowToWrite(others), rowToWrite(z), n, lane,
               descending)

proc searched*[T: Plain](x, probes: Numbers[T]; right: bool; z: var Numbers[int64]) =
  rowsSearched(rowOf(x), rowOf(probes), x.len, probes.len, right, rowToWrite(z))

proc sortLanes*(x: Buffer; n, lane: int; descending: bool) =
  ## Sorts each lane of a buffer where it is.
  case x.dtype
  of dtInt8: sortedLanes(x.i8, n, lane, descending)
  of dtInt16: sortedLanes(x.i16, n, lane, descending)
  of dtInt32: sortedLanes(x.i32, n, lane, descending)
  of dtInt64: sortedLanes(x.i64, n, lane, descending)
  of dtUint8: sortedLanes(x.u8, n, lane, descending)
  of dtUint16: sortedLanes(x.u16, n, lane, descending)
  of dtUint32: sortedLanes(x.u32, n, lane, descending)
  of dtUint64: sortedLanes(x.u64, n, lane, descending)
  of dtFloat32: sortedLanes(x.f32, n, lane, descending)
  of dtFloat64: sortedLanes(x.f64, n, lane, descending)
  of dtBool, dtComplex64, dtComplex128: discard

proc orderLanes*(x, o: Buffer; n, lane: int; descending: bool) =
  ## The places the items of each lane would come from, into `o`.
  case x.dtype
  of dtInt8: orderedLanes(x.i8, o.i64, n, lane, descending)
  of dtInt16: orderedLanes(x.i16, o.i64, n, lane, descending)
  of dtInt32: orderedLanes(x.i32, o.i64, n, lane, descending)
  of dtInt64: orderedLanes(x.i64, o.i64, n, lane, descending)
  of dtUint8: orderedLanes(x.u8, o.i64, n, lane, descending)
  of dtUint16: orderedLanes(x.u16, o.i64, n, lane, descending)
  of dtUint32: orderedLanes(x.u32, o.i64, n, lane, descending)
  of dtUint64: orderedLanes(x.u64, o.i64, n, lane, descending)
  of dtFloat32: orderedLanes(x.f32, o.i64, n, lane, descending)
  of dtFloat64: orderedLanes(x.f64, o.i64, n, lane, descending)
  of dtBool, dtComplex64, dtComplex128: discard

proc searchIn*(x, probes: Buffer; right: bool; o: Buffer) =
  ## Where each probe belongs in the sorted `x`, into `o`.
  case x.dtype
  of dtInt8: searched(x.i8, probes.i8, right, o.i64)
  of dtInt16: searched(x.i16, probes.i16, right, o.i64)
  of dtInt32: searched(x.i32, probes.i32, right, o.i64)
  of dtInt64: searched(x.i64, probes.i64, right, o.i64)
  of dtUint8: searched(x.u8, probes.u8, right, o.i64)
  of dtUint16: searched(x.u16, probes.u16, right, o.i64)
  of dtUint32: searched(x.u32, probes.u32, right, o.i64)
  of dtUint64: searched(x.u64, probes.u64, right, o.i64)
  of dtFloat32: searched(x.f32, probes.f32, right, o.i64)
  of dtFloat64: searched(x.f64, probes.f64, right, o.i64)
  of dtBool, dtComplex64, dtComplex128: discard
