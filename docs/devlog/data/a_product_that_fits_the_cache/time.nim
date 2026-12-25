## Times the ways of product.nim and lanes.nim, nimarray's `matmul` and Laser's product, which measure.sh builds one program
## each for (`-d:way=...`). Prints a line of JSON: nanoseconds for each multiplication and its addition, the fastest of
## several runs, by shape: `400` for two square tables of side 400, `1797x64x10` for 1797 by 64 times 64 by 10. `count 400` multiplies once, for cachegrind.
import std/[os, strutils]
const way {.strdefine.} = "ours"
when way == "ours": import nimarray
elif way == "laser":
  import arraymancer/laser/tensor/datatypes
  import arraymancer/laser/primitives/matrix_multiplication/gemm
else:
  import product
  when defined(amd64) and not defined(js): import lanes
import nimarray/compat/rows

when defined(js):
  proc now(): float {.importjs: "performance.now()".}      # milliseconds
  proc clock(): float = now() * 1e6
else:
  import std/monotimes
  proc clock(): float = float(getMonoTime().ticks)

proc timed(shape: string; once = false): float =
  let sides = shape.split('x')
  let n = parseInt(sides[0])
  let k = parseInt(sides[(if sides.len == 3: 1 else: 0)])
  let m = parseInt(sides[^1])
  var x = newSeq[float](n * k)
  var y = newSeq[float](k * m)
  var z = newSeq[float](n * m)
  for i in 0 ..< x.len: x[i] = float(i * 7 mod 101) / 101
  for i in 0 ..< y.len: y[i] = float(i * 13 mod 97) / 97
  when way == "ours":
    let a = reshape(asarray(x), @[n, k])
    let b = reshape(asarray(y), @[k, m])
  let muls = n * k * m
  let inner = if once: 1 else: max(1, 2_000_000 div muls)
  let rounds = if once: 1 else: max(3, min(60, 1_000_000_000 div (muls * inner)))
  result = 1e30
  for round in 1 .. rounds:
    let start = clock()
    for again in 1 .. inner:
      when way == "ours": discard matmul(a, b)
      elif way == "laser": gemm_strided(n, m, k, 1.0, addr x[0], k, 1, addr y[0], m, 1, 0.0, addr z[0], m, 1)
      elif way == "byColumns": byColumns(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))
      elif way == "byRows": byRows(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))
      elif way == "plainBlocks": plainBlocks(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))
      elif way == "blocksOfTwo": blocksOfTwo(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))
      elif way == "blocksOfFour": blocksOfFour(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))
      elif way == "blocksOfEight": blocksOfEight(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))
      elif way == "onlyKernel": onlyKernel(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))
      elif way == "blocksInPlace": blocksInPlace(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))
      else: {.error: "no such way: " & way.}
    result = min(result, (clock() - start) / float(inner) / float(muls))

when defined(js):
  const sides = ["10", "100", "400", "1797x64x10"]
  var line = ""
  for n in sides: line.add (if line.len > 0: ", " else: "") & "\"" & n & "\": " & formatFloat(timed(n), ffDecimal, 4)
  echo "{" & line & "}"
elif isMainModule:
  if paramStr(1) == "count": discard timed(paramStr(2), once = true)
  else:
    var line = ""
    for s in commandLineParams():
      line.add (if line.len > 0: ", " else: "") & "\"" & s & "\": " & formatFloat(timed(s), ffDecimal, 4)
    echo "{" & line & "}"
