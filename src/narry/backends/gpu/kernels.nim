## Internal: the kernels of the GPU backend, as text in WGSL. A kernel is a small program that a crowd of workers runs at once, each
## knowing only its number (`id`), and here a worker's number is the place of an item in reading order.
##
## There are four shapes of kernel, and everything the backend computes is one of them with a formula put in:
##
## - `itemKernel`: an item of the answer from an item of each of one, two or three arrays;
## - `foldKernel`: up to `foldLen` items along an axis become one (a sum, the largest);
## - `productKernel`: an item of a matrix product;
## - `fillKernel`: one number everywhere.
##
## What a kernel is told (how many items there are, shapes, strides, offsets) comes in one row of `toldLen` whole numbers, so
## a kernel is compiled once for each formula, and not for each shape.
import ../../dtypes, ../../ops
import careful

const
  toldLen* = 48          ## how many whole numbers a kernel is told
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

# ---- Item by item
#
# What the kernel is told: 0 the items, 1 the workers in a row of groups, 3 the axes, 4 to 7 where a, b, c and the
# answer start, and then either 8 to 11 how far each steps (`flat`), or 8 to 15 the lengths of the axes and from 16 on
# the strides of a, of b, of c and of the answer, eight each.

const letters = "abcz"

proc binding(at: int; name, access, dtype: string): string =
  "@group(0) @binding(" & $at & ") var<storage, " & access & "> " & name & ": array<" & dtype & ">;\n"

proc place(slot: int): string = "i" & letters[slot]
  ## The name of the place of an array's item.

const start = "@compute @workgroup_size(64)\nfn main(@builtin(global_invocation_id) id: vec3u) {\n" &
              "  let i = i32(id.x) + i32(id.y) * told[1];\n  if (i >= told[0]) { return; }\n"

proc itemKernel*(formula: string; given: openArray[DType]; answer: DType; flat, over: bool): string =
  ## The formula for every item. `flat`: each array is read with one step. `over`: the item that is there is `a`, and what is
  ## given is `b` and `c`.
  let first = (if over: 1 else: 0)
  result = ""
  for k in 0 ..< given.len: result.add binding(k, "all_" & letters[k + first], "read", typeName(given[k]))
  result.add binding(given.len, "zs", "read_write", typeName(answer))
  result.add binding(given.len + 1, "told", "read", "i32")
  var body = start
  if flat:
    for k in 0 .. given.len:
      let slot = (if k == given.len: 3 else: k + first)
      body.add "  let " & place(slot) & " = told[" & $(4 + slot) & "] + i * told[" & $(8 + slot) & "];\n"
  else:
    for k in 0 .. given.len:
      let slot = (if k == given.len: 3 else: k + first)
      body.add "  var " & place(slot) & " = told[" & $(4 + slot) & "];\n"
    body.add "  var left = u32(i);\n  for (var d = told[3] - 1; d >= 0; d--) {\n" &
             "    let n = u32(told[8 + d]); let at = i32(left % n); left = left / n;\n"
    for k in 0 .. given.len:
      let slot = (if k == given.len: 3 else: k + first)
      body.add "    " & place(slot) & " += at * told[" & $(16 + 8 * slot) & " + d];\n"
    body.add "  }\n"
  if over: body.add "  let a = zs[iz];\n"
  for k in 0 ..< given.len:
    let letter = "" & letters[k + first]
    body.add "  let " & letter & " = all_" & letter & "[i" & letter & "];\n"
  body.add "  zs[iz] = " & formula & ";\n}\n"
  result.add needed(formula)
  result.add body

proc fillKernel*(): string =
  ## One number everywhere: its 32 bits are what 2 says, whatever the dtype.
  result = binding(0, "zs", "read_write", "i32") & binding(1, "told", "read", "i32") & start & "  zs[i] = told[2];\n}\n"

# ---- Folds
#
# Worker i folds the items from r * foldLen on of the answer's item o, where i is o * runs + r. Told: 0 and 1 as above, 2 the
# items along the axis, 3 the axes that stay, 4 where the array starts, 5 the step along the axis, 6 the runs for each item of the
# answer, 7 whether to add in NumPy's order for numbers that lie together, 8 to 15 the axes that stay and 16 to 23 their strides.

proc foldFormula(op: ReduceOp; d: DType): string =
  case op
  of rSum: result = "s + x"
  of rProd: result = "s * x"
  of rMax: result = (if d == dtFloat32: "c_maximum(s, x)" else: "max(s, x)")
  of rMin: result = (if d == dtFloat32: "c_minimum(s, x)" else: "min(s, x)")
  of rAny: result = "s | x"
  of rAll: result = "s & x"
  of rArgmax, rArgmin: result = ""

proc foldKernel*(op: ReduceOp; d, answer: DType): string =
  ## Up to `foldLen` items become one.
  let f = foldFormula(op, d)
  # a truth is folded as a 1 or a 0, and everything else as it is
  let asTruth = op == rAny or op == rAll
  let item = (if asTruth: castFormula(d, dtBool) elif d == answer: "a" else: typeName(answer) & "(a)")
  let t = typeName(answer)
  let isFloatSum = op == rSum and d == dtFloat32
  var body = "fn item(at: i32) -> " & t & " { let a = xs[at]; return " & item & "; }\n" & start &
    "  let r = i % told[6]; var left = u32(i / told[6]); var at = told[4];\n" &
    "  for (var d = told[3] - 1; d >= 0; d--) {\n" &
    "    let n = u32(told[8 + d]); at += i32(left % n) * told[16 + d]; left = left / n;\n  }\n" &
    "  let n = min(told[2] - r * " & $foldLen & ", " & $foldLen & "); let step = told[5];\n" &
    "  at += r * " & $foldLen & " * step;\n"
  if isFloatSum:
    # NumPy adds a block of numbers in eight rows, and then the rows two by two: more exact than one after the other
    body.add "  if (told[7] == 1 && n >= 8) {\n" &
      "    var p = vec4f(item(at), item(at + step), item(at + 2 * step), item(at + 3 * step));\n" &
      "    var q = vec4f(item(at + 4 * step), item(at + 5 * step), item(at + 6 * step), item(at + 7 * step));\n" &
      "    var j = 8;\n    for (; j + 8 <= n; j += 8) {\n      let k = at + j * step;\n" &
      "      p += vec4f(item(k), item(k + step), item(k + 2 * step), item(k + 3 * step));\n" &
      "      q += vec4f(item(k + 4 * step), item(k + 5 * step), item(k + 6 * step), item(k + 7 * step));\n    }\n" &
      "    var s = ((p.x + p.y) + (p.z + p.w)) + ((q.x + q.y) + (q.z + q.w));\n" &
      "    for (; j < n; j++) { s += item(at + j * step); }\n    zs[i] = no_minus_zero(s);\n    return;\n  }\n"
  body.add "  var s = item(at);\n  for (var j = 1; j < n; j++) { let x = item(at + j * step); s = " & f & "; }\n  zs[i] = " &
           (if isFloatSum: "no_minus_zero(s)" else: "s") & ";\n}\n"
  result = binding(0, "xs", "read", typeName(d)) & binding(1, "zs", "read_write", t) & binding(2, "told", "read", "i32") &
           needed(f & " " & item & (if isFloatSum: " no_minus_zero" else: "")) & body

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
