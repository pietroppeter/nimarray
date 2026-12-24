## A try-out for the spelling of a whole axis: Arraymancer's `_`, turned into a value by a
## macro on the brackets. The macro lives in its own module (Nimony asks for that) and takes a
## fixed number of indices (Nimony at the pin refuses `varargs[untyped]` here). underscore_use.nim
## uses it; both run on Nim 2, on Nimony and on JavaScript.
import std/macros
type
  Whole* = object
  Arr* = object
    n*: int
const wholeAxis* = Whole()
proc pick*(a: Arr; w: Whole; j: int): string = "column " & $j
proc pick*(a: Arr; i: int; w: Whole): string = "row " & $i
macro `[]`*(a, i, j: untyped): untyped =
  result = newCall(ident"pick", a)
  if i.kind == nnkIdent and i.eqIdent("_"): result.add ident"wholeAxis" else: result.add i
  if j.kind == nnkIdent and j.eqIdent("_"): result.add ident"wholeAxis" else: result.add j
