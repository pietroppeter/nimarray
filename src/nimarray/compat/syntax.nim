## What needs to look at a program's text before its types: the indices between the brackets
## (`_` is not a name a program can use, so it is replaced first) and the matrix product
## written `@` (refused without parentheses beside another operator).
##
## On Nim 2 both are macros. On Nimony each is a plugin, a small program in `plugins/` that
## the compiler runs: Nimony at the pin runs a `macro` through one file per macro, so two
## modules compiled at once read each other's answers (the page Nim 2 and Nimony), and a
## plugin has a file per call. The two say the same; `tests/test_operators.nim` runs both.
when defined(nimony):
  template ix*(i: untyped): untyped {.plugin: "plugins/index".}
    ## One index between the brackets, as a value: `_` becomes `wholeAxis`, a bar becomes
    ## `stepped`, `a ..< b` becomes `a .. before(b)`, the rest goes to `toIndex`.

  template matrixProductOf*(x1, x2: untyped): untyped {.plugin: "plugins/product".}
    ## `matmul(x1, x2)`, or an error when either side is an operator without parentheses.
else:
  import std/macros

  macro ix*(i: untyped): untyped =
    ## One index between the brackets, turned into a value before its type is looked at: `_`
    ## becomes `wholeAxis`, a bar becomes `stepped`, `a ..< b` becomes `a .. before(b)`, and
    ## everything else goes to `toIndex`. It is a macro because a lone `_` is not a name a
    ## program can use: it has to be replaced before the compiler looks it up (Arraymancer's
    ## way). The brackets call it on each index; `index` takes the values.
    ##
    ## ```nim
    ## let a = reshape(arange(12), @[3, 4])
    ## echo index(a, [ix(_), ix(^1)]), " ", index(a, [ix(0 .. 2 | 2), ix(0)])
    ## ```
    ## ```text
    ## [3, 7, 11] [0, 8]
    ## ```
    proc range(n: NimNode): NimNode =
      # `a .. b` as it is; `a ..< b` as `a .. before(b)`
      if n[0].eqIdent("..<"):
        result = newTree(nnkInfix, ident"..", n[1], newCall(ident"before", n[2]))
      else: result = n
    proc isRange(n: NimNode): bool =
      result = n.kind == nnkInfix and (n[0].eqIdent("..") or n[0].eqIdent("..<"))
    proc convert(n: NimNode): NimNode =
      if n.kind == nnkIdent and n.eqIdent("_"):
        result = ident"wholeAxis"
      elif n.kind == nnkInfix and n[0].eqIdent("|"):
        # `_ | 2`, or a range in parentheses and a step
        result = newCall(ident"stepped", convert(n[1]), n[2])
      elif isRange(n) and n[2].kind == nnkInfix and n[2][0].eqIdent("|"):
        # `0 .. 5 | 2` is read by Nim as `0 .. (5 | 2)`: the bar binds first
        result = newCall(ident"stepped",
          newCall(ident"toIndex", range(newTree(nnkInfix, n[0], n[1], n[2][1]))), n[2][2])
      elif isRange(n):
        result = newCall(ident"toIndex", range(n))
      elif n.kind == nnkPar and n.len == 1:
        result = convert(n[0])
      else:
        result = newCall(ident"toIndex", n)
    result = convert(i)

  macro matrixProductOf*(x1, x2: untyped): untyped =
    ## `matmul(x1, x2)`, or an error when either side is an operator without parentheses:
    ## what `x1 @ x2` is. `x @ w + b` reaches here as `x` and `w + b`, and is refused; a chain,
    ## `a @ b @ c`, is allowed.
    ##
    ## ```nim
    ## let x = asarray(@[@[1, 2], @[3, 4]])
    ## echo matrixProductOf(x, x), " ", compiles(matrixProductOf(x, x + x))
    ## echo x @ x @ x                      # a chain is read from the left, as in Python
    ## ```
    ## ```text
    ## [[7, 10], [15, 22]] false
    ## [[37, 54], [81, 118]]
    ## ```
    # a chain, `a @ b @ c`, is `(a @ b) @ c` in Nim as in Python: the left side may be a product
    let chain = x1.kind == nnkInfix and x1[0].eqIdent("@")
    if (x1.kind == nnkInfix and not chain) or x1.kind == nnkPrefix or x2.kind == nnkInfix:
      error("`@` binds more loosely than every other operator in Nim: `x @ w + b` would be " &
            "`x @ (w + b)`. Put the product in parentheses: `(x @ w) + b`", x1)
    result = newCall(ident"matmul", x1, x2)
