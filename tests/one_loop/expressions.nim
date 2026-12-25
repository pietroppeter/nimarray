## Formulas that one loop could get wrong. Not a module: `asked.nim` and `plain.nim` include it, the first
## in a module that says `oneLoop()`, and `tests/test_one_loop.nim` compares what the two compute.

proc doubled(x: Array): Array {.canFail.} =
  ## Not a function of the library: it changes its argument.
  x *= 2.0
  result = x

proc withDefault(x: Array; y: Array = asarray(@[1.0]) * 2.0 + 1.0): Array {.canFail.} = y - x * 0.5

proc generic[T](x: Array; v: seq[T]): Array {.canFail.} = x * float(v.len) + x

proc three(into: var seq[Array]; a, b, c: Array) {.canFail.} =
  ## Formulas on any three arrays.
  into.add a + b * c
  into.add (a - b) / (c + 1) - 2 * a
  into.add -a * b + c
  into.add (a * b + a) * b + a
  into.add a ^ 2 - b * 3
  if isRealFloat(dtype(a)): into.add sqrt(abs(a * b)) + a

proc answers*(): seq[Array] {.canFail.} =
  ## The answers of every formula, in order.
  result = @[]
  let a = asarray(@[1.0, 2.0, 4.0, 8.0, -1.0, 0.5])
  let b = asarray(@[0.5, 0.25, 3.0, -2.0, 7.0, 0.1])
  let c = asarray(@[1.5, 1.25, -3.0, 2.0, 9.0, 0.3])
  let square = reshape(copy(a[0 .. 3]), @[2, 2])
  let other = reshape(copy(b[0 .. 3]), @[2, 2])
  three(result, a, b, c)
  three(result, a, a, a)
  three(result, a[2 .. 5], b[1 .. 4], c[0 .. 3])                 # views that start later
  three(result, a[_ | 2], b[_ | 2], c[_ | -2])                   # views with a step
  three(result, square.T, other.T, square)
  three(result, square.T, other.T, other.T)
  three(result, square, other, a[0 .. 1])                        # a row over a table
  three(result, a, mean(b), c)                                   # one number in an array
  three(result, mean(a), mean(b), mean(c))
  three(result, asarray(@[1, 2, 3]), asarray(@[4, 5, 6]), asarray(@[7, 8, 9]))
  three(result, a, astype(b, dtFloat32), c)
  three(result, zeros(@[0]), zeros(@[0]), zeros(@[0]))
  three(result, asarray(@[Inf, -Inf, NaN, -0.0, 0.0, 1e308]), b, c)
  three(result, to(a, bkTape), to(b, bkTape), to(c, bkTape))
  # longer than the blocks the loop works in, with a number in an array
  let long = arange(1000, dtype = dtFloat64) / 7.0
  three(result, long, long[^1 .. 0 | -1], mean(long))
  three(result, long, cos(long), mean(long))
  # every function
  let p = abs(a) + 0.5
  result.add sin(p) * cos(p) + tanh(p)
  result.add log(p) - log1p(p) * expm1(p)
  result.add sqrt(square(p) + negative(p) / 3) + exp(-p)
  # over its own name, while another name holds the numbers
  var x = copy(a)
  let y = x
  for turn in 0 ..< 3: x = x * b + a
  result.add x
  result.add y
  x[0 .. 2] = x[1 .. 3] * 2.0 + x[0 .. 2]
  x += x * b + c
  result.add x
  # a call that changes an array halfway
  let changing = copy(a)
  result.add changing * b + doubled(changing)
  result.add changing + doubled(changing) * b
  result.add (changing * b + c) * 3.0 - doubled(changing)
  # in other places
  result.add withDefault(a)
  result.add generic(a, @[1, 2])
  var z = copy(a)
  while toBool(any(z * 0.5 + 1.0 > 2.0)): z = z * 0.5 - 0.25
  result.add z
  result.add (if ndim(a) == 1: a * b + c else: a)
  result.add mean(a * b + c) * a + exp(-(a ^ 2)) / 2
  result.add (a * b + c)[a * 2.0 - 1.0 > 0.0]

proc failure*(): string =
  ## The message of a formula whose shapes do not go together.
  result = "nothing failed"
  when failuresCanBeCaught:
    try: discard asarray(@[1.0, 2.0]) * 2.0 + asarray(@[1.0, 2.0, 3.0])
    except ArrayError as e: result = e.msg
