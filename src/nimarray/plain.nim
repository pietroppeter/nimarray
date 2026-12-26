## Internal: the plain operations (`isPlain`), at the width of the numbers, and the sums made of them.
##
## What the loops over plain rows call (`backends/cpu.nim`): one name for every dtype, so that a
## loop is written once. An integer stays at its own width and wraps around by itself, so that a
## processor can compute many bytes at a time; the answers are those of `kernels.nim`.
import ops
import compat/[single, wrapping, rows]

template plainInteger(op: BinaryOp; a, b, answer: untyped) =
  case op
  of bAdd: answer = plus(a, b)
  of bSubtract: answer = minus(a, b)
  of bMultiply: answer = times(a, b)
  of bMaximum: answer = (if a >= b: a else: b)
  else: answer = (if a <= b: a else: b)

proc plain*(op: BinaryOp; a, b: float64): float64 {.inline.} =
  ## One of the operations `isPlain` names, on two numbers of one dtype.
  ##
  ## ```nim
  ## import nimarray/plain
  ## echo plain(bAdd, 127'i8, 1'i8), " ", plain(bDivide, 1.0, 4.0)
  ## ```
  ## ```text
  ## -128 0.25
  ## ```
  case op
  of bAdd: result = a + b
  of bSubtract: result = a - b
  of bMultiply: result = a * b
  of bDivide: result = a / b
  of bMaximum: result = (if a > b or a != a: a else: b)
  else: result = (if a < b or a != a: a else: b)

proc plain*(op: BinaryOp; a, b: float32): float32 {.inline.} =
  # each operation as a float64, then rounded: on C it is the float32 operation itself
  case op
  of bAdd: result = single(float(a) + float(b))
  of bSubtract: result = single(float(a) - float(b))
  of bMultiply: result = single(float(a) * float(b))
  of bDivide: result = single(float(a) / float(b))
  of bMaximum: result = (if a > b or a != a: a else: b)
  else: result = (if a < b or a != a: a else: b)

proc plain*(op: BinaryOp; a, b: int8): int8 {.inline.} = plainInteger(op, a, b, result)
proc plain*(op: BinaryOp; a, b: int16): int16 {.inline.} = plainInteger(op, a, b, result)
proc plain*(op: BinaryOp; a, b: int32): int32 {.inline.} = plainInteger(op, a, b, result)
proc plain*(op: BinaryOp; a, b: int64): int64 {.inline.} = plainInteger(op, a, b, result)
proc plain*(op: BinaryOp; a, b: uint8): uint8 {.inline.} = plainInteger(op, a, b, result)
proc plain*(op: BinaryOp; a, b: uint16): uint16 {.inline.} = plainInteger(op, a, b, result)
proc plain*(op: BinaryOp; a, b: uint32): uint32 {.inline.} = plainInteger(op, a, b, result)
proc plain*(op: BinaryOp; a, b: uint64): uint64 {.inline.} = plainInteger(op, a, b, result)

when defined(js):
  # A browser's engine writes a small procedure into the loop that calls it, but only so many times for each loop: the
  # matrix product has eight, and waited for calls. Where the operation is known when the program is built, which is in
  # every loop, it is written there by Nim (the posts Where a fit spends its time, and Short rows).
  template plain*(op: static BinaryOp; a, b: float64): float64 =
    when op == bAdd: a + b
    elif op == bSubtract: a - b
    elif op == bMultiply: a * b
    elif op == bDivide: a / b
    else:
      let x = a
      let y = b
      when op == bMaximum: (if x > y or x != x: x else: y)
      else: (if x < y or x != x: x else: y)

  template plain*(op: static BinaryOp; a, b: float32): float32 =
    when op == bAdd: single(float(a) + float(b))
    elif op == bSubtract: single(float(a) - float(b))
    elif op == bMultiply: single(float(a) * float(b))
    elif op == bDivide: single(float(a) / float(b))
    else:
      let x = a
      let y = b
      when op == bMaximum: (if x > y or x != x: x else: y)
      else: (if x < y or x != x: x else: y)

  template plainWritten(T: untyped) =
    template plain*(op: static BinaryOp; a, b: T): T =
      when op == bAdd: plus(a, b)
      elif op == bSubtract: minus(a, b)
      elif op == bMultiply: times(a, b)
      else:
        let x = a
        let y = b
        when op == bMaximum: (if x >= y: x else: y)
        else: (if x <= y: x else: y)

  plainWritten(int8)
  plainWritten(int16)
  plainWritten(int32)
  plainWritten(int64)
  plainWritten(uint8)
  plainWritten(uint16)
  plainWritten(uint32)
  plainWritten(uint64)

type Plain* = concept
  ## A type of numbers that has the plain operations, and that can be compared: what a loop over a
  ## plain row is written for, once.
  proc plain(op: BinaryOp; a, b: Self): Self
  proc `==`(a, b: Self): bool
  proc `<`(a, b: Self): bool

# ---- Sums, in NumPy's order

# No index is checked in these: whoever calls them answers for the row.
when not defined(nimony):
  {.push checks: off.}

proc pairwiseBlock[T: Plain](a: Row[T]; at, step, n: int): T {.inline.} =
  ## From 8 to 128 numbers, into eight running sums.
  var r0 = a[at]
  var r1 = a[at + step]
  var r2 = a[at + 2 * step]
  var r3 = a[at + 3 * step]
  var r4 = a[at + 4 * step]
  var r5 = a[at + 5 * step]
  var r6 = a[at + 6 * step]
  var r7 = a[at + 7 * step]
  let whole = n - n mod 8
  var k = 8
  while k < whole:
    let p = at + k * step
    r0 = plain(bAdd, r0, a[p])
    r1 = plain(bAdd, r1, a[p + step])
    r2 = plain(bAdd, r2, a[p + 2 * step])
    r3 = plain(bAdd, r3, a[p + 3 * step])
    r4 = plain(bAdd, r4, a[p + 4 * step])
    r5 = plain(bAdd, r5, a[p + 5 * step])
    r6 = plain(bAdd, r6, a[p + 6 * step])
    r7 = plain(bAdd, r7, a[p + 7 * step])
    k = k + 8
  result = plain(bAdd, plain(bAdd, plain(bAdd, r0, r1), plain(bAdd, r2, r3)),
                 plain(bAdd, plain(bAdd, r4, r5), plain(bAdd, r6, r7)))
  while k < n:
    result = plain(bAdd, result, a[at + k * step])
    k = k + 1

proc pairwiseSum*[T: Plain](a: Row[T]; at, step, n: int; none: T): T =
  ## The sum of `n` floats of a row, the first at `at` and each next one `step` further, added in
  ## the order NumPy adds them: not left to right, but in pairs. Fewer than 8 are added in
  ## order. Up to 128 go into eight running sums, one item in turn to each, which are added
  ## two by two at the end. More than that are cut in two halves, each summed this way. The
  ## rounding errors of a long sum then grow much more slowly than left to right, and the
  ## answer has NumPy's bits. Each sum is rounded to the type of the row, and `none` is its zero.
  ## No index is checked: whoever calls it answers for the row.
  ##
  ## ```nim
  ## var tenths: seq[float] = @[]
  ## for k in 0 ..< 10: tenths.add 0.1
  ## var inOrder = 0.0
  ## for x in tenths: inOrder = inOrder + x
  ## echo inOrder, " ", sum(asarray(tenths))
  ## ```
  ## ```text
  ## 0.9999999999999999 1.0
  ## ```
  if n < 8:
    result = none
    var k = 0
    while k < n:
      result = plain(bAdd, result, a[at + k * step])
      k = k + 1
  elif n <= 128:
    # written apart for numbers that follow each other, which a processor adds two at a time
    if step == 1: result = pairwiseBlock(a, at, 1, n)
    else: result = pairwiseBlock(a, at, step, n)
  else:
    var half = n div 2
    half = half - half mod 8
    result = plain(bAdd, pairwiseSum(a, at, step, half, none), pairwiseSum(a, at + half * step, step, n - half, none))

proc pairwiseComplexSum*[T: Plain](a: Row[T]; at, step, n: int; none: T; re, im: var T) =
  ## The sum of `n` complex numbers of a row of pairs, into `re` and `im`: the first pair at `at`, each
  ## next one `step` floats further. NumPy's order is `pairwiseSum`'s, but it counts floats, two for
  ## each number: so there are four running sums, not eight, and a block has 64 numbers.
  var r0 = none
  var i0 = none
  if n < 4:
    var k = 0
    while k < n:
      r0 = plain(bAdd, r0, a[at + k * step])
      i0 = plain(bAdd, i0, a[at + k * step + 1])
      k = k + 1
  elif n <= 64:
    r0 = a[at]
    i0 = a[at + 1]
    var r1 = a[at + step]
    var i1 = a[at + step + 1]
    var r2 = a[at + 2 * step]
    var i2 = a[at + 2 * step + 1]
    var r3 = a[at + 3 * step]
    var i3 = a[at + 3 * step + 1]
    let whole = n - n mod 4
    var k = 4
    while k < whole:
      let p = at + k * step
      r0 = plain(bAdd, r0, a[p])
      i0 = plain(bAdd, i0, a[p + 1])
      r1 = plain(bAdd, r1, a[p + step])
      i1 = plain(bAdd, i1, a[p + step + 1])
      r2 = plain(bAdd, r2, a[p + 2 * step])
      i2 = plain(bAdd, i2, a[p + 2 * step + 1])
      r3 = plain(bAdd, r3, a[p + 3 * step])
      i3 = plain(bAdd, i3, a[p + 3 * step + 1])
      k = k + 4
    r0 = plain(bAdd, plain(bAdd, r0, r1), plain(bAdd, r2, r3))
    i0 = plain(bAdd, plain(bAdd, i0, i1), plain(bAdd, i2, i3))
    while k < n:
      r0 = plain(bAdd, r0, a[at + k * step])
      i0 = plain(bAdd, i0, a[at + k * step + 1])
      k = k + 1
  else:
    var half = n div 2
    half = half - half mod 4
    var r1 = none
    var i1 = none
    pairwiseComplexSum(a, at, step, half, none, r0, i0)
    pairwiseComplexSum(a, at + half * step, step, n - half, none, r1, i1)
    r0 = plain(bAdd, r0, r1)
    i0 = plain(bAdd, i0, i1)
  re = r0
  im = i0

when not defined(nimony):
  {.pop.}
