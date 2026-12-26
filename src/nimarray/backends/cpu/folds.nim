## Internal: the loops of the reductions and of the running folds, and the plan of their walk.
import ../../dtypes, ../../ops, ../../kernels, ../../plain, ../../complexkernels, ../../shapes
import ../../compat/[failing, single, numbers, rows, wrapping, handing]
import buffers, loops
include ../../compat/canfail

when not defined(js) and not defined(nimony):
  # C's `sqrt` must tell a global variable about a negative number, and an operation may stop the
  # program at a NaN: nobody asks for either here, and without them a C compiler takes several
  # square roots at a time. No value changes.
  {.localPassC: "-fno-math-errno -fno-trapping-math".}

# ---- Reduced
#
# A reduction folds some axes away. For most of them the order does not matter. For a sum of
# floats it does, to the last bit, and NumPy's order is not the reading order. It walks the
# array as it lies in memory, the axis with the smallest stride innermost; where the
# innermost run is folded whole it adds the run in pairs (`pairwiseSum`); and where the runs
# that are folded together do not continue each other in memory, it first gathers them in a
# row, up to 8192 items at a time, and adds that row in pairs. `foldPlan` walks the same way, so
# the sums have NumPy's bits, also through a view (the post *The first thirty functions*
# tells how the rule was found, and checks it on thousands of views).

const gatherLimit* = 8192
  # how many items NumPy's iterator gathers in a row at most: the size of its buffer

type
  Gather* = object
    ## The folded runs gathered in a row: where the items of one block are from where the walk
    ## stops (`core`), and how many blocks follow each other (`rows`, each `rowStep` further),
    ## of which `chunk` at a time make a row. No gathering: `core` is empty.
    core*: seq[int]
    rows*, rowStep*, chunk*: int

proc foldPlan*(w: var Walk; a: CpuArray; reduced: seq[bool]; gather: bool; g: var Gather; os: var seq[int]) =
  ## The walk of a reduction: `i` is the position in the array's buffer and `j` in the answer,
  ## which is one block with the axes that are kept, in the order they have in the array's
  ## memory: `os` gets the answer's stride along each axis of the array. A run whose step in the
  ## answer (`sj`) is 0 is folded into one item. With `gather`, when folded runs make a row,
  ## the walk stops once per group of rows and `g` says where their items are from there. `w` and
  ## `g` come as they are made, and are filled field by field: JavaScript copies a whole object.
  let n = a.shape.len
  os = newSeq[int](n)
  var strides = a.strides
  var k = 0
  while k < n:
    if a.shape[k] == 1: strides[k] = 0     # an axis of one item steps nowhere
    k = k + 1
  # the order of the axes, innermost first: the reading order, then (NumPy's rule) an axis
  # moves inwards past every axis with a larger stride
  var order = newSeq[int](n)
  k = 0
  while k < n:
    order[k] = n - 1 - k
    k = k + 1
  var outer = 1
  while outer < n:
    let axis = order[outer]
    let mine = abs(strides[axis])
    var place = outer
    var inner = outer - 1
    while inner >= 0:
      let theirs = abs(strides[order[inner]])
      if mine != 0 and theirs != 0:
        if theirs <= mine: break
        place = inner
      inner = inner - 1
    var m = outer
    while m > place:
      order[m] = order[m - 1]
      m = m - 1
    order[place] = axis
    outer = outer + 1
  var step = 1
  k = 0
  while k < n:
    let axis = order[k]
    if not reduced[axis] and a.shape[axis] != 1:
      os[axis] = step
      step = step * a.shape[axis]
    k = k + 1
  # neighbours that continue each other, in the array and in the answer, become one run
  var lens: seq[int] = @[]
  var sis: seq[int] = @[]
  var sos: seq[int] = @[]
  k = 0
  while k < n:
    let axis = order[k]
    let length = a.shape[axis]
    let si = strides[axis]
    let so = os[axis]
    var merged = false
    if lens.len > 0:
      let c = lens.len - 1
      let n0 = lens[c]
      let fitsIn = (n0 == 1 and sis[c] == 0) or (length == 1 and si == 0) or sis[c] * n0 == si
      let fitsOut = (n0 == 1 and sos[c] == 0) or (length == 1 and so == 0) or sos[c] * n0 == so
      if fitsIn and fitsOut:
        lens[c] = n0 * length
        if sis[c] == 0: sis[c] = si
        if sos[c] == 0: sos[c] = so
        merged = true
    if not merged:
      lens.add length
      sis.add si
      sos.add so
    k = k + 1
  if lens.len == 0:
    lens.add 1
    sis.add 0
    sos.add 0
  # the folded runs that are gathered in a row: the innermost ones, while the row is short
  var gathered = 1
  var chunked = 0                          # 1 when the next axis is gathered a part at a time
  if gather and sos[0] == 0:
    var total = lens[0]
    while gathered < lens.len and sos[gathered] == 0 and total * lens[gathered] <= gatherLimit:
      total = total * lens[gathered]
      gathered = gathered + 1
    if gathered < lens.len and sos[gathered] == 0 and gatherLimit div total > 1:
      # the next axis does not fit whole: as many of its blocks as fit make a row
      chunked = 1
      g.rows = lens[gathered]
      g.rowStep = sis[gathered]
      g.chunk = gatherLimit div total
  w.i = a.offset
  w.n = lens[0]
  w.si = sis[0]
  w.sj = sos[0]
  w.runs = 1
  if gathered > 1 or chunked == 1:
    g.core = @[0]
    k = gathered - 1
    while k >= 0:                          # the outermost of them first: reading order
      var next: seq[int] = @[]
      for base in g.core:
        var m = 0
        while m < lens[k]:
          next.add base + m * sis[k]
          m = m + 1
      g.core = next
      k = k - 1
    w.n = 1
    w.si = 0
    w.sj = 0
  k = lens.len - 1
  while k >= gathered + chunked:
    w.outer.add lens[k]
    w.sx.add sis[k]
    w.sy.add sos[k]
    w.index.add 0
    w.runs = w.runs * lens[k]
    k = k - 1

when not defined(nimony):
  {.push checks: off.}

proc rowAdded*[T: Plain](z: Row[T]; j, sj: int; x: Row[T]; i, si, n: int) =
  ## Adds a run of `x` to a run of `z`, item by item.
  var k = 0
  if si == 1 and sj == 1:
    while k < n:
      z[j + k] = plain(bAdd, z[j + k], x[i + k])
      k = k + 1
  else:
    while k < n:
      z[j + k * sj] = plain(bAdd, z[j + k * sj], x[i + k * si])
      k = k + 1

proc rowsSummed*[T: Plain](w: var Walk; g: Gather; x, z: Row[T]; wide: var seq[T]; none: T) {.noinline.} =
  let span = g.core.len
  eachRun(w):
    if span > 0:
      # folded runs that do not continue each other: gathered in a row, added in pairs
      let row = rowToWrite(wide)
      var done = 0
      while done < g.rows:
        let rows = min(g.chunk, g.rows - done)
        var at = 0
        var t = 0
        while t < rows:
          let start = atI + (done + t) * g.rowStep
          var k = 0
          while k < span:
            row[at] = x[start + g.core[k]]
            at = at + 1
            k = k + 1
          t = t + 1
        z[atJ] = plain(bAdd, z[atJ], pairwiseSum(row, 0, 1, at, none))
        done = done + rows
    elif w.sj == 0:
      # a run folded into one item: added in pairs
      z[atJ] = plain(bAdd, z[atJ], pairwiseSum(x, atI, w.si, w.n, none))
    else:
      # each item of the run goes to its own item of the answer
      rowAdded(z, atJ, w.sj, x, atI, w.si, w.n)

const laneRow = (when defined(js): 100 else: 16)
  # from how many numbers eight lanes are worth it: on JavaScript they are a small array, made for each row

proc laneLargest*[T: Plain](op: BinaryOp; first: T; x: Row[T]; i, n: int): T =
  ## The larger or the smaller of `first` and the `n` items from `i`. They are folded eight at a
  ## time into eight numbers, so that no item waits for the one before, and those at the end.
  result = first
  var k = 0
  template folding(theOp: BinaryOp) =
    if n >= laneRow:
      var lanes = [x[i], x[i + 1], x[i + 2], x[i + 3], x[i + 4], x[i + 5], x[i + 6], x[i + 7]]
      k = 8
      while k + 8 <= n:
        var t = 0
        while t < 8:
          lanes[t] = plain(theOp, lanes[t], x[i + k + t])
          t = t + 1
        k = k + 8
      var t = 0
      while t < 8:
        result = plain(theOp, result, lanes[t])
        t = t + 1
    while k < n:
      result = plain(theOp, result, x[i + k])
      k = k + 1
  if op == bMaximum: folding(bMaximum)
  else: folding(bMinimum)

const
  shortRow = 32          # shorter runs than this are folded many at a time
  rowsAtOnce = 128       # so many of them, whose numbers stay near the processor (32 KB for 32 float64)

proc rowsLargest*[T: Plain](op: BinaryOp; w: var Walk; x, z: Row[T]) {.noinline.} =
  ## The larger or the smaller of what is there and of each item.
  let inner = w.outer.len - 1
  let short = w.sj == 0 and w.n < shortRow and inner >= 0 and w.runs > 0 and w.outer[inner] >= 4 and w.sy[inner] != 0
  template folding(theOp: BinaryOp) =
    if short:
      # The first number of each of many rows, then the second of each, and so on: no number waits for the one
      # before it, and a processor compares several rows at a time. Each row still meets its numbers in order
      var rows = 1
      var stepI = 0
      var stepJ = 0
      takeInnermost(w, rows, stepI, stepJ)
      let n = w.n
      let si = w.si
      while nextRun(w):
        var done = 0
        while done < rows:
          let some = min(rowsAtOnce, rows - done)
          let i = w.i + done * stepI
          let j = w.j + done * stepJ
          var k = 0
          while k < n:
            let from0 = i + k * si
            var r = 0
            if stepJ == 1:
              while r < some:
                z[j + r] = plain(theOp, z[j + r], x[from0 + r * stepI])
                r = r + 1
            else:
              while r < some:
                z[j + r * stepJ] = plain(theOp, z[j + r * stepJ], x[from0 + r * stepI])
                r = r + 1
            k = k + 1
          done = done + some
      return
    eachRun(w):
      if w.sj == 0 and w.si == 1: z[atJ] = laneLargest(theOp, z[atJ], x, atI, w.n)
      else:
        let i = atI
        let j = atJ
        let n = w.n
        let si = w.si
        let sj = w.sj
        var k = 0
        if si == 1 and sj == 1:
          while k < n:
            z[j + k] = plain(theOp, z[j + k], x[i + k])
            k = k + 1
        else:
          while k < n:
            z[j + k * sj] = plain(theOp, z[j + k * sj], x[i + k * si])
            k = k + 1
  if op == bMaximum: folding(bMaximum)
  else: folding(bMinimum)

template folding*(w: var Walk; xlen, zlen: int; z, body: untyped) =
  ## A fold with `total`, what is folded so far, kept beside the loop when a run goes into one item:
  ## written to memory each time, every item would wait for the one before to be read back.
  checkWalk(w, xlen, zlen, uncounted)
  # `eachRun`, written out: Nimony does not hand on a name that goes through two templates
  var rows = 1
  var stepI = 0
  var stepJ = 0
  takeInnermost(w, rows, stepI, stepJ)
  while nextRun(w):
    var row = 0
    while row < rows:
      var i {.inject.} = w.i + row * stepI
      let at = w.j + row * stepJ
      let si = w.si
      let last = w.n
      var k = 0
      if w.sj == 0:
        var total {.inject.} = z[at]
        while k < last:
          body
          i = i + si
          k = k + 1
        z[at] = total
      else:
        var j = at
        let sj = w.sj
        while k < last:
          var total {.inject.} = z[j]
          body
          z[j] = total
          i = i + si
          j = j + sj
          k = k + 1
      row = row + 1

template asking*(op: ReduceOp; w: var Walk; xlen, zlen: int; z, holds: untyped) =
  ## A question to every item, `holds`, of the item at `i`. With `rSum` the answer is how many say yes,
  ## with `rAny` a 1 when one of them does, and with `rAll` a 0 when one does not: these two stop
  ## reading a run there. The items of a run in a row that goes into one are taken 128 at a time, and
  ## those that say yes are counted in a byte, so that a processor asks sixteen at a time.
  checkWalk(w, xlen, zlen, uncounted)
  while nextRun(w):
    if w.sj == 0 and w.si == 1:
      var total = z[w.j]
      let last = w.i + w.n
      var at = w.i
      while at < last:
        let start = at
        let stop = min(start + 128, last)
        var yes = 0'u8
        var i {.inject.} = start
        while i < stop:
          yes = yes + (if holds: 1'u8 else: 0'u8)
          i = i + 1
        at = stop
        if op == rSum: total = total + int64(yes)
        elif op == rAny:
          if yes > 0'u8:
            total = 1'i64
            at = last
        elif int(yes) < stop - start:
          total = 0'i64
          at = last
      z[w.j] = total
    else:
      var i {.inject.} = w.i
      var j = w.j
      let si = w.si
      let sj = w.sj
      let last = w.n
      var k = 0
      while k < last:
        let yes = holds
        if op == rSum: z[j] = z[j] + (if yes: 1'i64 else: 0'i64)
        elif op == rAny: z[j] = (if yes: 1'i64 else: z[j])
        else: z[j] = (if yes: z[j] else: 0'i64)
        i = i + si
        j = j + sj
        k = k + 1

when defined(js):
  const partItems = 1048576

  template narrowSum(w: var Walk; xlen, zlen: int; z, wrapped: untyped) =
    ## The sum of integers of at most 32 bits. An answer of 64 bits is a BigInt in a browser, and to add each number to
    ## one takes twenty times what adding floats does. A float holds a whole number of up to 53 bits exactly,
    ## so up to a million of them go into one first.
    checkWalk(w, xlen, zlen, uncounted)
    let n = w.n
    let si = w.si
    let sj = w.sj
    if sj == 0:
      eachRun(w):
        var i = atI
        var left = n
        while left > 0:
          let some = min(left, partItems)
          var part = 0.0
          var k = 0
          while k < some:
            part = part + float(xown(i))
            i = i + si
            k = k + 1
          z[atJ] = plus(z[atJ], wrapped(part))
          left = left - some
    else:
      # each number of a run has its own item of the answer, so each item has its own float
      var rows = 1
      var stepI = 0
      var stepJ = 0
      let inner = w.outer.len - 1
      if inner >= 0 and w.sy[inner] == 0: takeInnermost(w, rows, stepI, stepJ)
      var kept: seq[float] = @[]
      hand(kept, unwritten[float](n))
      let parts = rowToWrite(kept)
      while nextRun(w):
        var done = 0
        while done < rows:
          let some = min(rows - done, partItems)
          var k = 0
          while k < n:
            parts[k] = 0.0
            k = k + 1
          var r = 0
          while r < some:
            let i = w.i + (done + r) * stepI
            k = 0
            while k < n:
              parts[k] = parts[k] + float(xown(i + k * si))
              k = k + 1
            r = r + 1
          k = 0
          while k < n:
            z[w.j + k * sj] = plus(z[w.j + k * sj], wrapped(parts[k]))
            k = k + 1
          done = done + some

proc floatProduct*(w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, o):
    folding(w, xlen, olen, orow): total = plain(bMultiply, total, xown(i))

proc floatTruth*(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) {.canFail.} =
  let z = rowToWrite(acc)
  floatTrio(x, x, x):
    if op == rAny: asking(rAny, w, xlen, acc.len, z, xown(i) != 0.0)
    else: asking(rAll, w, xlen, acc.len, z, xown(i) != 0.0)

proc signedFold*(op: ReduceOp; w: var Walk; x: Buffer; z: Row[int64]; zlen: int) {.canFail.} =
  signedTrio(x, x, x):
    case op
    of rSum:
      when defined(js) and nbits < 64: narrowSum(w, xlen, zlen, z, wrappedInt64)
      else: folding(w, xlen, zlen, z): total = total +% xget(i)
    of rProd:
      folding(w, xlen, zlen, z): total = total *% xget(i)
    of rAny: asking(rAny, w, xlen, zlen, z, xown(i) != none)
    of rAll: asking(rAll, w, xlen, zlen, z, xown(i) != none)
    else: discard

proc unsignedFold*(op: ReduceOp; w: var Walk; x: Buffer; z: Row[uint64]; zlen: int) {.canFail.} =
  unsignedTrio(x, x, x):
    if op == rSum:
      when defined(js) and nbits < 64: narrowSum(w, xlen, zlen, z, wrappedUint64)
      else: folding(w, xlen, zlen, z): total = total + xget(i)
    else:
      folding(w, xlen, zlen, z): total = total * xget(i)

proc unsignedTruth*(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) {.canFail.} =
  let z = rowToWrite(acc)
  unsignedTrio(x, x, x):
    if op == rAny: asking(rAny, w, xlen, acc.len, z, xown(i) != none)
    else: asking(rAll, w, xlen, acc.len, z, xown(i) != none)

proc boolFold*(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) {.canFail.} =
  let z = rowToWrite(acc)
  let xs = rowOf(x.b)
  case op
  of rSum: asking(rSum, w, x.b.len, acc.len, z, xs[i])
  of rAny, rMax: asking(rAny, w, x.b.len, acc.len, z, xs[i])
  of rProd, rAll, rMin: asking(rAll, w, x.b.len, acc.len, z, xs[i])
  of rArgmax, rArgmin: discard

proc pairsSummed*[T: Plain](w: var Walk; g: Gather; x, z: Row[T]; wide: var seq[T]; none: T) {.noinline.} =
  ## `rowsSummed`, for complex numbers: the same runs in the same order, each added by
  ## `pairwiseComplexSum`. The walk counts numbers, each of them two floats.
  let span = g.core.len
  while nextRun(w):
    var re = none
    var im = none
    if span > 0:
      let row = rowToWrite(wide)
      var done = 0
      while done < g.rows:
        let rows = min(g.chunk, g.rows - done)
        var at = 0
        var t = 0
        while t < rows:
          let start = w.i + (done + t) * g.rowStep
          var k = 0
          while k < span:
            let p = start + g.core[k]
            row[at] = x[2 * p]
            row[at + 1] = x[2 * p + 1]
            at = at + 2
            k = k + 1
          t = t + 1
        pairwiseComplexSum(row, 0, 2, at div 2, none, re, im)
        z[2 * w.j] = plain(bAdd, z[2 * w.j], re)
        z[2 * w.j + 1] = plain(bAdd, z[2 * w.j + 1], im)
        done = done + rows
    elif w.sj == 0:
      pairwiseComplexSum(x, 2 * w.i, 2 * w.si, w.n, none, re, im)
      z[2 * w.j] = plain(bAdd, z[2 * w.j], re)
      z[2 * w.j + 1] = plain(bAdd, z[2 * w.j + 1], im)
    else:
      rowAdded(z, 2 * w.j, 2 * w.sj, x, 2 * w.i, 2 * w.si, w.n)
      rowAdded(z, 2 * w.j + 1, 2 * w.sj, x, 2 * w.i + 1, 2 * w.si, w.n)

proc complexProduct*(w: var Walk; x, o: Buffer) {.canFail.} =
  complexTrio(x, x, o):
    pairs(w, xlen, olen, uncounted):
      let re = productRe(ore(j), oim(j), xre(i), xim(i), narrow)
      let im = productIm(ore(j), oim(j), xre(i), xim(i), narrow)
      opair(j, re, im)

when not defined(nimony):
  {.pop.}

proc summed*[T: Plain](w: var Walk; g: Gather; x: Numbers[T]; z: var Numbers[T]; none: T) {.canFail.} =
  var wide: seq[T] = @[]
  hand(wide, unwritten[T](g.core.len * min(g.chunk, g.rows)))
  if g.core.len == 0: checkWalk(w, x.len, z.len, uncounted)
  rowsSummed(w, g, rowOf(x), rowToWrite(z), wide, none)

proc pairSummed*[T: Plain](w: var Walk; g: Gather; x: Numbers[T]; z: var Numbers[T]; none: T) {.canFail.} =
  var wide: seq[T] = @[]
  hand(wide, unwritten[T](2 * g.core.len * min(g.chunk, g.rows)))
  if g.core.len == 0: checkWalk(w, x.len div 2, z.len div 2, uncounted)
  pairsSummed(w, g, rowOf(x), rowToWrite(z), wide, none)

when not defined(nimony):
  {.push checks: off.}

proc firstPlaces*[T: Plain](op: BinaryOp; x: Row[T]; lanes: seq[int]; n, step: int; z: Row[int64]) {.noinline.} =
  ## For each lane of `n` items, the first place of its largest or smallest one. A NaN counts as
  ## both. Of a long lane the item is found first, many at a time, and then its place.
  var at = 0
  while at < lanes.len:
    let i = lanes[at]
    var k = 1
    var place = 0
    var best = x[i]
    if n >= 16 and step == 1:
      best = laneLargest(op, best, x, i, n)
      k = 0
      if best != best:
        while x[i + k] == x[i + k]: k = k + 1
      else:
        while x[i + k] != best: k = k + 1
      place = k
    elif op == bMaximum:
      while k < n and best == best:
        let v = x[i + k * step]
        if v > best or v != v:
          best = v
          place = k
        k = k + 1
    else:
      while k < n and best == best:
        let v = x[i + k * step]
        if v < best or v != v:
          best = v
          place = k
        k = k + 1
    z[at] = int64(place)
    at = at + 1

when not defined(nimony):
  {.pop.}

proc firstPlacesIn*(op: BinaryOp; x: Buffer; lanes: seq[int]; n, step: int; z: Row[int64]) =
  case x.dtype
  of dtInt8: firstPlaces(op, rowOf(x.i8), lanes, n, step, z)
  of dtInt16: firstPlaces(op, rowOf(x.i16), lanes, n, step, z)
  of dtInt32: firstPlaces(op, rowOf(x.i32), lanes, n, step, z)
  of dtInt64: firstPlaces(op, rowOf(x.i64), lanes, n, step, z)
  of dtUint8: firstPlaces(op, rowOf(x.u8), lanes, n, step, z)
  of dtUint16: firstPlaces(op, rowOf(x.u16), lanes, n, step, z)
  of dtUint32: firstPlaces(op, rowOf(x.u32), lanes, n, step, z)
  of dtUint64: firstPlaces(op, rowOf(x.u64), lanes, n, step, z)
  of dtFloat32: firstPlaces(op, rowOf(x.f32), lanes, n, step, z)
  of dtFloat64: firstPlaces(op, rowOf(x.f64), lanes, n, step, z)
  of dtBool, dtComplex64, dtComplex128: discard

proc largest*[T: Plain](op: ReduceOp; w: var Walk; x: Numbers[T]; z: var Numbers[T]) {.canFail.} =
  checkWalk(w, x.len, z.len, uncounted)
  rowsLargest((if op == rMax: bMaximum else: bMinimum), w, rowOf(x), rowToWrite(z))

when not defined(nimony):
  {.push checks: off.}

# A running fold goes item by item, whatever the machine. `left` counts what is left of a lane:
# at its end the fold starts again.

template running*(w: var Walk; xlen, zlen, lane: int; again, body: untyped) =
  var left = 0
  pairs(w, xlen, xlen, zlen):
    if left == 0:
      again
      left = lane
    left = left - 1
    body

proc floatScan*(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  floatTrio(x, x, o):
    var run = xown(w.i)
    if sums:
      running(w, xlen, olen, lane, (run = single(0.0))):
        run = plain(bAdd, run, xown(i))
        oown(k, run)
    else:
      running(w, xlen, olen, lane, (run = single(1.0))):
        run = plain(bMultiply, run, xown(i))
        oown(k, run)

proc signedScan*(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  let z = rowToWrite(o.i64)
  var run = 0'i64
  signedTrio(x, x, x):
    if sums:
      running(w, xlen, o.i64.len, lane, (run = 0'i64)):
        run = run +% xget(i)
        z[k] = run
    else:
      running(w, xlen, o.i64.len, lane, (run = 1'i64)):
        run = run *% xget(i)
        z[k] = run

proc unsignedScan*(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  let z = rowToWrite(o.u64)
  var run = 0'u64
  unsignedTrio(x, x, x):
    if sums:
      running(w, xlen, o.u64.len, lane, (run = 0'u64)):
        run = run + xget(i)
        z[k] = run
    else:
      running(w, xlen, o.u64.len, lane, (run = 1'u64)):
        run = run * xget(i)
        z[k] = run

proc boolScan*(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  let z = rowToWrite(o.i64)
  let xs = rowOf(x.b)
  var run = 0'i64
  if sums:
    running(w, x.b.len, o.i64.len, lane, (run = 0'i64)):
      if xs[i]: run = run + 1'i64
      z[k] = run
  else:
    running(w, x.b.len, o.i64.len, lane, (run = 1'i64)):
      if not xs[i]: run = 0'i64
      z[k] = run

proc complexScan*(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  complexTrio(x, x, o):
    var re = 0.0
    var im = 0.0
    running(w, xlen, olen, lane, (re = (if sums: 0.0 else: 1.0); im = 0.0)):
      let br = xre(i)
      let bi = xim(i)
      if sums:
        re = plus(re, br, narrow)
        im = plus(im, bi, narrow)
      else:
        let next = productRe(re, im, br, bi, narrow)
        im = productIm(re, im, br, bi, narrow)
        re = next
      opair(k, re, im)

when not defined(nimony):
  {.pop.}

proc foldNumbers*(op: ReduceOp; w: var Walk; g: Gather; isPairs: bool; x, o: Buffer) {.canFail.} =
  ## The fold of numbers into `o`, which holds what each item starts from. `isPairs`: complex numbers.
  case x.dtype
  of dtFloat32:
    if isPairs and op == rSum: pairSummed(w, g, x.f32, o.f32, 0'f32)
    elif isPairs: complexProduct(w, x, o)
    elif op == rSum: summed(w, g, x.f32, o.f32, 0'f32)
    elif op == rProd: floatProduct(w, x, o)
    else: largest(op, w, x.f32, o.f32)
  of dtFloat64:
    if isPairs and op == rSum: pairSummed(w, g, x.f64, o.f64, 0.0)
    elif isPairs: complexProduct(w, x, o)
    elif op == rSum: summed(w, g, x.f64, o.f64, 0.0)
    elif op == rProd: floatProduct(w, x, o)
    else: largest(op, w, x.f64, o.f64)
  else:
    if op == rMax or op == rMin:
      case x.dtype
      of dtInt8: largest(op, w, x.i8, o.i8)
      of dtInt16: largest(op, w, x.i16, o.i16)
      of dtInt32: largest(op, w, x.i32, o.i32)
      of dtInt64: largest(op, w, x.i64, o.i64)
      of dtUint8: largest(op, w, x.u8, o.u8)
      of dtUint16: largest(op, w, x.u16, o.u16)
      of dtUint32: largest(op, w, x.u32, o.u32)
      of dtUint64: largest(op, w, x.u64, o.u64)
      else: discard
    elif kind(x.dtype) == dkSigned: signedFold(op, w, x, rowToWrite(o.i64), o.i64.len)
    else: unsignedFold(op, w, x, rowToWrite(o.u64), o.u64.len)
