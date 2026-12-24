## The operators in place: `+=` and the others. Each looks at how its left side is written, before
## it runs. `a += x` writes into `a` (`inPlace`). `a[mask] += x` cannot do the same, because
## what a mask or an array of positions reads is a copy, and the change would be lost: it
## becomes `updatePart`, which reads the part, computes, and writes it back through the brackets,
## as Python does. And in `a[mask][0] += x` the copy is on the way: it fails (`placeToWrite`).
##
## A module of its own, in `compat/`, because the two compilers look at a program's text in two
## ways (`syntax.nim`): a macro on Nim 2, a plugin on Nimony, `plugins/update.nim`. On Nimony
## a plugin has to be the operator itself, and it is not told its own name: the last
## parameter, which a program leaves out, tells it which operation it is.
import ../ops, ../backend, ../operators, ../complexnumbers
when not defined(nimony):
  import std/macros
  import leftside

when defined(nimony):
  template `+=`*(x1: Array; x2: Array; op: BinaryOp = bAdd): untyped {.plugin: "plugins/update".}
  template `+=`*(x1: Array; x2: float; op: BinaryOp = bAdd): untyped {.plugin: "plugins/update".}
  template `+=`*(x1: Array; x2: int; op: BinaryOp = bAdd): untyped {.plugin: "plugins/update".}
  template `+=`*(x1: Array; x2: Complex[float]; op: BinaryOp = bAdd): untyped {.plugin: "plugins/update".}
  template `-=`*(x1: Array; x2: Array; op: BinaryOp = bSubtract): untyped {.plugin: "plugins/update".}
  template `-=`*(x1: Array; x2: float; op: BinaryOp = bSubtract): untyped {.plugin: "plugins/update".}
  template `-=`*(x1: Array; x2: int; op: BinaryOp = bSubtract): untyped {.plugin: "plugins/update".}
  template `-=`*(x1: Array; x2: Complex[float]; op: BinaryOp = bSubtract): untyped {.plugin: "plugins/update".}
  template `*=`*(x1: Array; x2: Array; op: BinaryOp = bMultiply): untyped {.plugin: "plugins/update".}
  template `*=`*(x1: Array; x2: float; op: BinaryOp = bMultiply): untyped {.plugin: "plugins/update".}
  template `*=`*(x1: Array; x2: int; op: BinaryOp = bMultiply): untyped {.plugin: "plugins/update".}
  template `*=`*(x1: Array; x2: Complex[float]; op: BinaryOp = bMultiply): untyped {.plugin: "plugins/update".}
  template `/=`*(x1: Array; x2: Array; op: BinaryOp = bDivide): untyped {.plugin: "plugins/update".}
  template `/=`*(x1: Array; x2: float; op: BinaryOp = bDivide): untyped {.plugin: "plugins/update".}
  template `/=`*(x1: Array; x2: int; op: BinaryOp = bDivide): untyped {.plugin: "plugins/update".}
  template `/=`*(x1: Array; x2: Complex[float]; op: BinaryOp = bDivide): untyped {.plugin: "plugins/update".}
  template `//=`*(x1: Array; x2: Array; op: BinaryOp = bFloorDivide): untyped {.plugin: "plugins/update".}
  template `//=`*(x1: Array; x2: float; op: BinaryOp = bFloorDivide): untyped {.plugin: "plugins/update".}
  template `//=`*(x1: Array; x2: int; op: BinaryOp = bFloorDivide): untyped {.plugin: "plugins/update".}
  template `%=`*(x1: Array; x2: Array; op: BinaryOp = bRemainder): untyped {.plugin: "plugins/update".}
  template `%=`*(x1: Array; x2: float; op: BinaryOp = bRemainder): untyped {.plugin: "plugins/update".}
  template `%=`*(x1: Array; x2: int; op: BinaryOp = bRemainder): untyped {.plugin: "plugins/update".}
  template `^=`*(x1: Array; x2: Array; op: BinaryOp = bPow): untyped {.plugin: "plugins/update".}
  template `^=`*(x1: Array; x2: float; op: BinaryOp = bPow): untyped {.plugin: "plugins/update".}
  template `^=`*(x1: Array; x2: int; op: BinaryOp = bPow): untyped {.plugin: "plugins/update".}
  template `^=`*(x1: Array; x2: Complex[float]; op: BinaryOp = bPow): untyped {.plugin: "plugins/update".}

else:
  macro updating(x1, x2: typed; op: static BinaryOp): untyped =
    ## `updatePart` when the left side is written with brackets, `inPlace` when it is not.
    let left = unwrapped(x1)
    if isBrackets(x1):
      result = newCall(bindSym"updatePart", newLit(op), placedTree(left[1]), indexList(left[2]), x2)
    else:
      result = newCall(bindSym"inPlace", newLit(op), placedTree(x1), x2)

  template `+=`*(x1, x2: Array) =
    ## Adds in place: `a += b` changes `a`'s numbers, so every array that shares them sees it
    ## (decision 0014: the name says it changes its argument). `a = a + b` makes a new array and
    ## leaves the old numbers alone.
    ##
    ## With brackets on the left it is Python's: `a[mask] += x` is `a[mask] = a[mask] + x`, and it
    ## changes `a`, though what a mask reads is a copy. A position named twice is changed once.
    ##
    ## ```nim
    ## let a = asarray(@[1, 2, 3])
    ## let b = a                # shares
    ## a += 10
    ## echo b
    ## a[0 .. 1] += asarray(@[5, 5])
    ## a[a > 16] += 100
    ## echo b
    ## ```
    ## ```text
    ## [11, 12, 13]
    ## [16, 117, 13]
    ## ```
    updating(x1, x2, bAdd)

  template `+=`*(x1: Array; x2: float) = updating(x1, x2, bAdd)
  template `+=`*(x1: Array; x2: int) = updating(x1, x2, bAdd)
  template `+=`*(x1: Array; x2: Complex[float]) = updating(x1, x2, bAdd)

  template `-=`*(x1, x2: Array) =
    ## Subtracts in place.
    ##
    ## ```nim
    ## let a = asarray(@[1.0, 2.0])
    ## a -= 0.5
    ## echo a
    ## ```
    ## ```text
    ## [0.5, 1.5]
    ## ```
    updating(x1, x2, bSubtract)

  template `-=`*(x1: Array; x2: float) = updating(x1, x2, bSubtract)
  template `-=`*(x1: Array; x2: int) = updating(x1, x2, bSubtract)
  template `-=`*(x1: Array; x2: Complex[float]) = updating(x1, x2, bSubtract)

  template `*=`*(x1, x2: Array) =
    ## Multiplies in place, element by element.
    ##
    ## ```nim
    ## let a = asarray(@[1.0, 2.0])
    ## a *= a
    ## echo a
    ## ```
    ## ```text
    ## [1.0, 4.0]
    ## ```
    updating(x1, x2, bMultiply)

  template `*=`*(x1: Array; x2: float) = updating(x1, x2, bMultiply)
  template `*=`*(x1: Array; x2: int) = updating(x1, x2, bMultiply)
  template `*=`*(x1: Array; x2: Complex[float]) = updating(x1, x2, bMultiply)

  template `/=`*(x1, x2: Array) =
    ## Divides in place, for an array of floats.
    ##
    ## ```nim
    ## let a = asarray(@[1.0, 2.0])
    ## a /= 4
    ## echo a
    ## ```
    ## ```text
    ## [0.25, 0.5]
    ## ```
    updating(x1, x2, bDivide)

  template `/=`*(x1: Array; x2: float) = updating(x1, x2, bDivide)
  template `/=`*(x1: Array; x2: int) = updating(x1, x2, bDivide)
  template `/=`*(x1: Array; x2: Complex[float]) = updating(x1, x2, bDivide)

  template `//=`*(x1, x2: Array) =
    ## Floor division in place.
    ##
    ## ```nim
    ## let a = asarray(@[7, -7])
    ## a //= 2
    ## echo a
    ## ```
    ## ```text
    ## [3, -4]
    ## ```
    updating(x1, x2, bFloorDivide)

  template `//=`*(x1: Array; x2: float) = updating(x1, x2, bFloorDivide)
  template `//=`*(x1: Array; x2: int) = updating(x1, x2, bFloorDivide)

  template `%=`*(x1, x2: Array) =
    ## The remainder in place.
    ##
    ## ```nim
    ## let a = asarray(@[7, -7])
    ## a %= 3
    ## echo a
    ## ```
    ## ```text
    ## [1, 2]
    ## ```
    updating(x1, x2, bRemainder)

  template `%=`*(x1: Array; x2: float) = updating(x1, x2, bRemainder)
  template `%=`*(x1: Array; x2: int) = updating(x1, x2, bRemainder)

  template `^=`*(x1, x2: Array) =
    ## A power in place: Python writes `**=`.
    ##
    ## ```nim
    ## let a = asarray(@[1.0, 2.0, 3.0])
    ## a ^= 2
    ## echo a
    ## ```
    ## ```text
    ## [1.0, 4.0, 9.0]
    ## ```
    updating(x1, x2, bPow)

  template `^=`*(x1: Array; x2: float) = updating(x1, x2, bPow)
  template `^=`*(x1: Array; x2: int) = updating(x1, x2, bPow)
  template `^=`*(x1: Array; x2: Complex[float]) = updating(x1, x2, bPow)
