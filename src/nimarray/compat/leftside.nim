## Internal: how the macros of `compat/` read the left side of a write, on Nim 2, once the
## compiler has given it types. `a[m]` is by then a call, `index(a, [toIndex(m)])`.
## `plugins/leftside.nim` says the same for Nimony, and the two must agree.
import std/macros

const viewers = ["T", "mT", "matrixTranspose", "permuteDims", "reshape", "slice", "squeeze", "expandDims", "flip",
                 "moveaxis", "asarray", "astype", "to", "real", "imag",
                 "diagonal"]
  ## The functions whose answer can be a view of their first argument, or the argument itself: a write into it goes
  ## through them, so what is under them is looked at too.

const conversions = {nnkHiddenDeref, nnkHiddenAddr, nnkHiddenStdConv, nnkHiddenSubConv}

proc unwrapped*(n: NimNode): NimNode =
  ## The expression inside parentheses, conversions and what a template leaves around it.
  result = n
  while result.kind in conversions + {nnkPar, nnkStmtListExpr}:
    result = result[^1]

proc hasStatements(n: NimNode): bool =
  ## Whether something runs before the expression: `(echo 1; a[0])`.
  result = false
  var inner = n
  while inner.kind in conversions + {nnkPar, nnkStmtListExpr}:
    for k in 0 ..< inner.len - 1:
      if inner.kind == nnkStmtListExpr and inner[k].kind notin {nnkCommentStmt, nnkEmpty}: result = true
    inner = inner[^1]

proc isCallOf(n: NimNode; names: openArray[string]): bool =
  result = false
  if n.kind in {nnkCall, nnkCommand} and n.len > 1:
    for name in names:
      if n[0].eqIdent(name): result = true

proc isBrackets*(n: NimNode): bool =
  ## Whether the expression is what the brackets became. With statements in front of them the
  ## write cannot be written again without running these twice, so it does not compile.
  let inner = unwrapped(n)
  result = isCallOf(inner, ["index"]) and inner.len == 3
  if result and hasStatements(n):
    error("the left side of a write has statements before the brackets: put them on a line of their own", n)

proc indexList*(n: NimNode): NimNode =
  ## The list of indices, written again without the conversion the compiler put around it.
  result = unwrapped(n)

proc placedTree*(a: NimNode): NimNode =
  ## The array as it is written, with `placeToWrite` for every pair of brackets on the way to
  ## the numbers.
  let n = unwrapped(a)
  if isBrackets(a):
    result = newCall(ident"placeToWrite", placedTree(n[1]), indexList(n[2]))
  elif isCallOf(n, viewers) and not hasStatements(a):
    # a new call, so that the compiler gives it types again
    result = newCall(n[0], placedTree(n[1]))
    for k in 2 ..< n.len:
      var argument = n[k]
      while argument.kind in conversions: argument = argument[^1]
      result.add argument
  else:
    result = a
