## Checks the water, the flakes and the heap against formulas that are known. Prints one line. targets.sh runs it on Nim, on JavaScript
## and on Nimony.
when defined(nimony): import std/syncio
import narry
import water, heap, globe, hand

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc largest(a: Array): float {.raises: ArrayError.} = toFloat(max(abs(a)))

proc checkWater(): Water {.raises: ArrayError.} =
  var w = newWater()
  w.complete()
  let m = size(w.fades)
  sure m == 50, "fifty swirls"
  let rng = randomState(30)
  let much = rng.randn([m])
  # nothing piles up, and the water stands still at the glass
  let x = rng.uniform(-0.55, 0.55, [3, 300])
  let slopes = w.flow(much, w.powers.at(x)).slopes
  sure largest(slopes[0, _] + slopes[4, _] + slopes[8, _]) < 1e-9, "nothing piles up"
  sure largest(w.flow(much, w.powers.at(x / vectorNorm(x, axis = 0))).u) < 1e-9, "still at the glass"
  # each swirl holds as much as any other, and nothing of another
  let (px, pw) = places()
  let u = w.flow(much, w.powers.at(px)).u
  sure abs(toFloat(sum(u * u * pw) - vecdot(much, much))) < 1e-8, "the numbers say how much the water moves"
  # carrying itself along and turning move strength between swirls, and make none
  sure abs(toFloat(vecdot(much, w.change(much, asarray([1.0, 2.0, -1.0]))))) < 1e-8, "no strength from nothing"
  # a push that is the same everywhere stirs nothing
  sure largest(w.pushed(w.powers.at(px), broadcastTo(pw, [3, size(pw)]))) < 1e-9, "a push stirs nothing"
  # the slowest swirls fade as the exact ones of a ball: the first zeros of two spherical Bessel functions, squared
  sure abs(toFloat(w.fades[0]) / 20.190729 - 1.0) < 0.003, "how fast the slowest swirls fade"
  sure abs(toFloat(w.fades[3]) / 33.217462 - 1.0) < 0.006, "how fast the next ones fade"
  w

proc checkSnow(w: Water) {.raises: ArrayError.} =
  let down = asarray([0.0, -1.0, 0.0])
  # a flake alone in still water falls at the speed of the formula, flat, and half as fast again on its edge
  var glass = usual()
  glass.many = 2
  var g = newGlobe(glass)
  g.x = asarray([[-0.5, 0.5], [0.0, 0.0], [0.0, 0.0]])
  g.faces = asarray([[0.0, 1.0], [1.0, 0.0], [0.0, 0.0]])
  g.heap = newHeap(toFloats(g.x), g.heap.wide, g.heap.grip)
  for i in 1 .. 30: g.move(down)
  let fell = -g.x[1, _] / g.falls
  sure abs(toFloat(fell[0]) - 1.0) < 0.01, "how fast a flat flake falls"
  sure abs(toFloat(fell[1]) - 1.5) < 0.015, "how fast a flake on its edge falls"
  # a heap: all inside, hardly any overlap, and at rest nothing trembles
  glass.many = 300
  g = newGlobe(glass)
  g.water.carry = w.carry
  for i in 1 .. 690: g.move(down)
  let before = g.x
  for i in 1 .. 15: g.move(down)
  sure largest(g.x - before) == 0.0, "a heap at rest"
  sure toFloat(max(vectorNorm(g.x, axis = 0))) <= 1.0 - g.heap.wide + 1e-3, "inside the glass"
  let gaps = g.x.reshape([3, 300, 1]) - g.x.reshape([3, 1, 300])
  sure toFloat(min(vectorNorm(gaps, axis = 0) + 9.0 * eye(300))) > 1.6 * g.heap.wide, "room for each flake"

proc checkHand() {.raises: ArrayError.} =
  # turned over by the hand, the glass is upside down
  var h = upright()
  var t = 0.0
  while t < lasts[over]:
    let (pushed, turning) = moving(over, t)
    discard h.feels(pushed, turning, 0.001)
    t += 0.001
  sure largest(h.held - asarray([[-1.0, 0.0, 0.0], [0.0, -1.0, 0.0], [0.0, 0.0, 1.0]])) < 0.01, "turned over"

proc checkGlobe*(): string {.raises: ArrayError.} =
  let w = checkWater()
  checkSnow(w)
  checkHand()
  "snow globe: ok"

when isMainModule:
  try: echo checkGlobe()
  except ArrayError as e: echo "failed: ", e.msg
