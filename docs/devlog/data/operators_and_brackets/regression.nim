## The logistic regression of the post The first thirty functions, written as its formula:
## with operators, a number on either side, in-place updates and brackets. It prints the same
## on Nim 2, on Nimony and on JavaScript (regression.txt). The chances are printed rounded:
## `exp` may differ in its last bit between C and JavaScript (decision 0009).
##   nim r docs/devlog/data/operators_and_brackets/regression.nim
##   nim js -d:nodejs -r docs/devlog/data/operators_and_brackets/regression.nim
##   sh tools/nimonytest.sh docs/devlog/data/operators_and_brackets/regression.nim
when defined(nimony):
  import std/syncio
import nimarray

include nimarray/compat/canfail

proc predict(x, w, b: Array): Array {.canFail.} =
  ## the chance that each row is of the bigger kind
  1 / (1 + exp(-((x @ w) + b)))

proc main() {.canFail.} =
  # petal length and width in cm; the last six are the bigger kind
  let flowers = asarray(@[@[1.4, 0.2], @[1.3, 0.2], @[1.5, 0.4], @[1.7, 0.3], @[1.4, 0.3], @[1.6, 0.2],
                          @[4.7, 1.4], @[4.5, 1.5], @[4.9, 1.5], @[4.0, 1.3], @[4.6, 1.5], @[3.3, 1.0]])
  let kind = asarray(@[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0])

  let w = zeros(2)
  let b = zeros(@[])
  for step in 1 .. 200:
    let error = predict(flowers, w, b) - kind          # one number per flower
    let slope = (matrixTranspose(flowers) @ error) / 12
    w -= 0.5 * slope                                   # in place: w keeps its numbers' home
    b -= 0.5 * mean(error)

  let chance = predict(flowers, w, b)
  echo "chances, in percent: " & $round(100 * chance)
  echo "right: " & $sum(astype((chance > 0.5) == (kind > 0.5), dtInt64)) & " of " & $size(kind)
  # a batch with brackets: the last two small flowers and the first two big ones
  echo "a batch, in percent: " & $round(100 * predict(flowers[4 .. 7], w, b))
  # one column, and one measurement
  echo "the widths: " & $flowers[_, 1]
  echo "the widest petal: " & $toFloat(max(flowers[_, ^1])) & " cm, the last flower's length: " & $toFloat(flowers[^1, 0])

try: main()
except ArrayError as e: echo e.msg
