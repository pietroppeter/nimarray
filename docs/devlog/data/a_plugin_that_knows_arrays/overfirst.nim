## The first plugin of the post *A plugin that knows arrays*: a type plugin of Nimony for a type
## that shares its numbers on assignment, as nimarray's `Array` does. The first operation of an
## expression makes the new array, and the others write over it: `a + b * c` becomes
## `overSecond(opAdd, a, b * c)`. It is a program of its own, which Nimony runs on every module that
## uses the type. No owner is counted: the answer of an operator is new, and has no name.
##
## The promise a type makes by carrying it: the operators `+ - *` of its module always answer with
## a new array, and the module has `overFirst` and `overSecond`, which write over that operand.
import plugins

proc unwrapped(n: NifCursor): NifCursor =
  ## The expression inside parentheses.
  result = n
  while result.exprKind == ParX: result = firstChild(result)

proc moduleOf(name: string): string =
  ## `sharedvec` in `+.0.sharedvec`: what comes after the last dot.
  result = ""
  for c in name:
    if c == '.': result = ""
    else: result.add c

proc operation(n: NifCursor; module: string): string =
  ## The name of the operation, when `n` is one of the type's own operators on two arrays.
  result = ""
  if n.exprKind == InfixX or n.exprKind == CallX:
    let f = firstChild(n)
    if f.kind == Symbol and moduleOf(symText(f)) == module:
      let name = symBasename(f.symId)
      if name == "+": result = "opAdd"
      elif name == "-": result = "opSubtract"
      elif name == "*": result = "opMultiply"

proc rewrite(t: var NifBuilder; n: var NifCursor; module: string) =
  if n.kind != TagLit:
    t.takeTree n
    return
  let op = operation(n, module)
  if op.len > 0:
    var left = firstChild(n)
    skip left
    var right = left
    skip right
    let newFirst = operation(unwrapped(left), module).len > 0
    let newSecond = operation(unwrapped(right), module).len > 0
    if newFirst or newSecond:
      t.withTree CallX, n.info:
        t.addIdent (if newFirst: "overFirst" else: "overSecond")
        t.addIdent op
        rewrite(t, left, module)
        rewrite(t, right, module)
      skip n
      return
  t.copyInto(n):
    while n.hasMore: rewrite(t, n, module)

proc transform(module: string): NifBuilder =
  result = createTree()
  var n = loadPluginInput()
  rewrite(result, n, module)

var types = loadTypeDefinitions()
saveTree transform(moduleOf(symText(firstChild(types))))
