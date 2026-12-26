## Judges the functions of the GPU that a browser has, as on_a_machine.nim does. Build it with `nim js -d:release`, and open a page that
## loads it: the lines go to the console. chrome.js does it in Chromium with its own stand-in for a GPU, SwiftShader.
import std/[asyncjs, strformat]
import narry
import ../../../../tools/judge32
import ask, browser

proc small(x: seq[float]): Floats =
  result = newFloats(x.len)
  for i, v in x: result[i] = v

proc main() {.async.} =
  let g = await openGpu()
  if g == nil:
    echo "machine | no GPU"
    echo "over"
    return
  echo &"machine | {g.name} through a browser"
  let x = numbers(4099'u32, 2000)
  var a, b: seq[float]
  couples(1_000_000, a, b)
  let (gx, ga, gb, cx, cp) = (g.upload(small(x)), g.upload(small(a)), g.upload(small(b)), g.room(x.len), g.room(a.len))
  for f in asked:
    let want = (if f.two: right(f.binary, a, b) else: right(f.unary, x))
    for (which, formula) in {"its own": f.plain, "ours": f.written}:
      if formula == "": continue
      let k = await g.kernel(kernelOf(formula, f.two))
      if f.two: g.run(k, [ga, gb, cp], (a.len + 63) div 64)
      else: g.run(k, [gx, cx], (x.len + 63) div 64)
      let got = await g.download((if f.two: cp else: cx), (if f.two: a.len else: x.len))
      echo line(f, which, judged(f, got, want, (if f.two: a else: x), b))
  echo "over"

discard main()
