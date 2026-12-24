## Checks mandelbrot.nim against the loops of plain.nim, point by point, on both backends,
## and against what is known of the set. Prints one line. targets.sh runs it on Nim, on
## JavaScript and on Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import nimarray
import mandelbrot, plain

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc checkMandelbrot*(limit = 60): string {.raises: ArrayError.} =
  ## Runs every check and says what was checked.
  const rows = 61
  const columns = 80
  var windows = @[window(rows, columns), window(rows, columns, -0.7436, 0.1318, 0.02),
                  window(rows, columns, -1.76, 0.0, 0.08), window(rows, columns, 3.0, 0.0, 1.0)]
  for k in 0 ..< windows.len:
    let w = windows[k]
    let cr = toFloats(across(w))
    let ci = toFloats(down(w))
    let expected = plainTurns(cr, ci, limit)
    sure toInts(turns(w, limit)) == expected, "turns, window " & $k
    sure toInts(turnsOfTheLiving(w, limit)) == expected, "turnsOfTheLiving, window " & $k
    sure plainTurnsAll(cr, ci, limit) == expected, "the loops that do not stop, window " & $k
  # the tape: a few turns only, since it records an array each time it is used
  let small = window(5, 7)
  let taped = turns(asarray(values(across(small)), bkTape), asarray(values(down(small)), bkTape), 4)
  sure toInts(taped) == toInts(turns(small, 4)), "the tape"
  # points everybody knows: 0, -1 and i stay for ever; 1 goes 1, 2, 5; 2 is on the edge once
  let known = turns(asarray(@[0.0, -1.0, 0.0, 1.0, 2.0]), asarray(@[0.0, 0.0, 1.0, 0.0, 0.0]), 1000)
  sure toInts(known) == @[1000, 1000, 1000, 2, 1], "the points everybody knows"
  # the set is its own mirror image, above and below the real line
  let whole = turns(window(rows, columns), limit)
  sure toBool(all(whole == flip(whole, 0))), "the mirror"
  result = "mandelbrot: ok (4 windows of " & $rows & " by " & $columns & " points, " & $limit &
    " turns, against the loops; the tape; 5 known points; the mirror)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkMandelbrot()
  try: main()
  except ArrayError as e: echo e.msg
