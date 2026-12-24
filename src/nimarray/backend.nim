## The one module that knows the backends (decision 0015). It has the array type, `Array`,
## which is one type whatever backend holds its numbers, and it sends each request to the
## backend of the array it is given, directly: a `case`, not a table of functions. Nothing
## else in the library names a backend. The day the set of backends is opened to other
## packages, this module is what is rewritten.
##
## To add a backend: a module in `backends/` whose array type satisfies the concepts it can
## (`src/nimarray/concepts.nim`), a name in `Backend`, a field in `Array`, a branch in each
## `case` below (the compiler lists the ones that are missing), and the conformance test
## (`tools/conformance.nim`) passing.
import dtypes, values, ops, concepts
import compat/failing
import backends/[toy, tape]

type
  Backend* = enum
    ## The backends there are: a closed set.
    bkToy, bkTape

  Capability* = enum
    ## What a backend can do, beyond holding numbers: the concepts it satisfies.
    capElementwise, capIndexed

  Array* = object
    ## An array. What it holds is its `dtype`, a value (decision 0011); where its numbers live
    ## is its `backend`, a value too (decision 0015).
    case bk: Backend
    of bkToy: toy: ToyArray
    of bkTape: tape: TapeArray

const defaultBackend* = bkToy

proc name*(b: Backend): string =
  case b
  of bkToy: result = "toy"
  of bkTape: result = "tape"

proc has*(b: Backend; c: Capability): bool =
  ## Whether the backend has the capability. It says what the `case`s below do.
  case b
  of bkToy: result = true
  of bkTape: result = c == capElementwise

# The backends are reached through these, each generic over a concept: a backend that lacks a
# requirement fails to compile here. Nimony also checks each body against the concept alone.

proc dtypeOn[B: Stored](a: B): DType = dtype(a)
proc shapeOn[B: Stored](a: B): seq[int] = shape(a)
proc loadOn[B: Stored](a: var B; v: Values) = load(a, v)
proc valuesOn[B: Stored](a: B): Values = values(a)
proc unaryOn[B: Elementwise](op: UnaryOp; a: B): B = unary(op, a)
proc binaryOn[B: Elementwise](op: BinaryOp; a, b: B): B = binary(op, a, b)
proc astypeOn[B: Elementwise](a: B; to: DType): B = astype(a, to)
proc itemOn[B: Indexed](a: B; index: seq[int]): Values = item(a, index)
proc setItemOn[B: Indexed](a: var B; index: seq[int]; v: Values) = setItem(a, index, v)

proc backend*(a: Array): Backend = a.bk

proc dtype*(a: Array): DType =
  case a.bk
  of bkToy: result = dtypeOn(a.toy)
  of bkTape: result = dtypeOn(a.tape)

proc shape*(a: Array): seq[int] =
  case a.bk
  of bkToy: result = shapeOn(a.toy)
  of bkTape: result = shapeOn(a.tape)

proc asarray*(v: Values; backend: Backend = defaultBackend): Array =
  ## An array that holds the values, on a backend.
  case backend
  of bkToy:
    result = Array(bk: bkToy, toy: default(ToyArray))
    loadOn(result.toy, v)
  of bkTape:
    result = Array(bk: bkTape, tape: default(TapeArray))
    loadOn(result.tape, v)

proc values*(a: Array): Values =
  ## The numbers of the array, out of its backend.
  case a.bk
  of bkToy: result = valuesOn(a.toy)
  of bkTape: result = valuesOn(a.tape)

proc sameBackend(what: string; a, b: Array) =
  if a.bk != b.bk:
    fail(what & " of an array on the backend " & name(a.bk) & " and one on " & name(b.bk) &
         ": move one of them first")

proc unary*(op: UnaryOp; a: Array): Array =
  case a.bk
  of bkToy: result = Array(bk: bkToy, toy: unaryOn(op, a.toy))
  of bkTape: result = Array(bk: bkTape, tape: unaryOn(op, a.tape))

proc binary*(op: BinaryOp; a, b: Array): Array =
  ## `op` on two arrays of one dtype, one shape and one backend.
  sameBackend(name(op), a, b)
  case a.bk
  of bkToy: result = Array(bk: bkToy, toy: binaryOn(op, a.toy, b.toy))
  of bkTape: result = Array(bk: bkTape, tape: binaryOn(op, a.tape, b.tape))

proc astype*(a: Array; to: DType): Array =
  ## The array with its elements converted to another dtype.
  case a.bk
  of bkToy: result = Array(bk: bkToy, toy: astypeOn(a.toy, to))
  of bkTape: result = Array(bk: bkTape, tape: astypeOn(a.tape, to))

proc item*(a: Array; index: seq[int]): Values =
  ## One element. Fails on a backend that is not indexed.
  case a.bk
  of bkToy: result = itemOn(a.toy, index)
  of bkTape: fail("the backend tape has no indexing: read its values first")

proc setItem*(a: var Array; index: seq[int]; v: Values) =
  ## Writes one element, in place. Fails on a backend that is not indexed.
  case a.bk
  of bkToy: setItemOn(a.toy, index, v)
  of bkTape: fail("the backend tape has no indexing: its arrays are not written to")

proc to*(a: Array; backend: Backend): Array =
  ## The same numbers on another backend (a copy), or the array itself when it is there.
  if a.bk == backend: result = a
  else: result = asarray(values(a), backend)
