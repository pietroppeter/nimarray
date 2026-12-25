## Who else holds a reference: what an operator asks before it writes its answer over an operand
## (decision 0054). A compatibility module (decision 0006), because counting owners is not in the
## language. Nim 2 on C (`--mm:orc`, the default, and `--mm:arc`) and Nimony count them; a
## browser does not, and neither does `--mm:refc` for the variables of a procedure. Where nobody
## counts the answer is always no, and an operator makes a new array.
##
## The count is half of the answer. A procedure is lent its arguments, which adds no owner, so an
## array that has a name says that it is alone too. The other half is whether the program can
## still name the array, and the two compilers are asked in two ways.
##
## - **Nim 2** chooses a procedure by how an argument is written: `T{call}` is the answer of a
##   call, which has no name (`operators.nim`), and can be given to a `sink` parameter.
## - **Nimony** has no such overload, and hands an array over to a `sink` parameter when it is
##   not used again; one that is used again has one more owner there. `Operand` is that parameter.
##   On Nim 2 that is not safe for an array with a name: in `maximum(t, t + a)`, `t` is lent to
##   `maximum` and then handed over to `+`, and `maximum` reads what `+` has written over it
##   (decision 0058).
## upstream: Nimony, a public name for `arcIsUnique` on a reference

const ownersAreCounted* = defined(nimony) or
    ((defined(gcOrc) or defined(gcArc) or defined(gcAtomicArc)) and not defined(js))
  ## Whether the program can ask who holds a reference. When it cannot, `alone` answers false.

const handedOver* = defined(nimony)
  ## Whether an operator is handed the arrays that are not used again.

when defined(nimony):
  proc alone*[T](x: ref T): bool {.inline.} =
    ## Nimony at the pin keeps the count in the first word of the cell, 0 for one owner
    ## (`arcIsUnique` in its `lib/std/system/arc.nim`), and has no public name for the question.
    result = cast[ptr int](x)[] == 0
elif ownersAreCounted:
  proc alone*[T](x: ref T): bool {.inline.} =
    ## Whether the reference has one owner.
    ##
    ## ```nim
    ## import nimarray/compat/owners
    ## let one = new(int)
    ## echo alone(one)
    ## let two = @[one, one]
    ## echo alone(two[0])
    ## ```
    ## ```text
    ## true
    ## false
    ## ```
    result = isUniqueRef(x)
else:
  proc alone*[T](x: ref T): bool {.inline.} = false
