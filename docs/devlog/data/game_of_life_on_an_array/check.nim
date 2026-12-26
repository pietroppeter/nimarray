## Checks life.nim: narry's Game of Life against the two loops of plain.nim, on a random
## board, generation after generation, with edges and without, on both backends; then the
## patterns everybody knows. Prints one line. targets.sh runs it on Nim, on JavaScript and
## on Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import narry
import life, plain

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc same(a: Array; g: Grid): bool {.raises: ArrayError.} =
  ## Whether the board has the cells of the grid. A round board is compared inside its
  ## border only, as `inside` says.
  toBool(all(a == asarray(g, dtUint8)))

proc inside(a: Array): Array {.raises: ArrayError.} = a[1 .. ^2, 1 .. ^2]

proc checkLife*(generations = 40): string {.raises: ArrayError.} =
  ## Runs every check and says what was checked.
  const rows = 30
  const columns = 41
  # with edges: narry against the loops, and the step that joins against the step that writes
  var g = randomGrid(rows, columns, 2026)
  var a = asarray(g, dtUint8)
  var joined = a
  var taped = asarray(values(a), bkTape)
  for generation in 1 .. generations:
    g = plain.step(g)
    a = life.step(a)
    joined = stepJoined(joined)
    # the tape is read after every generation, and a new one starts from the numbers:
    # a tape left to grow copies the generation before it many times over (see tape.nim)
    taped = asarray(values(stepJoined(taped)), bkTape)
    sure same(a, g), "step, generation " & $generation
    sure same(joined, g), "stepJoined, generation " & $generation
  sure toInts(taped) == toInts(a), "stepJoined on the tape"
  # when the post was written this failed: the tape could not be written to
  sure toInts(life.step(taped)) == toInts(life.step(a)), "step on the tape"
  # without edges
  var gr = randomGrid(rows, columns, 1970)
  var ar = asarray(gr, dtUint8)
  for generation in 1 .. generations:
    gr = plain.stepRound(gr)
    ar = life.stepRound(ar)
    sure toBool(all(inside(ar) == inside(asarray(gr, dtUint8)))), "stepRound, generation " & $generation
  # a blinker blinks: every second generation is the first
  var b = board(5, 5)
  place(b, blinker, 2, 1)
  let b2 = life.step(life.step(b))
  sure toBool(all(b2 == b)) and not toBool(all(life.step(b) == b)), "blinker"
  # a glider is itself four generations later, one cell down and one to the right
  var s = board(8, 8)
  place(s, glider, 0, 0)
  var moved = board(8, 8)
  place(moved, glider, 1, 1)
  for generation in 1 .. 4: s = life.step(s)
  sure toBool(all(s == moved)), "glider"
  # Gosper's gun makes a glider every thirty generations
  var gun = board(40, 50)
  place(gun, gliderGun, 1, 1)
  let before = population(gun)
  for generation in 1 .. 30: gun = life.step(gun)
  sure before == 36 and population(gun) == 36 + 5, "glider gun"
  result = "life: ok (" & $generations & " generations of " & $rows & " by " & $columns &
    " cells against the loops, with edges and without, on both backends; blinker, glider, glider gun)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkLife()
  try: main()
  except ArrayError as e: echo e.msg
