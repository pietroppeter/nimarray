## The second plugin of the post *A plugin that knows arrays*: a module plugin of Nimony, which
## `oneLoop()` of `onepass.nim` puts to work on nimarray's own `Array`. It takes each expression of
## two operations or more (`+ - * /`, `exp`, `log`, `sqrt`, `abs`, a minus in front) and writes
## both ways to compute it: one loop, and the expression as it was. Which one runs is decided when the
## program runs, because the text does not say what an array holds: `match` looks at each array.
##
##   let x0 = a; let x1 = b; let x2 = c
##   if fits(m, 2): (z[i] = x0[i] + x1[i] * x2[i], for every i)
##   else: x0 + x1 * x2
import plugins

type Leaf = object
  tree: NifCursor
  name, row: SymId       # the array or the number, and how the loop reads it

proc unwrapped(n: NifCursor): NifCursor =
  result = n
  while result.exprKind == ParX: result = firstChild(result)

proc isFrom(name, module: string): bool =
  ## Whether the last part of `+.0.ope6dr4gm` starts with `ope`: Nimony makes it from the name of the
  ## module's file, `operators`, and a checksum.
  var at = 0
  var k = 0
  while k < name.len:
    if name[k] == '.': at = k + 1
    k = k + 1
  result = name.len >= at + 3 and name[at] == module[0] and name[at + 1] == module[1] and name[at + 2] == module[2]

proc operation(n: NifCursor; each: var string): int =
  ## How many arrays the operation takes, 0 when it is none the loop can do. `each` is its name inside
  ## the loop.
  result = 0
  if not (n.exprKind == InfixX or n.exprKind == PrefixX or n.exprKind == CallX): return
  let f = firstChild(n)
  if f.kind != Symbol: return
  var operands = 0
  for c in n.children: operands = operands + 1
  operands = operands - 1
  let name = symBasename(f.symId)
  if isFrom(symText(f), "ope"):
    if operands == 2 and (name == "+" or name == "-" or name == "*" or name == "/"):
      each = name
      result = 2
    elif operands == 1 and name == "-":
      each = "negativeEach"
      result = 1
  elif isFrom(symText(f), "fun") and operands == 1:
    if name == "exp" or name == "log" or name == "sqrt" or name == "abs" or name == "negative":
      each = name & "Each"
      result = 1

proc operations(n: NifCursor): int =
  ## How many operations the loop would do.
  let n = unwrapped(n)
  var each = ""
  result = 0
  if operation(n, each) > 0:
    result = 1
    var k = 0
    for c in n.children:
      if k > 0: result = result + operations(c)
      k = k + 1

proc collect(leaves: var seq[Leaf]; n: NifCursor) =
  ## The arrays and the numbers the expression starts from, a name used twice once.
  let n = unwrapped(n)
  var each = ""
  if operation(n, each) > 0:
    var k = 0
    for c in n.children:
      if k > 0: collect(leaves, c)
      k = k + 1
  else:
    if n.kind == Symbol:
      for leaf in leaves:
        if leaf.tree.kind == Symbol and leaf.tree.symId == n.symId: return
    leaves.add Leaf(tree: n, name: genSym(), row: genSym())

proc write(t: var NifBuilder; leaves: seq[Leaf]; at: var int; n: NifCursor; inLoop: bool; i: SymId) =
  ## The expression on the leaves' own names: on one item inside the loop, on whole arrays outside.
  let n = unwrapped(n)
  var each = ""
  let operands = operation(n, each)
  if operands == 0:
    var which = at
    var known = false
    if n.kind == Symbol:
      var k = 0
      while k < at:
        if leaves[k].tree.kind == Symbol and leaves[k].tree.symId == n.symId:
          which = k
          known = true
        k = k + 1
    if not known: at = at + 1
    if inLoop:
      t.withTree CallX, n.info:
        t.addIdent "at"
        t.addSymUse leaves[which].row, n.info
        t.addSymUse i, n.info
    else: t.addSymUse leaves[which].name, n.info
  else:
    t.withTree (if operands == 2: InfixX else: CallX), n.info:
      if inLoop: t.addIdent each
      else: t.addSymUse firstChild(n).symId, n.info
      var k = 0
      for c in n.children:
        if k > 0: write(t, leaves, at, c, inLoop, i)
        k = k + 1

proc rewrite(t: var NifBuilder; n: var NifCursor)

proc declare(t: var NifBuilder; kind: NimonyStmt; name: SymId; info: LineInfo) =
  ## `let name =` or `var name =`, up to its value.
  t.addSymDef name, info
  t.addEmptyNode3 info       # no star, no pragmas, no type

proc call(t: var NifBuilder; f: string; x: SymId; info: LineInfo) =
  t.withTree CallX, info:
    t.addIdent f
    t.addSymUse x, info

proc bothWays(t: var NifBuilder; n: NifCursor) =
  ## The expression as one loop, and as it was.
  let info = n.info
  var leaves: seq[Leaf] = @[]
  collect(leaves, n)
  let m = genSym()
  let made = genSym()
  let z = genSym()
  let i = genSym()
  let count = genSym()
  t.withTree ExprX, info:
    t.withTree StmtsS, info:
      for leaf in leaves:
        t.withTree LetS, info:
          declare(t, LetS, leaf.name, info)
          var tree = leaf.tree
          rewrite(t, tree)
      t.withTree VarS, info:
        declare(t, VarS, m, info)
        t.withTree CallX, info: t.addIdent "noMatch"
      for leaf in leaves:
        t.withTree CallS, info:
          t.addIdent "match"
          t.addSymUse m, info
          t.addSymUse leaf.name, info
    t.withTree IfS, info:
      t.withTree ElifU, info:
        t.withTree CallX, info:
          t.addIdent "fits"
          t.addSymUse m, info
          t.addIntLit operations(n)
        t.withTree ExprX, info:
          t.withTree StmtsS, info:
            t.withTree LetS, info:
              declare(t, LetS, made, info)
              call(t, "answer", m, info)
            t.withTree LetS, info:
              declare(t, LetS, z, info)
              call(t, "numbers", made, info)
            t.withTree LetS, info:
              declare(t, LetS, count, info)
              call(t, "count", m, info)
            for leaf in leaves:
              t.withTree LetS, info:
                declare(t, LetS, leaf.row, info)
                call(t, "numbers", leaf.name, info)
            t.withTree VarS, info:
              declare(t, VarS, i, info)
              t.addIntLit 0
            t.withTree WhileS, info:
              t.withTree InfixX, info:
                t.addIdent "<"
                t.addSymUse i, info
                t.addSymUse count, info
              t.withTree StmtsS, info:
                t.withTree AsgnS, info:
                  t.withTree AtX, info:
                    t.addSymUse z, info
                    t.addSymUse i, info
                  var at = 0
                  write(t, leaves, at, n, true, i)
                t.withTree AsgnS, info:
                  t.addSymUse i, info
                  t.withTree InfixX, info:
                    t.addIdent "+"
                    t.addSymUse i, info
                    t.addIntLit 1
          t.addSymUse made, info
      t.withTree ElseU, info:
        var seen = 0
        write(t, leaves, seen, n, false, i)

proc rewrite(t: var NifBuilder; n: var NifCursor) =
  if n.kind != TagLit: t.takeTree n
  elif operations(n) >= 2:
    bothWays(t, n)
    skip n
  else:
    t.copyInto(n):
      while n.hasMore: rewrite(t, n)

proc transform(): NifBuilder =
  result = createTree()
  var n = loadPluginInput()
  rewrite(result, n)

saveTree transform()
