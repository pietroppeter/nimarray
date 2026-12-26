## The recording backend runs operations item by item together, 8192 items at a time, and keeps
## an array that is used twice as one step (decision 0054). Neither may show: each program here
## runs on it and on the CPU backend, and the numbers have to be the same bits.
import narry, narry/compat/failing
import std/assertions
when defined(nimony): import std/syncio
include narry/compat/canfail

type Program = enum
  pChain, pTwice, pShared, pStretched, pTransposed, pTurnedOnce, pMixed, pChosen, pBools, pSmall,
  pOneItem, pMasked, pManySums, pComplex, pParts

proc counted(shape: seq[int]; backend: Backend): Array {.canFail.} =
  var n = 1
  for d in shape: n = n * d
  result = reshape(arange(0.0, float(n), backend = backend) / 7.0 - 3.0, shape)

proc answer(p: Program; n: int; backend: Backend): Array {.canFail.} =
  let a = counted(@[n], backend)
  let b = a * 0.5 + 1.0
  case p
  of pChain: result = a * b + a / (b * b + 1.0) - a * 3.0
  of pTwice: result = a + a * a
  of pShared:                       # read by two that come together again, and by one that does not
    let t = a * b
    result = (t + 1.0) * (t - 1.0) + sum(t)
  of pStretched:
    let m = counted(@[3, n], backend)
    result = (m + a) * m - reshape(counted(@[3], backend), @[3, 1]) * 2.0
  of pTransposed:
    let m = counted(@[3, n], backend)
    result = m.T * m.T + 1.0
  of pTurnedOnce:                   # not the same order in memory: a sum would tell
    let m = counted(@[3, n], backend)
    let w = counted(@[n, 3], backend)
    result = sum(m.T * w + w * 0.1, axis = 0)
  of pMixed: result = astype(astype(a, dtInt32) * 3 + 1, dtFloat32) * 0.1
  of pChosen: result = where(a > b, a * 2.0, -b) + 1.0
  of pBools: result = (a > 0.0) and not (b > a * a)
  of pSmall: result = astype(a, dtInt8) * 100 + astype(b, dtInt8)
  of pOneItem: result = a * sum(b) + reshape(sum(a), @[1]) * b
  of pMasked:
    let c = a * 1.0
    let before = c + 1.0
    c[c > 1.0] = 0.0
    result = before * c + c
  of pManySums: result = sum(a * b + 1.0) + sum(b * b - a) + variance(a * a)
  of pComplex:
    let z = complex(a, b)
    result = z * z + z - conj(z) * 2.0
  of pParts:
    let z = complex(a, b) + 1.0
    result = real(z) * imag(z) + real(z * z)

proc sameNumbers(x, y: Array): bool {.canFail.} =
  result = dtype(x) == dtype(y) and shape(x) == shape(y)
  if result: result = $values(x) == $values(y)
  if result and size(x) > 0 and dtype(x) == dtFloat64:
    # the text has every digit of a float; the order in memory shows in a sum
    result = toFloat(sum(x * 0.1)) == toFloat(sum(y * 0.1))

proc programs() {.canFail.} =
  for p in Program:
    for n in [1, 2, 8191, 8192, 8193, 20000]:
      let ours = answer(p, n, bkTape)
      assert sameNumbers(ours, answer(p, n, bkCpu)), $p & " " & $n
      # read again, and used after it was read
      assert sameNumbers(ours, answer(p, n, bkCpu)), $p & " " & $n
      if dtype(ours) == dtFloat64:
        assert sameNumbers(ours * 2.0 + 1.0, answer(p, n, bkCpu) * 2.0 + 1.0), $p & " " & $n

proc keepsWhatIsHeld() {.canFail.} =
  ## Running writes over what is computed in between, never over what a program holds.
  let a = counted(@[20000], bkTape)
  let c = counted(@[20000], bkCpu)
  let t = a * 2.0
  let u = t + 1.0
  let w = u * t
  assert sameNumbers(w, (c * 2.0 + 1.0) * (c * 2.0))
  assert sameNumbers(t, c * 2.0) and sameNumbers(u, c * 2.0 + 1.0) and sameNumbers(a, c)
  let s = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTape)
  let d = s * 2.0
  let e = d + s
  let f = d - s
  assert $values(e + f) == $values(d * 2.0)
  assert $values(d) == "[2.0, 4.0, 6.0]" and $values(s) == "[1.0, 2.0, 3.0]"

proc longLoops() {.canFail.} =
  ## A loop that feeds its answer back: the tape is run on the way, and nothing is computed
  ## twice, or this would never end.
  var x = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTape)
  var y = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkCpu)
  for k in 1 .. 2500:
    x = x * 0.5 + x * 0.25 + 1.0
    y = y * 0.5 + y * 0.25 + 1.0
  assert sameNumbers(x, y)
  for k in 1 .. 60: x = x + x       # two to the sixtieth steps, if a step were copied per use
  for k in 1 .. 60: y = y + y
  assert sameNumbers(x, y)
  for k in 1 .. 1500: x = x + 1.0
  for k in 1 .. 1500: y = y + 1.0
  assert sameNumbers(x, y)

proc failuresLeaveItUsable() {.canFail.} =
  ## What fails while the tape runs fails again, and the arrays it read are as they were.
  when failuresCanBeCaught:
    let a = asarray(@[1, 2, 3], dtInt64, bkTape)
    let t = a * 2
    let wrong = take(t, asarray(@[7], dtInt64, bkTape), 0) + 1
    assert fails(values(wrong))
    assert fails(values(wrong))
    assert $values(t + 1) == "[3, 5, 7]"

  when failuresCanBeCaught:
    # what was recorded in between is read again too, what ran in blocks included
    let b = counted(@[20000], bkTape)
    let u = (b + 1.0) * 2.0
    let v = u * u
    let bad = take(v - u, asarray(@[20001], dtInt64, bkTape), 0) * 2.0
    assert fails(values(bad)) and fails(values(bad))
    let c = counted(@[20000], bkCpu)
    assert sameNumbers(v, ((c + 1.0) * 2.0) * ((c + 1.0) * 2.0)) and sameNumbers(u, (c + 1.0) * 2.0)

proc computesOnce() {.canFail.} =
  ## A loop that carries arrays and reads one number a round: when the tape forgets what it computed
  ## on the way, every round computes all the rounds before it, and this takes hours.
  for backend in [bkTape, bkCpu]:
    var w = zeros(@[10000], backend = backend)
    var speed = zeros(@[10000], backend = backend)
    let aim = counted(@[10000], backend)
    var last = 0.0
    for k in 1 .. 1500:
      let slope = w - aim
      speed = speed * 0.5 + slope
      w -= speed * 0.1
      last = toFloat(sum(slope * slope))
    assert last < 1e-20
    assert sameNumbers(w, aim) or toFloat(max(abs(w - aim))) < 1e-12

type Pair = object
  ## The same array on the two backends.
  tape, cpu: Array

proc matrixOrSame(x: Array): Array {.canFail.} =
  if ndim(x) == 2: result = x.T
  else: result = x[_ .. _ | 2]

proc same(p: Pair): bool {.canFail.} =
  shape(p.tape) == shape(p.cpu) and dtype(p.tape) == dtype(p.cpu) and $values(p.tape) == $values(p.cpu)

proc writesAndParts() {.canFail.} =
  ## Parts of parts are taken, written, computed with and read, in an order made by chance: every
  ## name has to hold on the tape what it holds on the CPU backend, where parts share memory.
  let chance = randomState(5)
  for round in 1 .. 60:
    var all: seq[Pair] = @[]
    let first = arange(24.0, backend = bkCpu)
    all.add Pair(tape: to(first, bkTape), cpu: first)
    all[0].tape = reshape(all[0].tape, @[4, 6])
    all[0].cpu = reshape(all[0].cpu, @[4, 6])
    for step in 1 .. 40:
      let p = all[int(chance.randint(0, all.len))]
      let n = ndim(p.cpu)
      var made = p
      case int(chance.randint(0, 13))
      of 0: (if n > 0 and shape(p.cpu)[0] > 1: made = Pair(tape: p.tape[1 .. _], cpu: p.cpu[1 .. _]))
      of 1: made = Pair(tape: matrixOrSame(p.tape), cpu: matrixOrSame(p.cpu))
      of 2: (if n > 1: made = Pair(tape: p.tape[0], cpu: p.cpu[0]))
      of 3: (if n > 0: made = Pair(tape: flip(p.tape), cpu: flip(p.cpu)))
      of 4: made = Pair(tape: reshape(p.tape, @[-1]), cpu: reshape(p.cpu, @[-1]))
      of 5: (if n > 1: made = Pair(tape: diagonal(p.tape), cpu: diagonal(p.cpu)))
      of 6:                          # in reading order: the tape does not know another one (decision 0116)
        made = Pair(tape: reshape(p.tape * 0.5 + 1.0, shape(p.cpu), copy = true),
                    cpu: reshape(p.cpu * 0.5 + 1.0, shape(p.cpu), copy = true))
      of 7:
        p.tape += 1.0
        p.cpu += 1.0
      of 8:
        p.tape[p.tape > 9.0] = -1.0
        p.cpu[p.cpu > 9.0] = -1.0
      of 9:
        if n > 0:
          p.tape[0] = float(step)
          p.cpu[0] = float(step)
      of 10:
        if n > 0:
          p.tape[@[-1]] *= 2.0
          p.cpu[@[-1]] *= 2.0
      of 11: assert same(p), "round " & $round & ", step " & $step
      else:
        if n > 0:
          p.tape[p.tape < 3.0] += 5.0
          p.cpu[p.cpu < 3.0] += 5.0
      if ndim(made.cpu) > 0: all.add made
    for p in all: assert same(p), "round " & $round
  # the two parts of a complex number, a part that cannot be written, and a read-only whole
  let z = complex(asarray(@[1.0, 2.0], backend = bkTape), asarray(@[3.0, 4.0], backend = bkTape))
  let im = imag(z)
  real(z)[0] = 9.0
  im += 1.0
  assert $z == "[9.0+4.0j, 2.0+5.0j]", $z
  assert refuses((broadcastTo(im, @[2, 2])[0] = 1.0))
  var whole = arange(6, backend = bkTape)
  let part = whole[1 .. 2]
  whole.writeable = false
  assert not part.writeable and refuses(part += 1) and refuses((whole[0] = 1)) and $whole == "[0, 1, 2, 3, 4, 5]"
  # a write that turns out to be out of range changes nothing that was there
  when failuresCanBeCaught:
    let a = arange(4, backend = bkTape)
    let twice = a * 2
    a[@[9]] = 1
    assert fails(values(a)) and $twice == "[0, 2, 4, 6]"

proc run() {.canFail.} =
  programs()
  keepsWhatIsHeld()
  longLoops()
  failuresLeaveItUsable()
  computesOnce()
  writesAndParts()

when failuresCanBeCaught:
  try: run()
  except ArrayError as e:
    echo e.msg
    assert false
else: run()
