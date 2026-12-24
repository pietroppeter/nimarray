## Times nimarray itself for the post *How array loops get fast*: one operation on floats and
## on bytes, `a + b * c`, twelve operations in a chain, and four other loops. measure.sh runs
## it twice, on the library as it is and on a copy with prototype.diff, each built with
## `-d:release` and with `-d:danger`. Prints one line of JSON, nanoseconds an item.
import timing
import nimarray

proc floats(n: int; first: float): Array =
  var numbers: seq[float]
  newSeq(numbers, n)
  for i in 0 ..< n: numbers[i] = first + float(i mod 7) / 8.0
  asarray(numbers)

proc lastOf(x: Array): float = toFloat(item(x, [size(x) - 1]))

proc run() =
  var sink = 0.0
  var line = "{\"sizes\": ["
  var first = true
  for n in [10, 1000, 100_000, 1_000_000]:
    let a = floats(n, 1.25)
    let b = floats(n, 0.5)
    let c = floats(n, 0.75)
    let p = astype(a * 8.0, dtUint8)
    let q = astype(b * 8.0, dtUint8)
    if not first: line.add ", "
    first = false
    line.add "{\"n\": " & $n
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r3(nsEach(batchFor(n), (sink += lastOf(body))) / float(n))
    sure lastOf(a + b * c) == lastOf(a) + lastOf(b) * lastOf(c)
    put "add", a + b
    put "add_bytes", (block: (let z = p + q; if ndim(z) == 1: a else: b))
    put "expression", a + b * c
    put "chain", (((((a * b + a) * b + a) * b + a) * b + a) * b + a) * b + a
    put "exp", exp(a)
    put "sqrt", sqrt(a)
    put "less", (block: (let z = a < b; if ndim(z) == 1: a else: b))
    line.add ", \"sum\": " & r3(nsEach(batchFor(n), (sink += toFloat(item(sum(a), [])))) / float(n))
    line.add "}"
  line.add "]}"
  echo line
  sure sink > 0.0

run()
