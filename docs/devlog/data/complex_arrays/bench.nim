## Times complex arrays: the picture of the Mandelbrot set, 50 turns, with two real arrays (the code
## of the older post), with a complex array, and with only the living points; then one operation at
## a time on 120,000 numbers. Prints one line of JSON, nanoseconds a point or an item, the fastest of
## five rounds of at least 20 ms. Run by measure.sh, on C and in a browser.
import std/monotimes, std/times
import nimarray
import ../what_does_a_plus_b_times_c_cost/timing except nsEach
import ../a_mandelbrot_set_broadcast/mandelbrot as before
import mandelbrot

template nsEach(points: int; body: untyped): float =
  let batch = max(1, 10_000 div points)
  var fastest = 1e30
  for round in 1 .. 5:
    var reps = 0
    var elapsed = 0'i64
    let start = getMonoTime()
    while elapsed < 20_000_000:
      for again in 1 .. batch: body
      reps += batch
      elapsed = (getMonoTime() - start).inNanoseconds
    fastest = min(fastest, float(elapsed) / float(reps))
  fastest

proc run() {.raises: ArrayError.} =
  var sink = 0
  var line = "{\"target\": \"" & targetName() & "\", \"pictures\": ["
  for k, (rows, columns) in [(90, 120), (300, 400)]:
    let points = rows * columns
    let w = before.window(rows, columns)
    let c = plane(rows, columns)
    let expected = toInts(before.turns(w, 50))
    let (whole, some) = (toInts(mandelbrot.turns(c, 50)), toInts(living(c, 50)))
    var differ = 0
    for i, e in expected:
      if whole[i] != e: inc differ
    sure whole == some
    template each(body: untyped): string = r2(nsEach(points, sink += size(body)) / float(points))
    if k > 0: line.add ", "
    line.add "{\"rows\": " & $rows & ", \"columns\": " & $columns & ", \"differ\": " & $differ
    line.add ", \"two_reals\": " & each(before.turns(w, 50))
    line.add ", \"one_complex\": " & each(mandelbrot.turns(c, 50))
    line.add ", \"living\": " & each(living(c, 50)) & "}"
  let z = plane(300, 400) + 0.1
  let x = real(z) + 3.0
  template one(body: untyped): string = r2(nsEach(size(z), sink += size(body)) / float(size(z)))
  line.add "], \"operations\": {\"real add\": " & one(x + x)
  line.add ", \"add\": " & one(z + z)
  line.add ", \"real multiply\": " & one(x * x)
  line.add ", \"multiply\": " & one(z * z)
  line.add ", \"divide\": " & one(z / z)
  line.add ", \"abs\": " & one(abs(z))
  line.add ", \"real exp\": " & one(exp(x))
  line.add ", \"exp\": " & one(exp(z))
  line.add ", \"sqrt\": " & one(sqrt(z))
  line.add ", \"real sum\": " & one(sum(x))
  line.add ", \"sum\": " & one(sum(z))
  line.add "}}"
  echo line
  sure sink >= 0

try: run()
except ArrayError as e: echo e.msg
