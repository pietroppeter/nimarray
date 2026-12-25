## Internal: how the plugins of Nimony read the left side of a write. It is included by
## `update.nim` and `placed.nim`, and does what `compat/leftside.nim` does on Nim 2; the two
## must agree. `a[m]` reaches a plugin with its types, as `(expr (call index a ...))`.

proc isNamed(n: NifCursor; name: string): bool =
  ## Whether the node is the name, or a symbol of that name: `index.0.bra...`.
  if n.kind == Symbol:
    let s = n.symText
    result = s.len > name.len and s[name.len] == '.'
    var k = 0
    while result and k < name.len:
      if s[k] != name[k]: result = false
      k = k + 1
  else:
    result = eqIdent(n, name)

proc unwrapped(n: NifCursor): NifCursor =
  ## The expression inside parentheses and what a template leaves around it: the last child.
  result = n
  while result.exprKind == ExprX or result.exprKind == ParX:
    var last = result
    for c in result.children: last = c
    result = last

proc hasStatements(n: NifCursor): bool =
  ## Whether something runs before the expression: `(echo 1; a[0])`.
  result = false
  var inner = n
  while inner.exprKind == ExprX or inner.exprKind == ParX:
    var last = inner
    var k = 0
    for c in inner.children:
      # what stands before the last child: `(stmts)` with nothing in it, or statements
      if k > 0 and not (last.stmtKind == StmtsS and not firstChild(last).hasMore): result = true
      last = c
      k = k + 1
    inner = last

proc isCall(n: NifCursor): bool =
  result = n.exprKind == CallX or n.exprKind == HcallX or n.exprKind == CmdX

proc isBrackets(n: NifCursor): bool =
  ## Whether the expression is what the brackets became.
  let c = unwrapped(n)
  result = isCall(c) and isNamed(firstChild(c), "index")

proc refused(n: NifCursor): bool =
  ## Whether the brackets have statements in front of them: the write cannot be written again
  ## without running these twice, so it must not compile.
  result = isBrackets(n) and hasStatements(n)

const refusal = "the left side of a write has statements before the brackets: put them on a line of their own"

proc givesView(n: NifCursor): bool =
  ## Whether it calls a function whose answer can be a view of its first argument.
  let c = unwrapped(n)
  result = false
  if isCall(c):
    let f = firstChild(c)
    result = isNamed(f, "T") or isNamed(f, "mT") or isNamed(f, "matrixTranspose") or
             isNamed(f, "permuteDims") or isNamed(f, "reshape") or isNamed(f, "slice") or
             isNamed(f, "squeeze") or isNamed(f, "expandDims") or isNamed(f, "flip") or
             isNamed(f, "moveaxis") or isNamed(f, "asarray") or isNamed(f, "astype") or isNamed(f, "to") or
             isNamed(f, "real") or isNamed(f, "imag") or isNamed(f, "diagonal")

proc addPlaced(t: var NifBuilder; n: NifCursor) =
  ## The array as it is written, with `placeToWrite` for every pair of brackets on the way to
  ## the numbers.
  let brackets = isBrackets(n)
  if brackets or givesView(n):
    t.withTree CallX, n.info:
      var k = 0
      for c in unwrapped(n).children:
        if k == 0 and brackets: t.addIdent "placeToWrite"
        elif k == 1: addPlaced(t, c)
        else:
          var x = c
          t.takeTree x
        k = k + 1
  else:
    var x = n
    t.takeTree x
