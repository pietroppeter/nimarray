## Checks the numbers of the post *Roots that fly* against roots computed with 60 digits (expected.nim), on both backends, and the
## symmetric table against its own promise. Prints one line. targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs it when
## the page is built.
when defined(nimony): import std/syncio
import nimarray
import roots, starts, expected

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc worst*(start: Start): float {.raises: ArrayError.} =
  ## How far the library's roots are from the ones with 60 digits, over all the changes tried, each way round.
  result = 0.0
  for e in expected():
    if e.start == start:
      let got = flown(start, e.by)
      let off = max(farthest(got, e.roots), farthest(e.roots, got))
      if off > result: result = off

proc checkRoots*(): string {.raises: ArrayError.} =
  sure worst(oneToTwenty) < 0.2, "the roots from 1 to 20"
  sure worst(centred) < 1e-10, "the roots around zero"
  sure worst(circle) < 1e-13, "the roots on the circle"
  # balancing changes no eigenvalue it should not: a table that needs none keeps its numbers
  let even = evenTable(arange(1, 21) * 1.0)
  sure toBool(all(balanced(even) == even)), "a table in balance"
  # a change of e in a symmetric table moves no eigenvalue by more than e
  for by in [1e-9, 1e-3, 0.5]:
    let moved = max(abs(eigvalsh(nudgedTable(even, by)) - arange(1, 21)))
    sure toFloat(moved) <= by + 1e-12, "the symmetric table"
  # and the backend that records
  let c = startingCoefficients(oneToTwenty)
  let taped = companion(asarray(values(c), bkTape))
  sure values(taped).f == values(companion(c)).f, "the tape"
  result = "roots: ok (60 digits, three sets of roots, ten changes each; the symmetric table; the balance)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkRoots()
  try: main()
  except ArrayError as e: echo e.msg
