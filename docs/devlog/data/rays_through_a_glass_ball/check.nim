## Checks tracer.nim on every backend and both dtypes: against the loops of plain.nim, pixel by pixel, and against what is known
## about light and about a ball of glass. Prints a line for each thing it asked. targets.sh runs it on Nim, on JavaScript and on
## Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
from std/math import sin, cos, arcsin
import narry
import narry/defaults
import tracer, plain

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc largest(x: Array): float {.raises: ArrayError.} = toFloat(max(abs(x)))

proc beam*(heights: openArray[float]; from0: float; like: Array): Rays {.raises: ArrayError.} =
  ## Level rays, side by side at these heights, that go along z from `from0`: light from something very far away.
  let y = expandDims(asarray(heights, like = like), 0)
  let nothing = zerosLike(y)
  Rays(start: concat([nothing, y, nothing + from0], axis = 0), way: concat([nothing, nothing, nothing + 1.0], axis = 0))

proc focus*(index: float; height = 1e-4): float {.raises: ArrayError.} =
  ## How far behind the middle of a ball of radius 1 a level ray at this height crosses the axis.
  let ball = Ball(radius: 1.0)
  let rays = beam([height], -3.0, zeros([1]))
  let out0 = meet(rays, distance(rays, ball), ball, index, inside = 0).through[0]
  toFloat(item(part(out0.start, 2) - part(out0.start, 1) * part(out0.way, 2) / part(out0.way, 1), [0, 0]))

proc sine(way, start, c: Array): Array {.raises: ArrayError.} =
  ## Of the angle between a ray and the line from the centre `c` of the ball to where the ray starts.
  let cosine = dot(way, start - c)
  sqrt(maximum(1.0 - cosine * cosine, 0.0))

proc checkLight(like: Array; near: float) {.raises: ArrayError.} =
  ## What must hold for each ray that meets the ball.
  let scene = scene(index = 1.5, inside = 2)
  let all = eye(camera(), scene, 40, 50, like, 0, 40)
  let far0 = distance(all, scene.glass)
  let mask = reshape(far0 < 1e5, [-1])
  let rays = Rays(start: all.start[_, mask], way: all.way[_, mask])
  let far = far0[_, mask]
  let m = meet(rays, far, scene.glass, scene.index, scene.inside)
  let c = vector(scene.glass.x, scene.glass.y, scene.glass.z, like)
  let into = sine(rays.way, m.mirrored.start, c)
  sure largest(sine(m.mirrored.way, m.mirrored.start, c) - into) < near, "a mirror gives back the angle"
  for k in 0 ..< m.through.len:
    let exit = m.through[k]
    sure largest(dot(exit.way, exit.way) - 1.0) < near, "a direction is one long"
    sure largest(sqrt(dot(exit.start - c, exit.start - c)) - 1.0) < near, "light comes out at the surface"
    sure largest(sine(exit.way, exit.start, c) - into) < near, "light leaves a ball at the angle it came in"
  # Snell, asked of the line between the two sides
  let chord = unit(m.through[0].start - m.mirrored.start)
  sure largest(sine(chord, m.mirrored.start, c) * scene.index - into) < near, "the law of refraction"
  # light can go back the way it came: the ray that comes out, turned round, comes out where the first one went in
  let back = Rays(start: m.through[0].start + 3.0 * m.through[0].way, way: -m.through[0].way)
  let again = meet(back, distance(back, scene.glass), scene.glass, scene.index, 0).through[0]
  sure largest(again.start - m.mirrored.start) < 30.0 * near, "light can go back"

proc checkTracer*(): seq[string] {.raises: ArrayError.} =
  ## Every check, and what was asked.
  const rows = 48
  const columns = 64
  result = @[]
  let want = asarray(plainPicture(camera(), scene(), rows, columns))
  var pictures = 0
  for backend in Backend:
    for dtype in [dtFloat64, dtFloat32]:
      if not held(dtype, backend): continue
      let like = zeros([1], dtype, backend)
      for way in [everyRay, onlyThose]:
        let got = asarray(toFloats(picture(camera(), scene(), rows, columns, like, way = way)))
        let off = abs(got - want)
        # with 32 bits a ray may fall on the other side of the edge of a tile: a few pixels may differ, and no more
        if dtype == dtFloat64: sure largest(off) < 1e-10, "the picture beside the loops"
        else: sure toFloat(mean(astype(off > 0.002, dtFloat64))) < 0.002, "the picture beside the loops, 32 bits"
        inc pictures
      checkLight(like, (if dtype == dtFloat64: 1e-12 else: 2e-3))
  result.add "the loops: " & $pictures & " pictures of " & $rows & " by " & $columns & " are theirs"
  result.add "light: the law of refraction, the mirror, a direction one long, the way back"
  # glass that does not bend is not there
  let clear = scene(index = 1.0)
  for turn in [0.0, 0.7, -0.9, 2.5]:
    let eyes = eye(camera(turn), clear, rows, columns, zeros([1]), 0, rows)
    sure largest(trace(eyes, clear) - colours(eyes, clear)) < 1e-9, "glass with index 1"
  result.add "glass that bends nothing (index 1) cannot be seen"
  # the focus of a ball: n / (2 (n - 1)) radii behind its middle, for rays near the axis
  for index in [1.33, 1.5, 1.8]:
    sure abs(focus(index) - index / (2.0 * (index - 1.0))) < 1e-6, "the focus"
  result.add "the focus: where the books say, for water, glass and heavy glass"

when isMainModule:
  proc main() {.raises: ArrayError.} =
    for line in checkTracer(): echo line
  try: main()
  except ArrayError as e: echo e.msg
