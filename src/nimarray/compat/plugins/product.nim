## A Nimony plugin: the matrix product written `x @ w`, refused when it stands beside another
## operator without parentheses. It does on Nimony what the macro `matrixProductOf` of
## `compat/syntax.nim` does on Nim 2, and the two must agree.
##
## It is a program of its own, which Nimony builds and runs while it compiles a use of `@`;
## Nim 2 never reads it. Internal: nothing here is for a user's program.
import plugins

proc transform(input: NifCursor): NifBuilder =
  var x1 = callArgs(input)
  var x2 = x1
  var at = 0
  for c in input.children:
    if at == 2: x2 = c       # the wrapper is (stmts name x1 x2)
    at = at + 1
  # a chain, `a @ b @ c`, is `(a @ b) @ c` in Nim as in Python: the left side may be a product
  var chain = false
  if x1.exprKind == InfixX:
    var first = 0
    for c in x1.children:
      if first == 0: chain = eqIdent(c, "@")
      first = first + 1
  if (x1.exprKind == InfixX and not chain) or x1.exprKind == PrefixX or x2.exprKind == InfixX:
    return errorTree("`@` binds more loosely than every other operator in Nim: `x @ w + b` " &
      "would be `x @ (w + b)`. Put the product in parentheses: `(x @ w) + b`", x1)
  result = createTree()
  result.withTree CallX, input.info:
    result.addIdent "matmul"
    result.takeTree x1
    result.takeTree x2

saveTree transform(loadPluginInput())
