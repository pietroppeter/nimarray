## Tries Nimony's type plugin `std/deps/avoidtemps` on the toy vectors of vecs.nim, for the
## post *What does `a + b * c` cost?*: counts the copies each way of writing the expression
## makes with and without the plugin, shows what the plugin does to a type that is not a
## value, and times both. Prints lines of JSON. Nimony only:
##   nimony c -d:danger -r avoidtemps.nim
import timing, vecs

proc filled(n: int; first: float): seq[float] =
  newSeq(result, n)
  for i in 0 ..< n: result[i] = first + float(i mod 7)

proc counts() =
  ## How many copies of a whole vector each expression makes. Every operand is used again
  ## after the expression, so that none of them is moved instead of copied.
  let n = 5
  let a = Plain(items: filled(n, 1.0))
  let b = Plain(items: filled(n, 2.0))
  let c = Plain(items: filled(n, 3.0))
  let d = Plain(items: filled(n, 4.0))
  let x = Chained(items: filled(n, 1.0))
  let y = Chained(items: filled(n, 2.0))
  let z = Chained(items: filled(n, 3.0))
  let w = Chained(items: filled(n, 4.0))
  var line = "{\"copies\": ["
  template count(text: string; plain, chained: untyped) =
    copies = 0
    let p: Plain = plain
    let withoutPlugin = copies
    copies = 0
    let q: Chained = chained
    let withPlugin = copies
    sure p.items == q.items
    line.add "{\"expression\": \"" & text & "\", \"plain\": " & $withoutPlugin & ", \"chained\": " & $withPlugin & "}, "
  count "let e = a + b * c", a + b * c, x + y * z
  count "let e = b * c + a", b * c + a, y * z + x
  count "let e = a * b + c - d", a * b + c - d, x * y + z - w
  count "let e = a - (b * c + d)", a - (b * c + d), x - (y * z + w)
  # An assignment to a variable that is already there.
  var p = Plain(items: filled(n, 0.0))
  var q = Chained(items: filled(n, 0.0))
  copies = 0
  p = a + b * c
  let withoutPlugin = copies
  copies = 0
  q = x + y * z
  line.add "{\"expression\": \"e = a + b * c\", \"plain\": " & $withoutPlugin & ", \"chained\": " & $copies & "}]}"
  sure p.items == q.items
  sure a.items[0] == 1.0 and b.items[0] == 2.0 and c.items[0] == 3.0 and d.items[0] == 4.0
  sure x.items[0] == 1.0 and y.items[0] == 2.0 and z.items[0] == 3.0 and w.items[0] == 4.0
  echo line

proc onTypesThatShare() =
  ## The same plugin on two types for which `x = y` copies nothing. For the reference the
  ## plugin rewrites nothing. For the object that holds a reference, `var e = b` shares
  ## `b`'s numbers, so the `e *= c` that follows multiplies `b` itself.
  let a = Shared(items: @[1.0, 1.0])
  let b = Shared(items: @[2.0, 2.0])
  let c = Shared(items: @[3.0, 3.0])
  let e = b * c + a
  let x = Handle(numbers: Numbers(items: @[1.0, 1.0]))
  let y = Handle(numbers: Numbers(items: @[2.0, 2.0]))
  let z = Handle(numbers: Numbers(items: @[3.0, 3.0]))
  let f = y * z + x
  echo "{\"sharing\": {\"expression\": \"let e = b * c + a\", \"b_before\": 2.00, " &
    "\"reference\": {\"e\": " & r2(e.items[0]) & ", \"b_after\": " & r2(b.items[0]) & "}, " &
    "\"handle\": {\"e\": " & r2(f.numbers.items[0]) & ", \"b_after\": " & r2(y.numbers.items[0]) & "}}}"

proc timings() =
  var sink = 0.0
  var line = "{\"target\": \"C, by Nimony\", \"sizes\": ["
  for k, n in sizes:
    let a = Plain(items: filled(n, 1.0))
    let b = Plain(items: filled(n, 2.0))
    let c = Plain(items: filled(n, 3.0))
    let d = Plain(items: filled(n, 4.0))
    let x = Chained(items: filled(n, 1.0))
    let y = Chained(items: filled(n, 2.0))
    let z = Chained(items: filled(n, 3.0))
    let w = Chained(items: filled(n, 4.0))
    if k > 0: line.add ", "
    line.add "{\"n\": " & $n
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r2(nsEach(batchFor(n), body) / float(n))
    put "plain_a_plus_b_times_c", (let e = a + b * c; sink += e.items[n - 1])
    put "chained_a_plus_b_times_c", (let e = x + y * z; sink += e.items[n - 1])
    put "plain_b_times_c_plus_a", (let e = b * c + a; sink += e.items[n - 1])
    put "chained_b_times_c_plus_a", (let e = y * z + x; sink += e.items[n - 1])
    put "plain_three", (let e = a * b + c - d; sink += e.items[n - 1])
    put "chained_three", (let e = x * y + z - w; sink += e.items[n - 1])
    line.add "}"
    sure a.items[0] + b.items[0] + c.items[0] + d.items[0] + x.items[0] + y.items[0] + z.items[0] + w.items[0] == 20.0
  line.add "]}"
  echo line
  sure sink > 0.0

counts()
onTypesThatShare()
timings()
