## Runs the proofs on random arrays and stops at a step that does not hold. Prints one line.
## targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import nimarray
import chains

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc checkProofs*(trials: int): string {.raises: ArrayError.} =
  ## Every step on whole numbers, small, of any size and complex, and what the lecture prints.
  var steps = 0
  for numbers in [small, wide, gaussian]:
    for t in run(numbers, trials):
      sure t.broken == 0, t.proof & ": " & t.apl & " is not the line before, " & $t.broken & " times"
      steps = steps + t.trials
  # section 4.9 runs four lines of its proof, with c 5 2 3 1, y 5 and x 1 to 10, and prints four equal rows
  let printed = asarray(@[66, 96, 132, 174, 222, 276, 336, 402, 474, 552])
  let lines = secant(asarray(@[5, 2, 3, 1]), oneTo(10), asarray(5))
  for l in 0 ..< 4: sure same(lines[l].value, printed), "the numbers the lecture prints"
  # and section 2.4 the matrix that moves a polynomial by 3
  let j = arange(4)
  let moved = tensordot(asarray(3) ^ j, planes(binomials(4)), axes = 1)
  sure same(moved, asarray(@[@[1, 3, 9, 27], @[0, 1, 6, 27], @[0, 0, 1, 9], @[0, 0, 0, 1]])), "the matrix of section 2.4"
  sure same(moved ∙ asarray(@[3, 1, 4, 2]), asarray(@[96, 79, 22, 2])), "the coefficients of section 2.4"
  result = "Iverson's proofs: ok (" & $steps & " steps on random arrays, and the numbers the lecture prints)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkProofs(200)
  try: main()
  except ArrayError: quit("Iverson's proofs: a check failed")
