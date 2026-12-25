## Compares nimarray with gfortran: every example, then the Ising cube after 1, 2, 20, 21 and
## 200 turns, spin counts and pairs of neighbours. Prints one line. targets.sh runs it on Nim, on
## JavaScript and on Nimony; the post runs it when the page is built.
import std/strutils
when defined(nimony): import std/syncio
import nimarray
import examples, answers, ising

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc numbersOf(text: string): seq[float] {.raises: ArrayError.} =
  result = @[]
  for word in text.split(' '):
    if word.len > 0:
      try: result.add parseFloat(word)
      except: fail("not a number: " & word)

proc agrees*(e: Example): bool {.raises: ArrayError.} =
  ## The shape is Fortran's, and so are the numbers; floats may differ in their last digits,
  ## because the two sum in different orders.
  let said = answer(e.name)
  let expected = numbersOf(said.numbers)
  let got = toFloats(astype(e.got, dtFloat64))
  var shape = ""
  for n in e.got.shape: shape.add (if shape.len > 0: " " else: "") & $n
  result = shape == said.shape and got.len == expected.len
  if result:
    for i in 0 ..< got.len:
      if abs(got[i] - expected[i]) > 1e-14 * max(1.0, abs(expected[i])): result = false

proc checkFortran*(): string {.raises: ArrayError.} =
  ## Runs every check and says what was checked.
  let all = examples()
  sure all.len == answerList.len, "an example for each answer"
  for e in all: sure agrees(e), e.name & " answers " & $e.got & ", gfortran " & answer(e.name).numbers
  var random = lehmer()
  let chance = chances(0.125, 0.015625, 0.001953125)
  var cube = draw(random, 12) < 0.5
  var turn = 0
  for expected in isingShared:
    while turn < expected.turn:
      cube = transition(cube, chance, draw(random, 12))
      inc turn
    sure toInt(countNonzero(cube)) == expected.up, "the spins that are up at turn " & $turn
    sure alikePairs(cube) == expected.alike, "the pairs that agree at turn " & $turn
  result = "Fortran 90: ok (" & $all.len & " examples and " & $turn & " turns of the Ising cube, as gfortran)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkFortran()
  try: main()
  except ArrayError as e: quit("Fortran 90: " & e.msg)
