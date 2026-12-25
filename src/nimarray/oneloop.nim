## One loop for a whole formula, for a module that asks (decision 0062). **Experimental, and on Nimony
## only**: on Nim 2 and in a browser the same line does nothing, and the formulas run as they always do.
##
## `a + b * c` is two walks through memory: all the products, then all the sums. In a module that says
## `oneLoop()`, Nimony hands every formula to a small program of the library, which makes one walk of it.
## Not one bit of an answer changes. A formula of twelve operations is about eight times faster on a million
## numbers, and six times on ten; one of two operations gains little.
##
## **What joins**: two operations or more among `+ - * /`, `x ^ 2`, a minus in front, `exp`, `log`, `sqrt`,
## `abs`, `square`, `sin`, `cos`, `tanh`, `log1p` and `expm1`, on `float64` arrays of the CPU backend that have one shape and
## lie in one block, and on single numbers. Everything else runs as it is written: other dtypes, shapes that broadcast,
## transposed arrays, and a formula where a function of the program could change an array halfway.
##
## With the library linked (`-d:nimarrayLibrary`) the line does nothing: the library was compiled by Nim 2, whose `exp` is
## C's and not Nimony's, and a loop written here would change last bits.
##
## Two faults of Nimony at the version we use show in a module that says `oneLoop()`, whatever the plugin does:
##
## - a procedure whose body turns out empty (only a `when` that is false) stops the compiler: give the
##   `when` an `else: discard`;
## - a template that says `let v = e`, with `e` an `untyped` parameter, is refused: write the type,
##   `let v: int = e`.

when defined(nimony) and not defined(nimarrayLibrary):
  template oneLoop*() = {.plugin: "compat/plugins/joined".}
    ## Asks for one loop per formula in this module: a line of its own, after the imports.
else:
  template oneLoop*() = discard
    ## Asks for one loop per formula in this module: a line of its own, after the imports.
    ## Experimental. On Nim 2 it does nothing; on Nimony the formulas give the same numbers, sooner.
    ##
    ## ```nim
    ## import nimarray/oneloop
    ## oneLoop()
    ##
    ## let z = asarray(@[-1.0, 0.0, 1.0])
    ## echo 1 / (1 + z * z)
    ## ```
    ## ```text
    ## [0.5, 1.0, 0.5]
    ## ```
