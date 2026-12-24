## Runs the toy with many axes on every chain of numpy_cases.txt and compares with what
## NumPy answered: the shape and the items always, the strides and the start for a view.
import std/[strutils, sequtils]
import nd

type Comparison* = object
  chains*, agree*, views*: int
  differences*: seq[string]

proc ints(s: string): seq[int] = s.splitWhitespace.mapIt(parseInt(it))

proc apply(a: Toy; op: string): Toy =
  let words = op.splitWhitespace
  let axis = parseInt(words[1])
  case words[0]
  of "pick": a.pick(axis, parseInt(words[2]))
  of "move": a.moveAxis(axis, parseInt(words[2]))
  of "sum": a.sumAxis(axis)
  of "mean": a.meanAxis(axis)
  of "step": a.slice(axis, step = 2)
  of "rev": a.slice(axis, step = -1)
  else: raiseAssert "no operation '" & op & "'"

proc compareWithNumpy*(cases: string): Comparison =
  var items: seq[int] = @[]
  for i in 0 ..< 36: items.add i - 12
  let start = fromItems(@[2, 3, 2, 3], items)
  for line in cases.splitLines:
    if line.strip.len == 0: continue
    let parts = line.split(" | ")
    var a = start
    for op in parts[0].split("; "): a = a.apply(op)
    inc result.chains
    let shared = a.sharesMemory(start)
    if shared: inc result.views
    var same = a.shape == ints(parts[1]) and shared == (parts[4] == "shared") and a.values == ints(parts[5])
    if same and shared: same = a.strides == ints(parts[2]) and a.offset == parseInt(parts[3])
    if same: inc result.agree
    else: result.differences.add line & "  (toy: " & $a.shape & " " & $a.strides & " " & $a.offset & " " & $shared & ")"

when isMainModule:
  let c = compareWithNumpy(readFile("numpy_cases.txt"))
  for d in c.differences[0 ..< min(5, c.differences.len)]: echo "ERROR ", d
  echo c.agree, " of ", c.chains, " chains agree with NumPy; ", c.views, " are views of the start"
