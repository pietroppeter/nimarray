## The concepts: what a backend's own array type must have, as capabilities.
##
## A user's program never sees these (decision 0015): it has one type, `Array`, and the backend
## is chosen when the program runs. The concepts are how the library checks a backend when it
## is compiled: the one module that reaches the backends (`src/nimarray/backend.nim`) calls
## each of them through a procedure that is generic over a concept, so a backend that lacks a
## requirement does not compile, on Nim and on Nimony.
##
## Each concept spells out all its requirements (Nim 2 ignores the parent of `concept of`),
## and a backend may satisfy only some: a backend that records instead of computing is
## `Stored` and `Elementwise`, and not `Indexed`.
import dtypes, values, ops

type
  Stored* = concept
    ## Every backend: its array says what it holds, and numbers can enter and leave it.
    proc dtype(a: Self): DType
    proc shape(a: Self): seq[int]
    proc load(a: var Self; v: Values)
    proc values(a: Self): Values

  Elementwise* = concept
    ## A backend that can apply an operation to every element, and convert a dtype.
    proc unary(op: UnaryOp; a: Self): Self
    proc binary(op: BinaryOp; a, b: Self): Self
    proc astype(a: Self; to: DType): Self

  Indexed* = concept
    ## A backend whose elements can be read and written one at a time, in place.
    proc item(a: Self; index: seq[int]): Values
    proc setItem(a: var Self; index: seq[int]; v: Values)
