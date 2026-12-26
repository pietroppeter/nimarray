## Times the picture of the post *Rays through a glass ball* on every backend the program was built with, and checks each picture
## against the loops of plain.nim before it times it. A line for each: what, dtype, how, rows, rays at once, milliseconds (the best
## of several runs, until the numbers are back in the processor's memory). measure.sh says how it is built for each way.
import std/[monotimes, times, strutils]
import narry
import narry/defaults
import tracer, plain

const layoutName = when defined(rayIsARow): "rays as rows" else: "rays as columns"

template best(body: untyped): float =
  ## Milliseconds, the fastest of the runs that fit in half a second, at least three.
  var fastest = 1e30
  var spent = 0.0
  var runs = 0
  while runs < 3 or spent < 500.0:
    let start = getMonoTime()
    body
    let ms = float((getMonoTime() - start).inNanoseconds) / 1e6
    fastest = min(fastest, ms)
    spent += ms
    inc runs
  fastest

proc say(what, dtype, how: string; rows, atOnce: int; ms: float) =
  echo [what, dtype, how, $rows, $atOnce, formatFloat(ms, ffDecimal, 3)].join(" | ")

proc inStrips(rows, columns, high: int; like: Array; way: Way): seq[float] {.raises: ArrayError.} =
  ## The picture, `high` rows of it at a time, so that the tables stay small.
  var first = 0
  while first < rows:
    result.add toFloats(picture(camera(), scene(), rows, columns, like, way = way, first = first, last = min(rows, first + high)))
    first += high

when compileOption("threads") and not defined(js):
  type Part = tuple[rows, columns, first, step: int]
  var sums: array[4, float]
  proc some(p: Part) {.thread.} =
    # strips of 4 rows, dealt like cards: a strip with the glass costs more than one of sky
    var k = p.first
    while k * 4 < p.rows:
      sums[p.first] += plainPicture(camera(), scene(), p.rows, p.columns, k * 4, min(p.rows, k * 4 + 4))[0]
      k += p.step
  proc onFourCores(rows, columns: int) =
    var threads: array[4, Thread[Part]]
    for k in 0 .. 3: createThread(threads[k], some, (rows, columns, k, 4))
    joinThreads(threads)

proc apart(got: seq[float]; want: seq[float]): float =
  ## The share of the numbers that are more than a grey of 256 away.
  var far = 0
  for i in 0 ..< want.len:
    if not (abs(got[i] - want[i]) < 1.0 / 256.0): inc far
  float(far) / float(want.len)

proc main() {.raises: [ArrayError, Exception].} =
  var sink = 0.0
  # the loops do not change with what the program was built with: they are timed once
  const loops = not defined(rayIsARow) and Backend.high == bkTape
  let sizes = when defined(js): @[(120, 160), (240, 320)] else: @[(120, 160), (240, 320), (480, 640), (960, 1280)]
  for (rows, columns) in sizes:
    let want = plainPicture(camera(), scene(), rows, columns)
    if loops: say("a loop for each ray", "float64", "one core", rows, 1, best(sink += plainPicture(camera(), scene(), rows, columns)[0]))
    when compileOption("threads") and not defined(js):
      if loops: say("a loop for each ray", "float64", "four threads", rows, 1, best(onFourCores(rows, columns)))
    for backend in Backend:
      if backend == bkTape or (ord(Backend.high) > ord(bkTape) and backend == bkCpu): continue     # a backend from outside: only that one
      for dtype in [dtFloat64, dtFloat32]:
        if not held(dtype, backend): continue
        let like = zeros([1], dtype, backend)
        for way in Way:
          for high in [rows, 8]:
            if high == 8 and (rows != 240 or way == everyRay): continue
            if rows == 960 and way == everyRay and $backend != "bkGpu": continue     # it takes seconds, and is never the best
            let off = apart(inStrips(rows, columns, high, like, way), want)
            if off > 0.0005: echo "WRONG: ", backend, " ", dtype, " ", way, " ", off
            say($backend, ($dtype).replace("dtF", "f"), layoutName & ", " & $way, rows, high * columns,
              best(sink += inStrips(rows, columns, high, like, way)[0]))
  if sink == 0.1: echo sink

main()
