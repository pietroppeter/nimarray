## Every example of the post: what it asks, what it is given, and nimarray's answer. The Fortran
## is in examples.f90 and the Nim in notes.nim, under the same name.
import nimarray
import notes, answers

type
  Verdict* = enum
    sameLine   ## the same idea in the same order, under other names
    otherRoad  ## the standard and nimarray spell it another way, or lack it
  Example* = object
    name*: string
    asks*: string       ## what the line computes, in words
    verdict*: Verdict
    got*: Array         ## nimarray's answer

proc examples*(): seq[Example] {.raises: ArrayError.} =
  let a = asarray(@[0.5, 0.004, -0.25, 0.002])
  let x = asarray(@[0.1, 0.2, 0.3, 0.4])
  let c = asarray(@[@[1.0, 2.0, 3.0], @[4.0, 5.0, 6.0]])
  let r = asarray(@[@[1.0, 2.0, -3.0, 4.0], @[2.0, -3.0, 4.0, -5.0], @[3.0, 4.0, -5.0, 6.0]])
  let h = asarray(@[0.0, -0.1, 0.2, 0.3, 0.2, -0.1, 0.0])
  let t = asarray(@[@[85, 76, 90, 60], @[71, 45, 50, 80], @[66, 45, 21, 55]])
  let above = t > sum(t) / t.size
  let g = asarray(@[@[0, 0, 0], @[9, 0, 0], @[0, 0, 7]])
  let v = arange(1, 7)
  let mask = asarray(@[@[true, false, true], @[false, false, true]])
  let s = asarray(@[@[false, true, false], @[true, false, false], @[false, false, true]])
  let y = zeros(4)
  logarithms(a, y)
  result = @[
    Example(name: "fourier", asks: "a sum of cosines", verdict: sameLine, got: fourier(a, x)),
    Example(name: "horner", asks: "three polynomials at one point, a row of coefficients each", verdict: sameLine, got: horner(r, x)),
    Example(name: "sumOfProducts", asks: "the product of each column, added", verdict: sameLine, got: sumOfProducts(c)),
    Example(name: "productOfSums", asks: "the sum of each row, multiplied", verdict: sameLine, got: productOfSums(c)),
    Example(name: "residuals", asks: "the squared distances from the mean, added", verdict: sameLine, got: residuals(x)),
    Example(name: "factorial", asks: "a factorial", verdict: sameLine, got: factorial(6)),
    Example(name: "largestRow", asks: "the infinity norm of a matrix", verdict: sameLine, got: largestRow(r)),
    Example(name: "timesMatrix", asks: "a matrix product", verdict: sameLine,
            got: timesMatrix(asarray(@[@[1, 2, 3], @[2, 3, 4]]), asarray(@[@[1, 2], @[2, 3], @[3, 4]]))),
    Example(name: "topScores", asks: "each student's top score", verdict: sameLine, got: topScores(t)),
    Example(name: "howManyAbove", asks: "how many scores are above the average", verdict: sameLine, got: howManyAbove(t)),
    Example(name: "oneAllAbove", asks: "whether one student is above the average every time", verdict: sameLine, got: oneAllAbove(above)),
    Example(name: "chosen", asks: "from one table or the other, as a mask says", verdict: sameLine,
            got: chosen(asarray(@[@[1, 6, 5], @[2, 4, 6]]), asarray(@[@[0, 3, 2], @[7, 4, 8]]), mask)),
    Example(name: "gathered", asks: "the numbers that are not zero", verdict: sameLine, got: gathered(g)),
    Example(name: "backwards", asks: "every second item, from the end", verdict: sameLine, got: backwards(arange(1, 11))),
    Example(name: "shifted", asks: "a list turned by two places", verdict: sameLine, got: shifted(v)),
    Example(name: "smallTerms", asks: "the sum of the small terms only", verdict: otherRoad, got: smallTerms(a, x)),
    Example(name: "positives", asks: "the sum of the positive ones", verdict: otherRoad, got: positives(h)),
    Example(name: "lowestAbove", asks: "the lowest score above the average", verdict: otherRoad, got: lowestAbove(t, above)),
    Example(name: "logarithms", asks: "a logarithm, only where there is one", verdict: otherRoad, got: y),
    Example(name: "whereLargest", asks: "row and column of the largest number below 6", verdict: otherRoad,
            # Fortran counts positions from 1
            got: whereLargest(asarray(@[@[0, -5, 8, -3], @[3, 4, -1, 2], @[1, 5, 6, -4]])) + 1),
    Example(name: "shiftedEach", asks: "each row turned by its own amount", verdict: otherRoad,
            got: shiftedEach(arange(1, 10).reshape(@[3, 3]), asarray(@[-1, 1, 0]))),
    Example(name: "shiftedOff", asks: "a shift where the items fall off the end", verdict: otherRoad, got: shiftedOff(v)),
    Example(name: "gatheredPadded", asks: "the numbers that are not zero, in a list of fixed length", verdict: otherRoad,
            got: gatheredPadded(g, asarray(@[2, 4, 6, 8, 10, 12]))),
    Example(name: "scattered", asks: "a list poured into the places of a mask", verdict: otherRoad,
            got: scattered(asarray(@[1, 2, 3]), s, eye(3, dtype = dtInt64))),
    Example(name: "copies", asks: "a row, three times", verdict: otherRoad, got: copies(asarray(@[2, 3, 4]))),
    Example(name: "padded", asks: "a reshape that fills what is missing", verdict: otherRoad, got: padded(v)),
    Example(name: "byColumns", asks: "a list poured into a matrix, column by column", verdict: otherRoad, got: byColumns(v)),
    Example(name: "rowsAndColumns", asks: "some rows and some columns, in any order", verdict: otherRoad,
            got: rowsAndColumns(arange(35).reshape(@[5, 7]), asarray(@[0, 2, 1]), asarray(@[1, 0, 0, 2])))]

proc answer*(name: string): Answer {.raises: ArrayError.} =
  ## What gfortran answers to the example.
  result = Answer(name: "", shape: "", numbers: "")
  for a in answerList:
    if a.name == name: result = a
  if result.name.len == 0: fail("no answer for " & name)
