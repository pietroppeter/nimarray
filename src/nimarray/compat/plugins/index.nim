## A Nimony plugin: one index between the brackets, turned into a value before its type is
## looked at. It does on Nimony what the macro `ix` of `compat/syntax.nim` does on Nim 2, and
## the two must agree: `_` becomes `wholeAxis`, a bar becomes `stepped`, `a ..< b` becomes
## `a .. before(b)`, everything else goes to `toIndex`.
##
## It is a program of its own, which Nimony builds and runs while it compiles a call of `ix`;
## Nim 2 never reads it. Internal: nothing here is for a user's program.
import plugins

proc child(n: NifCursor; k: int): NifCursor =
  ## The child number `k` of a compound node.
  result = n
  var at = 0
  for c in n.children:
    if at == k: result = c
    at = at + 1

proc count(n: NifCursor): int =
  result = 0
  for c in n.children: result = result + 1

proc isInfix(n: NifCursor; name: string): bool =
  result = n.exprKind == InfixX and eqIdent(child(n, 0), name)

proc isRange(n: NifCursor): bool =
  result = isInfix(n, "..") or isInfix(n, "..<")

proc addRange(t: var NifBuilder; op, first, last: NifCursor; info: LineInfo) =
  ## `first .. last` as it is; `first ..< last` as `first .. before(last)`.
  t.withTree InfixX, info:
    t.addIdent ".."
    var a = first
    t.takeTree a
    var b = last
    if eqIdent(op, "..<"):
      t.withTree CallX, info:
        t.addIdent "before"
        t.takeTree b
    else:
      t.takeTree b

proc convert(t: var NifBuilder; n: NifCursor) =
  let info = n.info
  if eqIdent(n, "_"):
    t.addIdent "wholeAxis"
  elif isInfix(n, "|"):
    # `_ | 2`, or a range in parentheses and a step
    t.withTree CallX, info:
      t.addIdent "stepped"
      convert(t, child(n, 1))
      var step = child(n, 2)
      t.takeTree step
  elif isRange(n) and isInfix(child(n, 2), "|"):
    # `0 .. 5 | 2` is read as `0 .. (5 | 2)`: the bar binds first
    let bar = child(n, 2)
    t.withTree CallX, info:
      t.addIdent "stepped"
      t.withTree CallX, info:
        t.addIdent "toIndex"
        addRange(t, child(n, 0), child(n, 1), child(bar, 1), info)
      var step = child(bar, 2)
      t.takeTree step
  elif isRange(n):
    t.withTree CallX, info:
      t.addIdent "toIndex"
      addRange(t, child(n, 0), child(n, 1), child(n, 2), info)
  elif n.exprKind == ParX and count(n) == 1:
    convert(t, child(n, 0))
  else:
    t.withTree CallX, info:
      t.addIdent "toIndex"
      var whole = n
      t.takeTree whole

proc transform(input: NifCursor): NifBuilder =
  result = createTree()
  convert(result, callArgs(input))

saveTree transform(loadPluginInput())
