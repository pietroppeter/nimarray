## The second plugin of the post *A plugin that knows arrays*: it turns an expression on nimarray's own
## `Array` into a single loop. Two things can put it to work, and it is the same program for both:
## `oneLoop()` of `oneloop.nim`, in a module that asks for it, or `always.nim`, a plugin on the type
## `Array`, in every module with an expression to join.
##
## It takes each expression of two operations or more and writes both ways to compute it, the loop and
## the expression as it was. Which one runs is decided when the program runs, because the text does not
## say what an array holds: `match` (in `onepass.nim`) looks at each array.
##
##   let x0 = a; let x1 = b; let x2 = c
##   if fits(m, 2): (z[i] = x0[i] + x1[i] * x2[i], for every i)
##   else: x0 + x1 * x2
##
## Every name it writes is one that `bindSym` finds in the library, so nothing in the program can take
## its place, and an operator is known by the module that declares it, never by its name alone.
import plugins
import nimarray/[operators, functions, brackets, backend, ops, kernels, onepass]

type
  Leaf = object
    ## What an expression starts from: an array or a number.
    tree: NifCursor
    name, lane, row: SymId     # the leaf, how the loop reads it, and its part in this block
  Library = object
    ## The modules that declare the operators, the functions, and what else changes no array.
    operators, functions: string
    quiet: seq[string]
  Operation = object
    operands: int              # 0 when it is none the loop can do
    name: string               # "+", "exp", or "square"

const least = 2                # an expression with fewer operations stays as it is

proc unwrapped(n: NifCursor): NifCursor =
  result = n
  while result.exprKind == ParX: result = firstChild(result)

proc moduleOf(name: string): string =
  ## `ope6dr4gm` in `+.0.ope6dr4gm`: what comes after the last dot.
  result = ""
  for c in name:
    if c == '.': result = ""
    else: result.add c

proc library(): Library =
  ## The modules, by one name that each has and no other: `bindSym` knows where it is declared.
  var t = createTree()
  t.withTree StmtsS, NoLineInfo:
    t.bindSym "//"
    t.bindSym "variance"
    t.bindSym "index"
    t.bindSym "strides"
    t.bindSym "newSeq"
  var modules: seq[string] = @[]
  var names = snapshot(t)
  for n in names.children:
    var name = ""
    if n.kind == Symbol: name = symText(n)
    else:
      for c in n.children: name = symText(c)
    modules.add moduleOf(name)
  result = Library(operators: modules[0], functions: modules[1], quiet: modules)

proc has(list: seq[string]; name: string): bool =
  result = false
  for x in list:
    if x == name: return true

proc isTwo(n: NifCursor): bool =
  result = (n.kind == IntLit and intValue(n) == 2) or (n.kind == FloatLit and floatValue(n) == 2.0)

proc operation(lib: Library; n: NifCursor): Operation =
  ## The operation, if it is one of the library's that a loop can do.
  result = Operation(operands: 0, name: "")
  if not (n.exprKind == InfixX or n.exprKind == PrefixX or n.exprKind == CallX): return
  let f = firstChild(n)
  if f.kind != Symbol: return
  let module = moduleOf(symText(f))
  if module != lib.operators and module != lib.functions: return
  var operands: seq[NifCursor] = @[]
  var k = 0
  for c in n.children:
    if k > 0: operands.add c
    k = k + 1
  let name = symBasename(f.symId)
  if module == lib.operators:
    if operands.len == 2:
      if name == "+" or name == "-" or name == "*" or name == "/": result = Operation(operands: 2, name: name)
      elif name == "^" and isTwo(operands[1]): result = Operation(operands: 1, name: "square")
    elif operands.len == 1 and name == "-": result = Operation(operands: 1, name: "negative")
  elif operands.len == 1:
    case name
    of "exp", "log", "sqrt", "abs", "negative", "sin", "cos", "tanh", "log1p", "expm1", "square":
      result = Operation(operands: 1, name: name)
    else: discard

proc operands(n: NifCursor; op: Operation): seq[NifCursor] =
  ## What the operation works on. The 2 of `x ^ 2` is not one.
  result = @[]
  var k = 0
  for c in n.children:
    if k > 0 and k <= op.operands: result.add c
    k = k + 1

proc operations(lib: Library; n: NifCursor): int =
  ## How many operations the loop would do.
  let n = unwrapped(n)
  let op = operation(lib, n)
  result = 0
  if op.operands > 0:
    result = 1
    for c in operands(n, op): result = result + operations(lib, c)

proc isQuiet(lib: Library; n: NifCursor): bool =
  ## Whether computing `n` surely changes no array: names, numbers, and calls of the library's own
  ## functions, which never change their arguments (decision 0014).
  result = true
  if n.kind != TagLit: return
  case n.exprKind
  of CallX, InfixX, PrefixX, CmdX:
    let f = firstChild(n)
    if f.kind != Symbol or not has(lib.quiet, moduleOf(symText(f))): return false
  of ParX, DotX, DdotX, AtX, AconstrX, ConvX, HconvX, HderefX, DerefX, SufX, TrueX, FalseX, NegX, AddX, SubX, MulX, DivX: discard
  else: return n.typeKind != NoType
  for c in n.children:
    if not isQuiet(lib, c): return false

proc keepsOrder(lib: Library; n: NifCursor; computed: var bool): bool =
  ## The loop takes all its arrays first and computes afterwards. That is the same thing, unless a call
  ## on the right of a finished operation changes an array which that operation has read.
  let n = unwrapped(n)
  let op = operation(lib, n)
  if op.operands == 0: return not computed or isQuiet(lib, n)
  result = true
  for c in operands(n, op):
    if not keepsOrder(lib, c, computed): return false
  computed = true

proc canJoin(lib: Library; n: NifCursor): bool =
  var computed = false
  result = operations(lib, n) >= least and keepsOrder(lib, n, computed)

proc collect(leaves: var seq[Leaf]; lib: Library; n: NifCursor) =
  ## The arrays and the numbers the expression starts from, a name used twice once.
  let n = unwrapped(n)
  let op = operation(lib, n)
  if op.operands > 0:
    for c in operands(n, op): collect(leaves, lib, c)
  else:
    if n.kind == Symbol:
      for leaf in leaves:
        if leaf.tree.kind == Symbol and leaf.tree.symId == n.symId: return
    leaves.add Leaf(tree: n, name: genSym(), lane: genSym(), row: genSym())

proc callee(t: var NifBuilder; op: Operation) =
  ## The function of one number: the library's own, so that the bits are the same.
  if op.name == "square": t.bindSym "squareOf"
  else:
    t.bindSym "unaryFloat"
    case op.name
    of "exp": t.bindSym "uExp"
    of "log": t.bindSym "uLog"
    of "sqrt": t.bindSym "uSqrt"
    of "abs": t.bindSym "uAbs"
    of "sin": t.bindSym "uSin"
    of "cos": t.bindSym "uCos"
    of "tanh": t.bindSym "uTanh"
    of "log1p": t.bindSym "uLog1p"
    of "expm1": t.bindSym "uExpm1"
    else: t.bindSym "uNegative"

proc write(t: var NifBuilder; lib: Library; leaves: seq[Leaf]; at: var int; n: NifCursor; inLoop: bool; i: SymId) =
  ## The expression on the leaves' own names: on one item inside the loop, on whole arrays outside.
  let n = unwrapped(n)
  let op = operation(lib, n)
  if op.operands == 0:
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
        t.bindSym "itemOf"
        t.addSymUse leaves[which].row, n.info
        t.addSymUse i, n.info
    else: t.addSymUse leaves[which].name, n.info
  elif not inLoop:
    # as it was, on the new names
    var k = 0
    t.withTree n.exprKind, n.info:
      for c in n.children:
        if k > 0 and k <= op.operands: write(t, lib, leaves, at, c, inLoop, i)
        else: t.addSubtree c
        k = k + 1
  elif op.operands == 2:
    t.withTree InfixX, n.info:
      t.addIdent op.name
      for c in operands(n, op): write(t, lib, leaves, at, c, inLoop, i)
  else:
    t.withTree CallX, n.info:
      callee(t, op)
      for c in operands(n, op): write(t, lib, leaves, at, c, inLoop, i)

proc rewrite(t: var NifBuilder; lib: Library; n: var NifCursor)

template declared(t: var NifBuilder; kind: NimonyStmt; name: SymId; info: LineInfo; value: untyped) =
  ## `let name = value`, or `var`.
  t.withTree kind, info:
    t.addSymDef name, info
    t.addEmptyNode3 info       # no star, no pragmas, no type
    value

template increased(t: var NifBuilder; name: SymId; info: LineInfo; by: untyped) =
  t.withTree AsgnS, info:
    t.addSymUse name, info
    t.withTree InfixX, info:
      t.addIdent "+"
      t.addSymUse name, info
      by

template whileLess(t: var NifBuilder; a, b: SymId; info: LineInfo; body: untyped) =
  t.withTree WhileS, info:
    t.withTree InfixX, info:
      t.addIdent "<"
      t.addSymUse a, info
      t.addSymUse b, info
    t.withTree StmtsS, info: body

proc theLoop(t: var NifBuilder; lib: Library; leaves: seq[Leaf]; n: NifCursor; m: SymId) =
  ## A few hundred items at a time, so that a number inside an array can be read as that many copies.
  let info = n.info
  let made = genSym()
  let z = genSym()
  let row = genSym()
  let count = genSym()
  let start = genSym()
  let size = genSym()
  let i = genSym()
  declared(t, LetS, count, info):
    t.withTree CallX, info:
      t.bindSym "countOf"
      t.addSymUse m, info
  declared(t, LetS, made, info):
    t.withTree CallX, info:
      t.bindSym "answerOf"
      t.addSymUse m, info
  declared(t, LetS, z, info):
    t.withTree CallX, info:
      t.bindSym "laneOf"
      t.addSymUse made, info
      t.addSymUse count, info
  for leaf in leaves:
    declared(t, LetS, leaf.lane, info):
      t.withTree CallX, info:
        t.bindSym "laneOf"
        t.addSymUse leaf.name, info
        t.addSymUse count, info
  declared(t, VarS, start, info): t.addIntLit 0
  whileLess(t, start, count, info):
    declared(t, LetS, size, info):
      t.withTree CallX, info:
        t.bindSym "blockAt"
        t.addSymUse start, info
        t.addSymUse count, info
    declared(t, LetS, row, info):
      t.withTree CallX, info:
        t.bindSym "rowAt"
        t.addSymUse z, info
        t.addSymUse start, info
    for leaf in leaves:
      declared(t, LetS, leaf.row, info):
        t.withTree CallX, info:
          t.bindSym "rowAt"
          t.addSymUse leaf.lane, info
          t.addSymUse start, info
    declared(t, VarS, i, info): t.addIntLit 0
    whileLess(t, i, size, info):
      t.withTree AsgnS, info:
        t.withTree AtX, info:
          t.addSymUse row, info
          t.addSymUse i, info
        var at = 0
        write(t, lib, leaves, at, n, true, i)
      increased(t, i, info): t.addIntLit 1
    increased(t, start, info): t.addSymUse size, info
  t.addSymUse made, info

proc bothWays(t: var NifBuilder; lib: Library; n: NifCursor) =
  ## The expression as one loop, and as it was.
  let info = n.info
  var leaves: seq[Leaf] = @[]
  collect(leaves, lib, n)
  let m = genSym()
  t.withTree ExprX, info:
    t.withTree StmtsS, info:
      for leaf in leaves:
        declared(t, LetS, leaf.name, info):
          var tree = leaf.tree
          rewrite(t, lib, tree)
      declared(t, VarS, m, info):
        t.withTree CallX, info: t.bindSym "noMatch"
      for leaf in leaves:
        t.withTree CallS, info:
          t.bindSym "match"
          t.addSymUse m, info
          t.addSymUse leaf.name, info
    t.withTree IfS, info:
      t.withTree ElifU, info:
        t.withTree CallX, info:
          t.bindSym "fits"
          t.addSymUse m, info
          t.addIntLit operations(lib, n)
        t.withTree StmtsS, info: theLoop(t, lib, leaves, n, m)
      t.withTree ElseU, info:
        t.withTree StmtsS, info:
          t.withTree CallS, info:
            t.bindSym "forget"       # an array that only this expression holds can be written over
            t.addSymUse m, info
          var seen = 0
          write(t, lib, leaves, seen, n, false, m)

proc rewrite(t: var NifBuilder; lib: Library; n: var NifCursor) =
  if n.kind != TagLit or n.otherKind == ParamsU: t.takeTree n
  elif canJoin(lib, n):
    bothWays(t, lib, n)
    skip n
  else:
    t.copyInto(n):
      while n.hasMore: rewrite(t, lib, n)

proc transform(): NifBuilder =
  result = createTree()
  var n = loadPluginInput()
  rewrite(result, library(), n)

saveTree transform()
