## Every way of product.nim (and, for Nim 2 on C on an Intel or AMD processor, of lanes.nim) gives the bits of nimarray's
## `matmul`, on shapes that fill the tiles and the blocks and on shapes that do not. targets.sh runs it on the three targets.
when defined(nimony): import std/syncio
import nimarray, nimarray/random, nimarray/compat/rows
import product
when not defined(js) and not defined(nimony) and defined(amd64): import lanes

proc checkProduct*(): string {.raises: ArrayError.} =
  let shapes = @[@[1, 1, 1], @[3, 5, 2], @[4, 256, 8], @[13, 300, 21], @[97, 257, 33], @[100, 3, 100], @[64, 64, 64]]
  let rng = randomState(12)
  var ways = 0
  for s in shapes:
    let x = rng.randomSample(@[s[0] * s[1]])
    let y = rng.randomSample(@[s[1] * s[2]])
    let a = asarray(x) - 0.5
    let b = asarray(y) - 0.5
    let want = toFloats(reshape(a, @[s[0], s[1]]) ∙ reshape(b, @[s[1], s[2]]))
    let left = toFloats(a)
    let right = toFloats(b)
    var z = newSeq[float](want.len)
    let xs = rowOf(left)
    let ys = rowOf(right)
    let zs = rowToWrite(z)
    let n = s[0]
    let k = s[1]
    let m = s[2]
    ways = 0
    template agrees(way: untyped) =
      way
      for i in 0 ..< want.len:
        if z[i] != want[i]: fail("way " & $ways & " has other bits at " & $i)
      ways = ways + 1
    agrees(byColumns(n, k, m, xs, ys, zs))
    agrees(byRows(n, k, m, xs, ys, zs))
    agrees(plainBlocks(n, k, m, xs, ys, zs))
    when not defined(js) and not defined(nimony) and defined(amd64):
      agrees(blocksOfTwo(n, k, m, xs, ys, zs))
      if runs(hasFour):
        agrees(blocksOfFour(n, k, m, xs, ys, zs))
        agrees(onlyKernel(n, k, m, xs, ys, zs))
        agrees(blocksInPlace(n, k, m, xs, ys, zs))
      if runs(hasEight): agrees(blocksOfEight(n, k, m, xs, ys, zs))
  result = "product: ok (" & $ways & " ways, " & $shapes.len & " shapes, the bits of matmul)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkProduct()
  try: main()
  except ArrayError as e: echo e.msg
