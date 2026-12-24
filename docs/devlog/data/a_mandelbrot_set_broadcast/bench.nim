## Times the picture of the whole Mandelbrot set, 50 turns, four ways: nimarray's `turns`,
## its `turnsOfTheLiving`, the loops that stop when a point leaves and the loops that do not.
## Then, at one size, each kind of operation of a turn alone, and `turnsOfTheLiving` with
## more turns. Prints one line of JSON: nanoseconds for a point (the whole picture divided by
## its points), and nanoseconds an item for one operation. Run by measure.sh on C and in a
## browser. The clock is a shorter one than that of *What does `a + b * c` cost?*: the
## fastest of five rounds of at least 20 ms, since one picture alone takes up to a second.
import std/monotimes, std/times
import nimarray
# every size has the same proportions, so that each holds the same picture: how many turns a
# point needs depends on what the window shows
import ../what_does_a_plus_b_times_c_cost/timing except nsEach
import mandelbrot, plain

const
  limit = 50
  sizes = when defined(js): @[(9, 12), (90, 120), (300, 400), (384, 512)]
          else: @[(9, 12), (90, 120), (300, 400), (384, 512), (750, 1000)]

template nsEach(points: int; body: untyped): float =
  ## Nanoseconds for one run of `body`; the clock is read once in ten thousand points.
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
  var line = "{\"target\": \"" & targetName() & "\", \"limit\": " & $limit & ", \"pictures\": ["
  for k, (rows, columns) in sizes:
    let w = window(rows, columns)
    let points = rows * columns
    let (cr, ci) = (toFloats(across(w)), toFloats(down(w)))
    let expected = plainTurns(cr, ci, limit)
    sure toInts(turns(w, limit)) == expected and toInts(turnsOfTheLiving(w, limit)) == expected
    sure plainTurnsAll(cr, ci, limit) == expected
    var done = 0
    for e in expected: done += min(limit, e + 1)     # the turn that finds it gone is done too
    template each(body: untyped): string = r2(nsEach(points, body) / float(points))
    if k > 0: line.add ", "
    line.add "{\"rows\": " & $rows & ", \"columns\": " & $columns & ", \"turns_needed\": " & r2(float(done) / float(points))
    line.add ", \"nimarray\": " & each(sink += toInt(item(turns(w, limit), [0, 0])))
    line.add ", \"living\": " & each(sink += toInt(item(turnsOfTheLiving(w, limit), [0, 0])))
    line.add ", \"loops\": " & each(sink += plainTurns(cr, ci, limit)[0])
    line.add ", \"loops_all\": " & each(sink += plainTurnsAll(cr, ci, limit)[0]) & "}"
  # one operation at a time, on 300 by 400 numbers
  let w = window(300, 400)
  let (row, column) = (across(w), down(w))
  let full = row + column
  let mask = full <= 0.0
  let count = zeros(full.shape, dtInt64)
  let points = size(full)
  template one(body: untyped): string = r2(nsEach(points, sink += size(body)) / float(points))
  line.add "], \"operations\": {\"multiply\": " & one(full * full)
  line.add ", \"add\": " & one(full + full)
  line.add ", \"add_row\": " & one(full + row)
  line.add ", \"add_column\": " & one(full + column)
  line.add ", \"times_number\": " & one(2.0 * full)
  line.add ", \"compare\": " & one(full <= 4.0)
  line.add ", \"count\": " & one(count + mask)
  line.add ", \"nonzero\": " & one(nonzero(reshape(mask, @[-1]))[0])
  let kept = nonzero(reshape(mask, @[-1]))[0]
  let flat = reshape(full, @[-1])
  line.add ", \"take_half\": " & one(take(flat, kept)) & "}, \"kept\": " & $size(kept)
  # more turns: the share of points that never leave stops shrinking
  line.add ", \"more_turns\": ["
  let small = window(90, 120)
  let (cr, ci) = (toFloats(across(small)), toFloats(down(small)))
  for k, most in [50, 200, 800]:
    if k > 0: line.add ", "
    template each(body: untyped): string = r2(nsEach(10_800, body) / 10_800.0)
    line.add "{\"limit\": " & $most & ", \"nimarray\": " & each(sink += toInt(item(turns(small, most), [0, 0]))) &
      ", \"living\": " & each(sink += toInt(item(turnsOfTheLiving(small, most), [0, 0]))) &
      ", \"loops\": " & each(sink += plainTurns(cr, ci, most)[0]) & "}"
  line.add "]}"
  echo line
  sure sink >= 0

try: run()
except ArrayError as e: echo e.msg
