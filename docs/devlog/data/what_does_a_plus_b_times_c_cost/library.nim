## Times nimarray itself on `a + b * c`, on a million floats and on ten: the expression as
## it is written, one operation alone (`a + b`), the product and then `+=` over it, the
## longer `a * b + c - d`, and the same expression on the tape backend, which records the
## operations and runs them one by one when the numbers are read. Each answer is used by
## reading its last item, and `read_one_item` times that reading alone. Prints one line of JSON,
## nanoseconds per item. Run by measure.sh on C and in a browser, with `--path:` to src/.
import timing
import nimarray

proc ramp(n: int; first: float): Array =
  ## `n` floats: `first`, then one more at each item, back to `first` every seven.
  var numbers: seq[float]
  newSeq(numbers, n)
  for i in 0 ..< n: numbers[i] = first + float(i mod 7)
  asarray(numbers)

proc lastOf(x: Array): float = toFloat(item(x, [size(x) - 1]))

proc run() =
  var sink = 0.0   # every answer is used, so that none is skipped
  var line = "{\"target\": \"" & targetName() & "\", \"sizes\": ["
  for k, n in sizes:
    let a = ramp(n, 1.0)
    let b = ramp(n, 2.0)
    let c = ramp(n, 3.0)
    let d = ramp(n, 4.0)
    let (ta, tb, tc) = (asarray(valuesOf(toFloats(a)), bkTape), asarray(valuesOf(toFloats(b)), bkTape),
                        asarray(valuesOf(toFloats(c)), bkTape))
    sure lastOf(a + b * c) == toFloats(a)[n - 1] + toFloats(b)[n - 1] * toFloats(c)[n - 1]
    sure toFloats(ta + tb * tc) == toFloats(a + b * c)
    if k > 0: line.add ", "
    line.add "{\"n\": " & $n
    template put(name: string; body: untyped) =
      line.add ", \"" & name & "\": " & r2(nsEach(batchFor(n), body) / float(n))
    put "read_one_item", (sink += lastOf(a))
    put "one_operation", (sink += lastOf(a + b))
    put "expression", (sink += lastOf(a + b * c))
    put "in_place", (let t = b * c; t += a; sink += lastOf(t))
    put "three_operations", (sink += lastOf(a * b + c - d))
    put "tape", (let all = toFloats(ta + tb * tc); sink += all[n - 1])
    put "read_out", (let all = toFloats(a); sink += all[n - 1])
    line.add "}"
  line.add "]}"
  echo line
  sure sink > 0.0

run()
