## Runs the toy array on every chain of numpy_cases.txt and compares with what NumPy answered.
import std/[strutils, sequtils]
import toy, ops

type Comparison* = object
  chains*, agree*, copies*: int
  differences*: seq[string]

proc ints(s: string): seq[int] = s.splitWhitespace.mapIt(parseInt(it))

proc opOf(a: Toy; name: string): Op =
  for op in available(a):
    if op.code == name: return op
  raiseAssert "the toy does not offer '" & name & "' here"

proc compareWithNumpy*(cases: string): Comparison =
  for line in cases.splitLines:
    if line.strip.len == 0: continue
    let parts = line.split(" | ")
    let start = arange(12)
    var a = start
    for name in parts[0].split("; "): a = a.apply(a.opOf(name))
    inc result.chains
    let shared = a.sharesMemory(start)
    if not shared: inc result.copies
    if a.shape == ints(parts[1]) and a.strides == ints(parts[2]) and a.offset == parseInt(parts[3]) and
        shared == (parts[4] == "shared") and a.values == ints(parts[5]):
      inc result.agree
    else:
      result.differences.add line & "  (toy: " & $a.shape & " " & $a.strides & " " & $a.offset & " " & $shared & ")"

when isMainModule:
  let c = compareWithNumpy(readFile("numpy_cases.txt"))
  for d in c.differences[0 ..< min(5, c.differences.len)]: echo "ERROR ", d
  echo c.agree, " of ", c.chains, " chains agree with NumPy; ", c.copies, " end apart from the start"
