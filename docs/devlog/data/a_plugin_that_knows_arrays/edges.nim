## Expressions that a loop could get wrong, for the post *A plugin that knows arrays*. measure.sh runs it
## without the plugin and with it (-d:joined): the two must print the same, but for the last line.
import nimarray
when defined(joined):
  import onepass
  oneLoop()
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
  when defined(joined): echo "one loop: ", joinedLoops, ", step by step: ", stepByStep

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: echo "ERROR ", e.msg
else: main()
