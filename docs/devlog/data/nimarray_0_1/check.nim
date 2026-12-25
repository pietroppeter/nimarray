## Checks flake.nim: the crystals are NumPy's (expected.nim: the steps, the cells of ice and the sum of
## all the water, to the last bit), they have six equal arms, and the backend that records grows the same.
## Prints one line. The post runs it when the page is built; it also passes with `nim js` and on Nimony.
when defined(nimony): import std/syncio
import nimarray
import flake, expected

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc checkFlakes*(): string {.raises: ArrayError.} =
  for want in numpyFlakes:
    let got = grown(want.name)
    sure got.steps == want.steps, "the steps of " & want.name
    sure toInt(countNonzero(got.water >= 1.0)) == want.ice, "the ice of " & want.name
    sure toFloat(sum(got.water)) == want.water, "the water of " & want.name
    # a sixth of a turn sends the cell (row, col) to (row + col, -row)
    let at = arange(2 * radius + 1) - radius
    let (row, col) = (at.reshape(@[-1, 1]), at.reshape(@[1, -1]))
    let inside = abs(row + col) <= radius
    let turnedRow = where(inside, row + col, 0) + radius
    let turnedCol = broadcastTo(-row, inside.shape) + radius
    let turned = where(inside, got.water.pointsAt(turnedRow, turnedCol), 0.0)
    sure toFloat(max(abs(turned - where(inside, got.water, 0.0)))) < 1e-9, "the six arms of " & want.name
  var (plain, taped) = (seedIn(weatherOf("Nim")), seedIn(weatherOf("Nim"), bkTape))
  for step in 1 .. 20:
    plain.grow()
    taped.grow()
  sure toFloats(plain.water) == toFloats(taped.water), "the tape"
  result = "flakes: ok (" & $numpyFlakes.len & " names, NumPy's crystals to the last bit; six equal arms; the same on the tape)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkFlakes()
  try: main()
  except ArrayError as e: echo e.msg
