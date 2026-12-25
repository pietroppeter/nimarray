## Checks every example against the answer its paper prints, and the programs whose answer is
## not printed against what they must be. Prints one line. targets.sh runs it on Nim, on
## JavaScript and on Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import nimarray
import iverson, examples

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc checkIverson*(): string {.raises: ArrayError.} =
  ## Runs every check and says what was checked.
  let all = examples()
  for k in 0 ..< all.len:
    sure agrees(all[k]), all[k].program & " answers " & $all[k].got & ", the paper prints " & all[k].printed
  # the roots of a polynomial, from its coefficients: the lecture prints 7 5 2 3, in that order
  let guesses = roots(asarray(coefficients(ints(@[2, 3, 5, 7])), dtFloat64), arange(0.0, 4.0), 1e-8)
  sure toInts(astype(round(guesses[^1]), dtInt64)) == @[7, 5, 2, 3], "the roots"
  # the table of 1967 that tells a semigroup from another operation
  let n = arange(5)
  sure toBool(isAssociative((n[_, newaxis] + n) % 5)), "adding on a clock is associative"
  sure not toBool(isAssociative((n[_, newaxis] - n) % 5)), "subtracting on a clock is not"
  sure toInts(multiplesOfFour(ints(@[3, 4, 8, 9, 12]))) == @[4, 8, 12], "the multiples of four"
  let m = ints(@[2, 1, 7, 2, 7, 3]).reshape(@[3, 2])
  sure toInts(largestFirst(m)) == @[7, 2, 7, 3], "the rows that start with the largest number"
  sure toInts(vectorProduct(ints(@[1, 0, 0]), ints(@[0, 1, 0]))) == @[0, 0, 1], "the vector product"
  sure toInts(polynomial(ints(@[5, 2, 3, 1]), 6)) == @[341], "a polynomial"
  sure toInts(alternatingSum(ints(@[5, 4, 3, 2, 1]))) == @[3], "the alternating sum"
  # the shortest two roads, against three loops
  let a = ints(@[1, 5, 9, 2, 6, 5]).reshape(@[2, 3])
  let b = ints(@[3, 1, 4, 1, 5, 9]).reshape(@[3, 2])
  var best: seq[int] = @[]
  for i in 0 ..< 2:
    for j in 0 ..< 2:
      var least = 1000
      for k in 0 ..< 3: least = min(least, toInt(a[i, k]) + toInt(b[k, j]))
      best.add least
  sure toInts(shortestPaths(a, b)) == best, "the shortest paths"
  # the inverse of 1967: a matrix whose first number is zero, and a Hilbert matrix, whose
  # inverse is made of whole numbers
  let turned = asarray(@[@[0.0, 2.0, 0.0], @[1.0, 0.0, 0.0], @[0.0, 0.0, 4.0]])
  sure toFloats(inverse(turned)) == @[0.0, 1.0, 0.0, 0.5, 0.0, 0.0, 0.0, 0.0, 0.25], "the inverse, with pivoting"
  sure toFloats(round(inverse(hilbert(3)))) == @[9.0, -36.0, 30.0, -36.0, 192.0, -180.0, 30.0, -180.0, 180.0], "the inverse of a Hilbert matrix"
  sure toFloat(max(abs(hilbert(4) ∙ inverse(hilbert(4)) - eye(4)))) < 1e-10, "a matrix by its inverse"
  result = "Iverson's examples: ok (" & $all.len & " printed answers, the roots, 9 programs without a printed answer)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkIverson()
  try: main()
  except ArrayError: quit("Iverson's examples: a check failed")
