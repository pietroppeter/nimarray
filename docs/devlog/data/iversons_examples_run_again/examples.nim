## The examples of the lecture of 1979: the line of APL as it is printed there (with a name where
## it writes out a number, or calls another program), the answer printed under it, and what the line's translation (iverson.nim) answers. The lecture counts from one,
## and writes a negative number as ¯2. An answer that is a table has a "/" between its rows.
import nimarray
import iverson

type
  Verdict* = enum
    sameLine   ## one line, the same idea in the same order
    everyPair  ## one line, with the table made by broadcasting
    otherRoad  ## another road: the library lacks the idea, or spells it another way
  Example* = object
    apl*: string        ## as the paper prints it
    program*: string    ## the procedure of iverson.nim, whose body is the translation
    given*: string      ## the arguments
    printed*: string    ## the paper's answer
    got*: Array         ## nimarray's
    verdict*: Verdict

proc ints*(x: seq[int]): Array {.raises: ArrayError.} = asarray(x)

proc examples*(): seq[Example] {.raises: ArrayError.} =
  ## Every example whose answer the lecture of 1979 prints, of those the post translates.
  let p = ints(@[2, 3, 5])
  let q = ints(@[2, 1, 2])
  let d = arange(4)
  let account = ints(@[3, 3, 1, 4, 1])
  let costs = ints(@[10, 20, 30, 40, 50])
  result = @[
    Example(apl: "+/⍳n", program: "total", given: "n is 5", printed: "15", got: total(5), verdict: sameLine),
    Example(apl: "+\\⍳n", program: "triangular", given: "n is 5", printed: "1 3 6 10 15", got: triangular(5), verdict: sameLine),
    Example(apl: "+/+\\⍳n", program: "tetrahedron", given: "n is 5", printed: "35", got: tetrahedron(5), verdict: sameLine),
    Example(apl: "(⍳n)+(⌽⍳n)", program: "thereAndBack", given: "n is 5", printed: "6 6 6 6 6", got: thereAndBack(5), verdict: sameLine),
    Example(apl: "+\\+\\+\\n⍴1", program: "figurate", given: "n is 5", printed: "1 4 10 20 35", got: figurate(5), verdict: sameLine),
    Example(apl: "×\\⍳n", program: "factorials", given: "n is 5", printed: "1 2 6 24 120", got: factorials(5), verdict: sameLine),
    Example(apl: "p+.×q", program: "cost", given: "p is 2 3 5, q is 2 1 2", printed: "17", got: cost(p, q), verdict: sameLine),
    Example(apl: "p×.*q", program: "fromExponents", given: "p is 2 3 5, q is 2 1 2", printed: "300", got: fromExponents(p, q), verdict: sameLine),
    Example(apl: "p⌊.+q", program: "shortest", given: "p is 2 3 5, q is 2 1 2", printed: "4", got: shortest(p, q), verdict: sameLine),
    Example(apl: "1⌽c×¯1+⍳⍴c", program: "derivative", given: "c is 5 7 11 13", printed: "7 22 39 0",
            got: derivative(ints(@[5, 7, 11, 13])), verdict: sameLine),
    Example(apl: "p∘.×⍳n", program: "timesTable", given: "p is 2 3 5, n is 5", printed: "2 4 6 8 10 / 3 6 9 12 15 / 5 10 15 20 25",
            got: timesTable(p, 5), verdict: everyPair),
    Example(apl: "d∘.⌈d", program: "largerTable", given: "d is 0 1 2 3", printed: "0 1 2 3 / 1 1 2 3 / 2 2 2 3 / 3 3 3 3",
            got: largerTable(d), verdict: everyPair),
    Example(apl: "(n⍴2)⊤(⍳2*n)-1", program: "subsets", given: "n is 3", printed: "0 0 0 0 1 1 1 1 / 0 0 1 1 0 0 1 1 / 0 1 0 1 0 1 0 1",
            got: subsets(3), verdict: everyPair),
    Example(apl: "p+.×T⍴p", program: "sumsOfSubsets", given: "p is 2 3 5", printed: "0 5 3 8 2 7 5 10", got: sumsOfSubsets(p), verdict: sameLine),
    Example(apl: "p×.*T⍴p", program: "productsOfSubsets", given: "p is 2 3 5", printed: "1 5 3 15 2 10 6 30",
            got: productsOfSubsets(p), verdict: everyPair),
    Example(apl: "(x∘.*¯1+⍳⍴c)+.×c", program: "polynomials", given: "c is ¯30 31 ¯10 1, x is ⍳8", printed: "¯8 0 0 ¯2 0 12 40 90",
            got: polynomials(ints(@[-30, 31, -10, 1]), oneTo(8)), verdict: everyPair),
    Example(apl: "((0,⍳⍴r)∘.=+⌿~m)+.×(-r)×.*m←T⍴r", program: "coefficients", given: "r is 2 3 5 7", printed: "210 ¯247 101 ¯17 1",
            got: coefficients(ints(@[2, 3, 5, 7])), verdict: everyPair),
    Example(apl: "((N a)∘.=a)+.×c", program: "summarize", given: "a is 3 3 1 4 1, c is 10 20 30 40 50", printed: "30 80 40",
            got: summarize(account, costs), verdict: everyPair),
    Example(apl: "(∨⌿<\\a∘.=a)/a", program: "nub", given: "a is 3 3 1 4 1", printed: "3 1 4", got: nub(account), verdict: otherRoad),
    Example(apl: "<\\b", program: "firstOne", given: "b is 0 0 1 1 0 1 1", printed: "0 0 1 0 0 0 0",
            got: firstOne(ints(@[0, 0, 1, 1, 0, 1, 1])), verdict: otherRoad),
    Example(apl: "(x,0)+(0,x)", program: "nextRow", given: "x is 1 3 3 1", printed: "1 4 6 4 1",
            got: nextRow(ints(@[1, 3, 3, 1])), verdict: otherRoad),
    Example(apl: "j∘.!j←¯1+⍳n", program: "binomials", given: "n is 4", printed: "1 1 1 1 / 0 1 2 3 / 0 0 1 3 / 0 0 0 1",
            got: binomials(4), verdict: otherRoad),
    Example(apl: "((j∘.!j)×y*0⌈-j∘.-j←¯1+⍳⍴c)+.×c", program: "expansion", given: "c is 3 1 4 2, y is 3", printed: "96 79 22 2",
            got: expansion(ints(@[3, 1, 4, 2]), 3), verdict: otherRoad),
    Example(apl: "+⌿(1-⍳⍴b)⌽b∘.×c,1↓0×b", program: "polynomialProduct", given: "b is 3 1 2 3, c is 2 0 3", printed: "6 2 13 9 6 9",
            got: polynomialProduct(ints(@[3, 1, 2, 3]), ints(@[2, 0, 3])), verdict: otherRoad)]

proc numbers*(printed: string): seq[int] =
  ## The numbers of a printed answer, in reading order.
  result = @[]
  var n = 0
  var inside = false
  var negative = false
  for c in items(printed & " "):
    if c >= '0' and c <= '9':
      n = n * 10 + (ord(c) - ord('0'))
      inside = true
    elif c == ' ' or c == '/':
      if inside: result.add (if negative: -n else: n)
      n = 0
      inside = false
      negative = false
    else: negative = true   # the two bytes of ¯

proc rows*(printed: string): int =
  ## The rows of a printed answer: one, unless a "/" separates more.
  result = 1
  for c in items(printed):
    if c == '/': inc result

proc agrees*(e: Example): bool {.raises: ArrayError.} =
  ## Whether nimarray's answer is the paper's: the same numbers in the same rows.
  if e.got.ndim == 2 and e.got.shape[0] != rows(e.printed): return false
  if e.got.ndim < 2 and rows(e.printed) != 1: return false
  toInts(e.got) == numbers(e.printed)
