## Expressions that a loop could get wrong, for the post *A plugin that knows arrays*. measure.sh runs it
## without the plugin, with it asked for, and with it on by default (-d:counted): the three must print the
## same, but for the last line.
import nimarray
import operands
when defined(counted): from nimarray/onepass import joinedLoops, stepByStep
when defined(nimony): import std/syncio
include nimarray/compat/canfail

proc noted(x: Array; name: string): Array =
  echo "  asked for ", name
  result = x

proc tried(name: string; a, b, c: Array) {.canFail.} =
  ## Five expressions on the three arrays.
  echo name
  echo "  ", a + b * c, " ", dtype(a + b * c)
  echo "  ", (a - b) / (c + 1) - 2 * a
  if isRealFloat(dtype(a)): echo "  ", sqrt(abs(a * b)) + a
  if has(backend(a), capViews): echo "  ", strides((a + b) * c)
  echo "  ", sum(-a * b + c)

proc failing(a, b: Array) {.canFail.} =
  echo "shapes that do not go together"
  when failuresCanBeCaught:
    try: echo a * 2.0 + b * a
    except ArrayError as e: echo "  ", e.msg

proc doubled(x: Array): Array {.canFail.} =
  ## Not a function of the library: it changes its argument.
  x *= 2.0
  result = x

proc withDefault(x: Array; y: Array = asarray(@[1.0]) * 2.0 + 1.0): Array {.canFail.} = y - x * 0.5

proc generic[T](x: Array; v: seq[T]): Array {.canFail.} = x * float(v.len) + x

proc others(a, b, c: Array) {.canFail.} =
  echo "a call that changes an array"
  let x = copy(a)
  echo "  ", x * b + doubled(x)
  echo "  ", x + doubled(x) * b
  echo "  ", (x * b + c) * 3.0 - doubled(x)
  echo "in other places"
  echo "  ", withDefault(a), " ", generic(a, @[1, 2]), " ", generic(a, @[0.5])
  var y = copy(a)
  var turns = 0
  while toBool(any(y * 0.5 + 1.0 > 2.0)):
    y = y * 0.5 - 0.25
    turns = turns + 1
  echo "  ", y, " after ", turns
  let half = proc (v: Array): Array {.canFail.} = v * 0.5 + 1
  echo "  ", half(a)
  echo "  ", (if ndim(a) == 1: a * b + c else: a), " ", [a * b + c, a][0]
  echo "  ", mean(a * b + c) * a + exp(-(a ^ 2)) / 2, " ", (a * b + c)[a * 2.0 - 1.0 > 0.0]
  y[1 .. 2] = y[0 .. 1] * 2.0 + y[2 .. 3]
  y += y * 2.0 + a
  echo "  ", y
  echo "the program's own names"
  echo "  ", (Money(cents: 3) + Money(cents: 4) * 2).cents, " ", match(1, 2), " ", fits(1, 2), " ", noMatch()
  echo "every function"
  let p = abs(a) + 0.5
  echo "  ", sin(p) * cos(p) + tanh(p), " ", log(p) - log1p(p) * expm1(p), " ", sqrt(square(p) + negative(p) / 3)
  echo "infinities, NaN, minus zero"
  let odd = asarray(@[Inf, -Inf, NaN, -0.0, 0.0, 1e308])
  echo "  ", odd * odd - odd, " ", -(odd * 0.0) + odd, " ", abs(-odd) / odd, " ", 1 / (odd * -1.0)

proc main() {.canFail.} =
  let a = asarray(@[1.0, 2.0, 4.0, 8.0, -1.0, 0.5])
  let b = asarray(@[0.5, 0.25, 3.0, -2.0, 7.0, 0.1])
  let c = asarray(@[1.5, 1.25, -3.0, 2.0, 9.0, 0.3])
  let none = zeros(@[0])
  let square = reshape(a[0 .. 3], @[2, 2])
  let other = reshape(b[0 .. 3], @[2, 2])
  tried "three arrays", a, b, c
  tried "one array three times", a, a, a
  tried "views that start later", a[2 .. 5], b[1 .. 4], c[0 .. 3]
  tried "views with a step", a[_ | 2], b[_ | 2], c[_ | -2]
  tried "two transposed and one not", square.T, other.T, square
  tried "all transposed", square.T, other.T, other.T
  tried "a row over a table", square, other, a[0 .. 1]
  tried "a number in an array", a, mean(b), c
  tried "integers", asarray(@[1, 2, 3]), asarray(@[4, 5, 6]), asarray(@[7, 8, 9])
  tried "two dtypes", a, astype(b, dtFloat32), c
  tried "nothing at all", none, none, none
  tried "the recording backend", to(a, bkTape)[_], to(b, bkTape), to(c, bkTape)
  echo "over its own name"
  var x = copy(a)
  let y = x
  for turn in 0 ..< 3: x = x * b + a
  echo "  ", x, " ", y
  x[0 .. 2] = x[1 .. 3] * 2.0 + x[0 .. 2]
  x += x * b + c
  echo "  ", x
  echo "in order"
  echo "  ", noted(a, "a") + noted(b, "b") * noted(c, "c")
  failing(a, b[0 .. 3])
  others a, b, c
  when defined(counted): echo "one loop: ", joinedLoops, ", step by step: ", stepByStep

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: echo "ERROR ", e.msg
else: main()
