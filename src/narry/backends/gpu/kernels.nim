## Internal: the kernels of the GPU backend, as text in WGSL. A kernel is a small program that a crowd of workers runs at once, each
## knowing only its number (`id`), and here a worker's number is the place of an item in reading order.
##
## There are three shapes of kernel, and everything the backend computes is one of them:
##
## - `itemKernel`: an item of the answer from an item of each of some arrays, by the steps of a `Recipe`: one operation, or a
##   whole formula;
## - `foldKernel`: up to `foldLen` items along an axis become one (a sum, the largest). An item may be computed by a recipe too;
## - `blockKernel`: a block of a matrix product, up to four rows by four columns, and `productKernel`, one item of it: the plain way,
##   kept as the check.
##
## What a kernel is told (how many items there are, shapes, strides, offsets, the numbers of the formula) comes in one row of
## whole numbers, so a kernel is compiled once for each formula, and not for each shape or each number.
import ../../dtypes, ../../ops
import careful

const
  toldLen* = 32          ## how many whole numbers the kernel of a product is told
  maxAxes* = 8           ## the most axes a kernel can walk
  workers* = 64          ## how many workers are in a group
  foldLen* = 128         ## how many items one worker folds: what NumPy adds up as one block

const gpuDTypes* = {dtBool, dtInt32, dtUint32, dtFloat32}
  ## The dtypes a GPU has through WebGPU: nothing of 64 bits. A bool takes 32 of them.

proc typeName(d: DType): string =
  ## The dtype in WGSL. A bool is a `u32`, 0 or 1: WGSL keeps no `bool` in memory.
  if d == dtFloat32: result = "f32"
  elif d == dtInt32: result = "i32"
  else: result = "u32"

# ---- Formulas
#
# Of the items `a`, `b` and `c`. An empty text means that there is no kernel for it, and the processor answers.

proc formula*(op: UnaryOp; d: DType): string =
  ## An operation on one item.
  result = ""
  if d == dtFloat32:
    case op
    of uNegative: result = "-a"
    of uPositive, uConj: result = "a"
    of uAbs: result = "size(a)"
    of uSign: result = "c_sign(a)"
    of uFloor: result = "c_floor(a)"
    of uCeil: result = "c_ceil(a)"
    of uTrunc: result = "trunc(a)"
    of uRound: result = "round(a)"
    of uSqrt: result = "c_sqrt(a)"
    of uReciprocal: result = "c_divide(1.0, a)"
    of uExp: result = "c_exp(a)"
    of uExpm1: result = "c_expm1(a)"
    of uLog: result = "c_log(a)"
    of uLog1p: result = "c_log1p(a)"
    of uLog2: result = "c_log2(a)"
    of uLog10: result = "c_log10(a)"
    of uSin: result = "c_sin(a)"
    of uCos: result = "c_cos(a)"
    of uTan: result = "c_tan(a)"
    of uAsin: result = "c_asin(a)"
    of uAcos: result = "c_acos(a)"
    of uAtan: result = "c_atan(a)"
    of uSinh: result = "c_sinh(a)"
    of uCosh: result = "c_cosh(a)"
    of uTanh: result = "c_tanh(a)"
    of uAsinh: result = "c_asinh(a)"
    of uAcosh: result = "c_acosh(a)"
    of uAtanh: result = "c_atanh(a)"
    of uIsnan: result = "u32(is_nan(a))"
    of uIsinf: result = "u32(is_inf(a))"
    of uIsfinite: result = "u32(size_bits(a) < 0x7f800000u)"
    of uSignbit: result = "u32(has_minus(a))"
    else: discard
  else:
    case op
    of uPositive, uRound, uFloor, uCeil, uTrunc: result = "a"
    of uIsnan, uIsinf: result = "0u * u32(a)"
    of uIsfinite: result = "1u + 0u * u32(a)"
    of uNegative: result = (if d == dtInt32: "0 - a" else: "0u - a")
    of uAbs: result = (if d == dtInt32: "select(a, 0 - a, a < 0)" else: "a")
    of uSign: result = (if d == dtInt32: "sign(a)" else: "min(a, 1u)")
    of uBitwiseInvert: result = (if d == dtBool: "1u - a" else: "~a")
    of uLogicalNot: result = "1u - a"
    else: discard

proc formula*(op: BinaryOp; d: DType): string =
  ## An operation on two items.
  result = ""
  let i = d == dtInt32
  if d == dtFloat32:
    case op
    of bAdd: result = "a + b"
    of bSubtract: result = "a - b"
    of bMultiply: result = "a * b"
    of bDivide: result = "c_divide(a, b)"
    of bFloorDivide: result = "c_floor_divide(a, b)"
    of bRemainder: result = "c_remainder(a, b)"
    of bPow: result = "c_pow(a, b)"
    of bAtan2: result = "c_atan2(a, b)"
    of bHypot: result = "c_hypot(a, b)"
    of bLogaddexp: result = "c_logaddexp(a, b)"
    of bCopysign: result = "c_copysign(a, b)"
    of bNextafter: result = "c_nextafter(a, b)"
    of bMaximum: result = "c_maximum(a, b)"
    of bMinimum: result = "c_minimum(a, b)"
    of bEqual: result = "u32(c_equal(a, b))"
    of bLess: result = "u32(c_less(a, b))"
    of bLessEqual: result = "u32(c_less_equal(a, b))"
    else: discard
  else:
    case op
    of bAdd: result = "a + b"
    of bSubtract: result = "a - b"
    of bMultiply: result = "a * b"
    of bFloorDivide: result = (if i: "i_floor_divide(a, b)" else: "u_floor_divide(a, b)")
    of bRemainder: result = (if i: "i_remainder(a, b)" else: "u_remainder(a, b)")
    of bPow: result = (if i: "" else: "u_pow(a, b)")           # a negative power fails, and a kernel cannot
    of bMaximum: result = "max(a, b)"
    of bMinimum: result = "min(a, b)"
    of bEqual: result = "u32(a == b)"
    of bLess: result = "u32(a < b)"
    of bLessEqual: result = "u32(a <= b)"
    of bLogicalAnd, bBitwiseAnd: result = "a & b"
    of bLogicalOr, bBitwiseOr: result = "a | b"
    of bLogicalXor, bBitwiseXor: result = "a ^ b"
    of bBitwiseLeftShift: result = (if i: "i_left(a, b)" else: "u_left(a, b)")
    of bBitwiseRightShift: result = (if i: "i_right(a, b)" else: "u_right(a, b)")
    else: discard

proc castFormula*(source, to: DType): string =
  ## An item in another dtype.
  if to == dtBool: result = (if source == dtFloat32: "u32(!is_zero(a))" elif source == dtInt32: "u32(a != 0)" else: "min(a, 1u)")
  elif source == dtFloat32: result = (if to == dtInt32: "to_i32(a)" else: "to_u32(a)")
  else: result = typeName(to) & "(a)"

# ---- What a kernel needs of careful.nim

proc isInName(c: char): bool = c in {'a' .. 'z', 'A' .. 'Z', '0' .. '9', '_'}

proc hasWord(text, word: string): bool =
  result = false
  var i = 0
  while i + word.len <= text.len:
    if text[i] == word[0] and (i == 0 or not isInName(text[i - 1])):
      var k = 1
      while k < word.len and text[i + k] == word[k]: k = k + 1
      if k == word.len and (i + k == text.len or not isInName(text[i + k])): return true
    i = i + 1

proc cut(names, bodies: var seq[string]) =
  ## `careful` in pieces: each function, record or constant, by its name.
  var at = 0
  let n = carefulText.len
  while at < n:
    var line = ""
    while at < n and carefulText[at] != '\n':
      line.add carefulText[at]
      at = at + 1
    at = at + 1
    # a line that starts with a word starts a piece, and its name is the first word after `fn`, `const`, `struct` or `var<private>`
    if line.len > 0 and line[0] in {'a' .. 'z'}:
      var k = 0
      while line[k] != ' ': k = k + 1
      var word = ""
      k = k + 1
      while isInName(line[k]):
        word.add line[k]
        k = k + 1
      names.add word
      bodies.add ""
    let isNote = line.len > 1 and line[0] == '/' and line[1] == '/'
    if names.len > 0 and not isNote: bodies[bodies.len - 1].add line & "\n"

proc needed(text: string): string =
  ## The pieces that the text uses, and the ones those use: a driver has less to read.
  var names: seq[string] = @[]
  var bodies: seq[string] = @[]
  cut(names, bodies)
  var taken = newSeq[bool](names.len)
  var left = @[text]
  while left.len > 0:
    let t = left[left.len - 1]
    left.setLen(left.len - 1)
    for i in 0 ..< names.len:
      if not taken[i] and hasWord(t, names[i]):
        taken[i] = true
        left.add bodies[i]
  result = ""
  for i in 0 ..< names.len:
    if taken[i]: result.add bodies[i]

# ---- Recipes
#
# What one kernel computes for an item: numbers read from rooms, numbers it is told, and one operation after the other on
# them. A formula of a program such as `tanh(a * b) + 0.01 * a` is a recipe of four steps.

type
  ArgKind* = enum
    akRead       ## a number read from a room
    akTold       ## a number that is the same for every item
    akStep       ## the answer of a step before this one
    akNow        ## what is in the array that the kernel writes over

  Arg* = object
    ## Where a step takes one of its numbers from.
    kind*: ArgKind
    at*: int               ## which one of that kind

  Step* = object
    ## One operation: its text is written with `a`, `b` and `c`, which stand for `args`.
    what*: int             ## the number of the operation, for the name of the kernel
    text*: string
    args*: seq[Arg]
    source*, answer*: DType

  Recipe* = object
    rooms*: seq[DType]     ## the rooms it reads
    reads*: seq[int]       ## each way to read: of which room
    told*: seq[DType]      ## the numbers that are the same for every item
    steps*: seq[Step]

proc nameOf*(r: Recipe; form: string): string =
  ## A short text that two recipes share only when they are the same kernel. It is made for every kernel that runs, and the
  ## kernel's own text only for a new one.
  result = form
  for d in r.rooms: result.add $ord(d) & ","
  result.add "|"
  for k in r.reads: result.add $k & ","
  result.add "|"
  for d in r.told: result.add $ord(d) & ","
  for s in r.steps:
    result.add ";" & $s.what & "." & $ord(s.source)
    for a in s.args: result.add "rtsn"[ord(a.kind)] & $a.at

proc word(a: Arg): string =
  case a.kind
  of akRead: result = "x" & $a.at
  of akTold: result = "k" & $a.at
  of akStep: result = "v" & $a.at
  of akNow: result = "now"

# A driver's compiler rewrites a formula as if its numbers were the numbers of mathematics: a product and a sum become one
# operation, `0 - x` becomes `-x`, `x - x` becomes 0. Between two kernels it cannot, and inside one it must not either, or the
# last bit of an answer depends on which operations were joined. So a float goes from one step to the next through `kept`,
# which changes none of its bits, by a 0 that the compiler does not know is one.
const keptText = "fn kept(x: f32) -> f32 { return bitcast<f32>(bitcast<u32>(x) ^ u32(told[6])); }\n"

proc written(s: Step): string =
  ## The text of the step, with the numbers it works on in place of `a`, `b` and `c`.
  result = ""
  var words: seq[string] = @[]
  for k in 0 ..< s.args.len:
    var again = false
    for j in 0 ..< k:
      if s.args[j].kind == s.args[k].kind and s.args[j].at == s.args[k].at: again = true
    words.add(if again and s.source == dtFloat32: "kept(" & word(s.args[k]) & ")" else: word(s.args[k]))
  let t = s.text
  for i in 0 ..< t.len:
    let which = ord(t[i]) - ord('a')
    let alone = (i == 0 or not isInName(t[i - 1])) and (i + 1 == t.len or not isInName(t[i + 1]))
    if alone and which >= 0 and which < s.args.len: result.add words[which]
    else: result.add t[i]

# ---- What the kernels are told
#
# 0 the items, 1 the workers in a row of groups, 2 the items along the axis that a fold walks, 3 the axes, 4 the runs of a fold for
# each item of the answer, 5 whether to add in NumPy's order for numbers that lie together, 6 always 0, 8 to 15 the lengths of the
# axes. From 16 on ten for each way to read, and the last ten for the answer: where it starts, one step (along the
# only axis when there is one, and along the axis that goes in a fold), and eight strides. Then the numbers of the formula.

const
  waysAt* = 16           ## where the ways to read start in what a kernel is told
  wayLen* = 10           ## how many numbers one takes

proc binding(at: int; name, access, dtype: string): string =
  "@group(0) @binding(" & $at & ") var<storage, " & access & "> " & name & ": array<" & dtype & ">;\n"

proc toldAt(way, k: int): string = "told[" & $(waysAt + wayLen * way + k) & "]"

const start = "@compute @workgroup_size(64)\nfn main(@builtin(global_invocation_id) id: vec3u) {\n" &
              "  let i = i32(id.x) + i32(id.y) * told[1];\n  if (i >= told[0]) { return; }\n"

proc bindings(r: Recipe; answer: DType): string =
  result = ""
  for k in 0 ..< r.rooms.len: result.add binding(k, "r" & $k, "read", typeName(r.rooms[k]))
  result.add binding(r.rooms.len, "zs", "read_write", typeName(answer))
  result.add binding(r.rooms.len + 1, "told", "read", "i32")
  result.add keptText

proc sameForAll(r: Recipe): string =
  ## The numbers that every item shares, by name.
  result = ""
  let first = waysAt + wayLen * (r.reads.len + 1)
  for k in 0 ..< r.told.len:
    let bits = "told[" & $(first + k) & "]"
    result.add "  let k" & $k & " = " & (if r.told[k] == dtInt32: bits else: "bitcast<" & typeName(r.told[k]) & ">(" & bits & ")") & ";\n"

proc stepsOf(r: Recipe; more: bool): string =
  ## The steps, one after the other. `more`: something else is done with the last one.
  result = ""
  for k in 0 ..< r.steps.len:
    let s = written(r.steps[k])
    let isLast = k == r.steps.len - 1 and not more
    result.add "  let v" & $k & " = " & (if r.steps[k].answer == dtFloat32 and not isLast: "kept(" & s & ")" else: s) & ";\n"

proc itemKernel*(r: Recipe; answer: DType; flat, over: bool): string =
  ## The recipe for every item: its last step is the answer. `flat`: each array is read with one step. `over`: the recipe
  ## also uses the number it writes over.
  let ways = r.reads.len + 1
  var body = start
  if flat:
    for w in 0 ..< ways: body.add "  let p" & $w & " = " & toldAt(w, 0) & " + i * " & toldAt(w, 1) & ";\n"
  else:
    for w in 0 ..< ways: body.add "  var p" & $w & " = " & toldAt(w, 0) & ";\n"
    body.add "  var left = u32(i);\n  for (var d = told[3] - 1; d >= 0; d--) {\n" &
             "    let n = u32(told[8 + d]); let at = i32(left % n); left = left / n;\n"
    for w in 0 ..< ways: body.add "    p" & $w & " += at * told[" & $(waysAt + wayLen * w + 2) & " + d];\n"
    body.add "  }\n"
  for w in 0 ..< r.reads.len: body.add "  let x" & $w & " = r" & $r.reads[w] & "[p" & $w & "];\n"
  if over: body.add "  let now = zs[p" & $(ways - 1) & "];\n"
  let steps = stepsOf(r, false)
  body.add sameForAll(r) & steps & "  zs[p" & $(ways - 1) & "] = v" & $(r.steps.len - 1) & ";\n}\n"
  result = bindings(r, answer) & needed(steps) & body

# ---- Folds
#
# Worker i folds the items from run * foldLen on of the answer's item o, where i is o * runs + run.

proc foldFormula(op: ReduceOp; d: DType): string =
  case op
  of rSum: result = "s + x"
  of rProd: result = "s * x"
  of rMax: result = (if d == dtFloat32: "c_maximum(s, x)" else: "max(s, x)")
  of rMin: result = (if d == dtFloat32: "c_minimum(s, x)" else: "min(s, x)")
  of rAny: result = "s | x"
  of rAll: result = "s & x"
  of rArgmax, rArgmin: result = ""

proc foldKernel*(op: ReduceOp; r: Recipe; last: Arg; d, answer: DType): string =
  ## Up to `foldLen` items become one. An item is what `last` names in the recipe, a number of dtype `d`: one that is
  ## read, when what is folded is an array, or the last step of a formula.
  let f = foldFormula(op, d)
  # a truth is folded as a 1 or a 0, and everything else as it is
  let asTruth = op == rAny or op == rAll
  let one = Step(what: 0, text: (if asTruth: castFormula(d, dtBool) elif d == answer: "a" else: typeName(answer) & "(a)"),
                 args: @[last], source: d, answer: answer)
  let t = typeName(answer)
  let isFloatSum = op == rSum and d == dtFloat32
  let steps = stepsOf(r, true)
  var body = ""
  for w in 0 ..< r.reads.len: body.add "var<private> p" & $w & ": i32;\n"
  body.add "fn item(j: i32) -> " & t & " {\n"
  for w in 0 ..< r.reads.len: body.add "  let x" & $w & " = r" & $r.reads[w] & "[p" & $w & " + j * " & toldAt(w, 1) & "];\n"
  body.add sameForAll(r) & steps & "  return " & written(one) & ";\n}\n" & start &
    "  let run = i % told[4]; var left = u32(i / told[4]);\n"
  for w in 0 ..< r.reads.len: body.add "  p" & $w & " = " & toldAt(w, 0) & " + run * " & $foldLen & " * " & toldAt(w, 1) & ";\n"
  body.add "  for (var d = told[3] - 1; d >= 0; d--) {\n    let n = u32(told[8 + d]); let at = i32(left % n); left = left / n;\n"
  for w in 0 ..< r.reads.len: body.add "    p" & $w & " += at * told[" & $(waysAt + wayLen * w + 2) & " + d];\n"
  body.add "  }\n  let n = min(told[2] - run * " & $foldLen & ", " & $foldLen & ");\n"
  if isFloatSum:
    # NumPy adds a block of numbers in eight rows, and then the rows two by two: more exact than one after the other
    body.add "  if (told[5] == 1 && n >= 8) {\n" &
      "    var p = vec4f(item(0), item(1), item(2), item(3));\n" &
      "    var q = vec4f(item(4), item(5), item(6), item(7));\n" &
      "    var j = 8;\n    for (; j + 8 <= n; j += 8) {\n" &
      "      p += vec4f(item(j), item(j + 1), item(j + 2), item(j + 3));\n" &
      "      q += vec4f(item(j + 4), item(j + 5), item(j + 6), item(j + 7));\n    }\n" &
      "    var s = ((p.x + p.y) + (p.z + p.w)) + ((q.x + q.y) + (q.z + q.w));\n" &
      "    for (; j < n; j++) { s += item(j); }\n    zs[i] = no_minus_zero(s);\n    return;\n  }\n"
  body.add "  var s = item(0);\n  for (var j = 1; j < n; j++) { let x = item(j); s = " & f & "; }\n  zs[i] = " &
           (if isFloatSum: "no_minus_zero(s)" else: "s") & ";\n}\n"
  result = bindings(r, answer) &
           needed(f & " " & written(one) & (if isFloatSum: " no_minus_zero " else: " ") & steps) & body

# ---- The matrix product
#
# Told: 0 and 1 as above, 2 the items along the axis that goes, 3 the axes of the answer, 4 and 5 where the two sides start, 6 and
# 7 their steps along the axis that goes, 8 to 15 the lengths of the answer's axes, from 16 on the strides of the left side
# along them, from 24 on those of the right.

proc productKernel*(d: DType): string =
  ## An item of a product: a row times a column, its products added from the first to the last.
  let t = typeName(d)
  result = binding(0, "xs", "read", t) & binding(1, "ys", "read", t) & binding(2, "zs", "read_write", t) &
    binding(3, "told", "read", "i32") & start &
    "  var ia = told[4]; var ib = told[5]; var left = u32(i);\n  for (var d = told[3] - 1; d >= 0; d--) {\n" &
    "    let n = u32(told[8 + d]); let at = i32(left % n); left = left / n;\n" &
    "    ia += at * told[16 + d]; ib += at * told[24 + d];\n  }\n" &
    "  var s = " & t & "(0);\n  for (var j = 0; j < told[2]; j++) { s += xs[ia] * ys[ib]; ia += told[6]; ib += told[7]; }\n" &
    "  zs[i] = s;\n}\n"

# The same product in blocks. The plain kernel reads a row and a column for each item, so each number is fetched from far away once for
# every item it is needed for. A worker that makes four rows by four columns fetches a number once for four items, and adds the
# products of each item in the same order.
#
# Told: 0 to 2 the rows and the columns of an answer and the items along the axis that goes, 3 the axes of the stack, 4 and 5 where the
# two sides start, 6 and 7 their steps along the axis that goes, 8 the left side's from row to row, 9 the right side's from column to
# column, 10 how many blocks one answer is high, 11 how many answers, 12 how many groups are asked for in a row, 13 how many groups
# an answer is wide, 14 how many blocks a group is wide, and from 16, 24 and 32 on the lengths of the stack and the strides of the two sides along it.

const blockLen* = 40     ## how many whole numbers the kernel of a block is told

proc blockKernel*(d: DType; high, wide: int): string =
  ## A block of `high` rows by `wide` columns, each of them 1 or 4.
  let t = typeName(d)
  let row = (if wide == 4: "vec4<" & t & ">" else: t)       # a row of the block
  # a row of the right side, as wide as the block
  let right = (if wide == 4: row & "(ys[ib], ys[ib + sb], ys[ib + 2 * sb], ys[ib + 3 * sb])" else: "ys[ib]")
  result = binding(0, "xs", "read", t) & binding(1, "ys", "read", t) & binding(2, "zs", "read_write", t) &
    binding(3, "told", "read", "i32") &
    "@compute @workgroup_size(64)\nfn main(@builtin(workgroup_id) g: vec3u, @builtin(local_invocation_index) me: u32) {\n" &
    "  let group = i32(g.x) + i32(g.y) * told[12]; let l = i32(me); let w = told[14];\n" &
    "  let down = (group / told[13]) * (64 / w) + l / w;\n" &
    "  let row = (down % told[10]) * " & $high & "; let col = ((group % told[13]) * w + l % w) * " & $wide & ";\n" &
    "  let stack = down / told[10];\n" &
    "  if (stack >= told[11] || row >= told[0] || col >= told[1]) { return; }\n" &
    "  var ia = told[4] + row * told[8]; var ib = told[5] + col * told[9]; var left = stack;\n" &
    "  for (var d = told[3] - 1; d >= 0; d--) {\n" &
    "    let at = left % told[16 + d]; left = left / told[16 + d];\n    ia += at * told[24 + d]; ib += at * told[32 + d];\n  }\n" &
    "  let ka = told[6]; let kb = told[7]; let sb = told[9];\n"
  for i in 0 ..< high: result.add "  var s" & $i & " = " & row & "(); var a" & $i & " = ia + " & $i & " * told[8];\n"
  result.add "  var k = 0;\n  for (; k + 4 <= told[2]; k += 4) {\n"
  for j in 0 .. 3: result.add "    let y" & $j & " = " & right & "; ib += kb;\n"
  for i in 0 ..< high:
    let (a, s) = ("a" & $i, "s" & $i)
    for j in 0 .. 3: result.add "    " & s & " += xs[" & a & "] * y" & $j & "; " & a & " += ka;\n"
  result.add "  }\n  for (; k < told[2]; k++) {\n    let y = " & right & "; ib += kb;\n"
  for i in 0 ..< high: result.add "    s" & $i & " += xs[a" & $i & "] * y; a" & $i & " += ka;\n"
  result.add "  }\n  let z = (stack * told[0] + row) * told[1] + col;\n"
  for i in 0 ..< high:
    for j in 0 ..< wide:
      result.add "  if (row + " & $i & " < told[0] && col + " & $j & " < told[1]) { zs[z + " & $i & " * told[1] + " & $j & "] = s" & $i &
        (if wide == 4: "[" & $j & "]" else: "") & "; }\n"
  result.add "}\n"
