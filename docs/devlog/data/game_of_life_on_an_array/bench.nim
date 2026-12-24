## Times one generation of the Game of Life on a random board, three cells in ten alive:
## nimarray's `step` of life.nim (eight views added, three comparisons, a write) and the two
## loops of plain.nim, on square boards of several sides. Prints one line of JSON,
## nanoseconds per cell. The clock is the one of the post *What does `a + b * c` cost?*.
## Run by measure.sh on C and in a browser, with `--path:` to src/.
import ../what_does_a_plus_b_times_c_cost/timing
import nimarray
import life, plain

const sides = [10, 100, 1000, 1024]

proc run() {.raises: ArrayError.} =
  var sink = 0
  var line = "{\"target\": \"" & targetName() & "\", \"sides\": ["
  for k, side in sides:
    let g = randomGrid(side, side, 2026)
    let a = asarray(g, dtUint8)
    sure toBool(all(life.step(a) == asarray(plain.step(g), dtUint8)))
    if k > 0: line.add ", "
    line.add "{\"side\": " & $side
    let cells = float(side * side)
    let batch = max(1, 10_000 div (side * side))
    line.add ", \"nimarray\": " & r2(nsEach(batch, (sink += toInt(item(life.step(a), [1, 1])))) / cells)
    line.add ", \"loops\": " & r2(nsEach(batch, (sink += plain.step(g)[1][1])) / cells)
    line.add "}"
  line.add "]}"
  echo line
  sure sink >= 0

try: run()
except ArrayError as e: echo e.msg
