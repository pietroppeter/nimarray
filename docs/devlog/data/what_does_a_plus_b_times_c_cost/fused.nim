## Three toys that run `a + b * c` without a temporary array as long as the arrays, for the
## post *What does `a + b * c` cost?*. Two record the expression when the program runs, as a
## small tree (`Lazy`), and run it when the numbers are asked for: `runPerItem` walks the
## tree once for every item, `runInBlocks` runs each operation on 1024 items at a time, as
## numexpr does. The third, `fused`, reads the expression when the program is compiled and
## writes the one loop. They are toys of this post: floats only, one dimension, `+ - * /`.
import std/macros

type
  LazyKind* = enum lkLeaf, lkPlus, lkMinus, lkTimes, lkOver
  Lazy* = ref object
    ## A recorded expression: some numbers, or an operation on two recorded expressions.
    kind*: LazyKind
    items: seq[float]     # lkLeaf: the numbers
    left, right: Lazy     # an operation: what it is done to
    scratch: seq[float]   # an operation: the block of its answer being computed
    len: int

const blockItems* = 1024

proc lazy*(items: seq[float]): Lazy =
  ## Some numbers, as the leaf of an expression. The numbers are copied once, here.
  Lazy(kind: lkLeaf, items: items, len: items.len)

proc record(kind: LazyKind; a, b: Lazy): Lazy =
  doAssert a.len == b.len
  Lazy(kind: kind, left: a, right: b, len: a.len)

proc `+`*(a, b: Lazy): Lazy = record(lkPlus, a, b)
proc `-`*(a, b: Lazy): Lazy = record(lkMinus, a, b)
proc `*`*(a, b: Lazy): Lazy = record(lkTimes, a, b)
proc `/`*(a, b: Lazy): Lazy = record(lkOver, a, b)

# ---- One item at a time: the tree is walked for every item.

proc valueAt(e: Lazy; i: int): float =
  case e.kind
  of lkLeaf: e.items[i]
  of lkPlus: valueAt(e.left, i) + valueAt(e.right, i)
  of lkMinus: valueAt(e.left, i) - valueAt(e.right, i)
  of lkTimes: valueAt(e.left, i) * valueAt(e.right, i)
  of lkOver: valueAt(e.left, i) / valueAt(e.right, i)

proc runPerItem*(e: Lazy): seq[float] =
  ## One loop over the items; at each item the whole tree is walked.
  newSeq(result, e.len)
  for i in 0 ..< e.len: result[i] = valueAt(e, i)

# ---- A block at a time: each operation is a loop over at most 1024 items.

proc loopOver(kind: LazyKind; dest: var openArray[float]; destStart: int;
              x: openArray[float]; xStart: int; y: openArray[float]; yStart: int; n: int) =
  ## One operation on `n` items: the only loops of `runInBlocks`.
  case kind
  of lkPlus:
    for i in 0 ..< n: dest[destStart + i] = x[xStart + i] + y[yStart + i]
  of lkMinus:
    for i in 0 ..< n: dest[destStart + i] = x[xStart + i] - y[yStart + i]
  of lkTimes:
    for i in 0 ..< n: dest[destStart + i] = x[xStart + i] * y[yStart + i]
  of lkOver:
    for i in 0 ..< n: dest[destStart + i] = x[xStart + i] / y[yStart + i]
  of lkLeaf: discard

proc runBlock(e: Lazy; start, n: int; dest: var openArray[float]; destStart: int) =
  ## Items `start ..< start + n` of an operation, written to `dest` from `destStart`. An
  ## operand that is an operation is computed first into its own scratch block; an operand
  ## that is a leaf is read where it is.
  let l = e.left
  let r = e.right
  if l.kind != lkLeaf:
    if l.scratch.len == 0: newSeq(l.scratch, min(blockItems, l.len))
    runBlock(l, start, n, l.scratch, 0)
  if r.kind != lkLeaf:
    if r.scratch.len == 0: newSeq(r.scratch, min(blockItems, r.len))
    runBlock(r, start, n, r.scratch, 0)
  if l.kind == lkLeaf and r.kind == lkLeaf: loopOver(e.kind, dest, destStart, l.items, start, r.items, start, n)
  elif l.kind == lkLeaf: loopOver(e.kind, dest, destStart, l.items, start, r.scratch, 0, n)
  elif r.kind == lkLeaf: loopOver(e.kind, dest, destStart, l.scratch, 0, r.items, start, n)
  else: loopOver(e.kind, dest, destStart, l.scratch, 0, r.scratch, 0, n)

proc runInBlocks*(e: Lazy): seq[float] =
  ## The recorded expression, 1024 items at a time: the temporaries are blocks of 1024
  ## floats, 8 KB each, that stay in the nearest cache.
  doAssert e.kind != lkLeaf
  newSeq(result, e.len)
  var start = 0
  while start < e.len:
    runBlock(e, start, min(blockItems, e.len - start), result, start)
    start += blockItems

# ---- When the program is compiled: the expression becomes one loop.

proc indexed(e: NimNode; i: NimNode; names: var seq[NimNode]): NimNode =
  ## The expression with every name `x` replaced by `x[i]`; `names` collects the names.
  case e.kind
  of nnkIdent, nnkSym:
    var seen = false
    for n in names:
      if n.eqIdent(e): seen = true
    if not seen: names.add ident(e.strVal)
    result = nnkBracketExpr.newTree(ident(e.strVal), i)
  of nnkInfix:
    result = nnkInfix.newTree(e[0], indexed(e[1], i, names), indexed(e[2], i, names))
  of nnkPar:
    result = nnkPar.newTree(indexed(e[0], i, names))
  of nnkFloatLit .. nnkFloat64Lit, nnkIntLit .. nnkInt64Lit:
    result = e
  else:
    error("fused: only names, numbers and operators", e)

macro fused*(e: untyped): untyped =
  ## `fused(a + b * c)`, for seqs of floats: a procedure with one loop,
  ## `answer[i] = a[i] + b[i] * c[i]`, and a call of it on a new seq.
  let i = genSym(nskForVar, "i")
  let answer = genSym(nskParam, "answer")
  let loop = genSym(nskProc, "fusedLoop")
  var names: seq[NimNode]
  let body = indexed(e, i, names)
  var params = @[newEmptyNode(),
    newIdentDefs(answer, nnkVarTy.newTree(nnkBracketExpr.newTree(ident"openArray", ident"float")))]
  for n in names:
    params.add newIdentDefs(n, nnkBracketExpr.newTree(ident"openArray", ident"float"))
  let loopBody = quote do:
    for `i` in 0 ..< `answer`.len: `answer`[`i`] = `body`
  let made = genSym(nskVar, "made")
  var call = newCall(loop, made)
  for n in names: call.add n
  let first = names[0]
  result = newStmtList(
    newProc(loop, params, loopBody),
    quote do:
      block:
        var `made`: seq[float]
        newSeq(`made`, `first`.len)
        `call`
        `made`)
  result = nnkBlockExpr.newTree(newEmptyNode(), result)
