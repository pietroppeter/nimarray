## Runs every proof of proofs.nim on random arrays, and compares each line with the line before.
import nimarray
import proofs
export proofs

type
  Numbers* = enum
    small      ## whole numbers from -9 to 9
    wide       ## whole numbers from the whole range of an int64: they overflow, and wrap around
    gaussian   ## complex numbers whose two parts are small whole numbers
    real       ## floats between -1 and 1
  Named* = object
    name*: string
    chain*: Chain

proc draw*(rng: RandomState; numbers: Numbers; shape: seq[int]): Array {.raises: ArrayError.} =
  ## Random numbers of a kind.
  case numbers
  of small: rng.randint(-9, 10, shape)
  of wide:
    # three draws of 30 bits, since an `int` of JavaScript holds no more than 32
    let top = 1 shl 30
    (rng.randint(0, top, shape) shl 40) xor (rng.randint(0, top, shape) shl 20) xor rng.randint(0, top, shape)
  of gaussian: complex(rng.randint(-9, 10, shape) * 1.0, rng.randint(-9, 10, shape) * 1.0)
  of real: rng.uniform(-1.0, 1.0, shape)

proc coins*(rng: RandomState; shape: seq[int]): Array {.raises: ArrayError.} =
  ## Random bools.
  rng.randint(0, 2, shape) == 1

proc proofs*(rng: RandomState; numbers: Numbers; most = 5): seq[Named] {.raises: ArrayError.} =
  ## Every proof, once, on arrays of random lengths and random numbers. A length can be zero,
  ## as the lecture allows, where the proof does not ask for an item.
  template some(): int = rng.randint(0, most + 1)
  template one(): int = rng.randint(1, most + 1)
  template list(n: int): Array = draw(rng, numbers, @[n])
  template table(n, m: int): Array = draw(rng, numbers, @[n, m])
  template number(): Array = draw(rng, numbers, @[])
  result = @[]
  result.add Named(name: "The sum of the first n", chain: sumOfTheFirst(some()))
  result.add Named(name: "The sum of the binomials", chain: sumOfBinomials(some()))
  result.add Named(name: "De Morgan for a list", chain: deMorgan(coins(rng, @[one()])))
  let (i, k, j) = (some(), one(), some())
  if numbers in {small, real}:              # the smallest of numbers that wrap around, or are complex, is another matter
    for c in dualities(coins(rng, @[i, k]), coins(rng, @[k, j]), coins(rng, @[i, k]), table(i, k), table(k, j)):
      result.add Named(name: "Dualities", chain: c)
  let n = some()
  for c in partitions(list(n), list(some()), table(n, some()), draw(rng, numbers, @[i, j, n]), coins(rng, @[n]),
                      rng.randint(0, n + 1), rng.randint(0, i + 1), rng.randint(0, j + 1)):
    result.add Named(name: "Partitions", chain: c)
  if numbers != gaussian:                   # complex numbers have no order to sort them in
    for c in distributions(draw(rng, small, @[one()]), some()): result.add Named(name: "Distribution", chain: c)
  let v = some()
  result.add Named(name: "Distributivity", chain: distributivity(number(), list(v), number(), list(v)))
  result.add Named(name: "Newton's symmetric functions", chain: newton(number(), list(some())))
  result.add Named(name: "Two transposes", chain: twoTransposes(draw(rng, numbers, @[i, j, j])))
  let l = some()
  result.add Named(name: "Product over sum", chain: productOverSum(table(i, l), table(l, j), table(l, j)))
  result.add Named(name: "Product of three", chain: productOfThree(table(i, l), table(l, n), table(n, j)))
  result.add Named(name: "Product of polynomials", chain: productOfPolynomials(list(one()), list(one()), number()))
  if numbers in {small, real}:              # a slope is a division
    var y = number()
    while toBool(y == 0): y = number()
    result.add Named(name: "The slope of a secant", chain: secant(list(rng.randint(2, most + 1)), list(some()), y))

proc same*(a, b: Array): bool {.raises: ArrayError.} =
  ## The same shape and, item by item, the same numbers.
  a.shape == b.shape and toBool(all(a == b))

type Tally* = object
  ## One step of a proof, over many trials.
  proof*, apl*, why*: string
  trials*, broken*: int

proc run*(numbers: Numbers; trials: int; seed = 1979; most = 5): seq[Tally] {.raises: ArrayError.} =
  ## Every step of every proof, `trials` times: how often a line was not the same as the one before.
  let rng = randomState(seed)
  result = @[]
  for t in 0 ..< trials:
    let all = proofs(rng, numbers, most)
    var s = 0
    for p in all:
      for l in 1 ..< p.chain.len:
        if t == 0: result.add Tally(proof: p.name, apl: p.chain[l].apl, why: p.chain[l].why, trials: 0, broken: 0)
        inc result[s].trials
        if not same(p.chain[l - 1].value, p.chain[l].value): inc result[s].broken
        inc s
