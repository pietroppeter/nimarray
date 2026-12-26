## What is asked of a GPU: each function of the standard as the GPU has it, and as careful.wgsl writes it, on the numbers of
## tools/judge32.nim. It knows no GPU: on_a_machine.nim (through wgpu) and in_a_browser.nim run the kernels.
import std/[strformat, strutils]
import narry
import ../../../../tools/judge32

const careful* = staticRead("careful.wgsl")

proc pieces(source: string): seq[(string, string)] =
  ## The file cut at every function, record and constant: its name, and its text.
  for line in source.splitLines:
    let words = line.split({' ', '(', ':', '<', '>'})
    if words[0] in ["fn", "struct", "const", "var"]:
      result.add ((if words[0] == "var": words[2] else: words[1]), "")
    if result.len > 0 and not line.startsWith("//"): result[^1][1].add line & "\n"

proc needed*(formula: string): string =
  ## What a formula needs of careful.wgsl, and nothing else, so that a driver has less to read.
  let all = pieces(careful)
  var taken = newSeq[bool](all.len)
  var texts = @[formula]
  while texts.len > 0:
    let text = texts.pop
    var words: seq[string]
    for w in text.split(AllChars - Letters - Digits - {'_'}): words.add w
    for i, (name, body) in all:
      if not taken[i] and name in words:
        taken[i] = true
        texts.add body
  for i, (name, body) in all:
    if taken[i]: result.add body

type
  Asked* = object
    name*: string                 ## the standard's
    plain*, written*: string      ## the formula of a and b with the GPU's functions, and with ours ("" when the GPU's is enough)
    two*: bool                    ## whether it takes two numbers
    unary*: UnaryOp
    binary*: BinaryOp

proc one(op: UnaryOp; plain: string; written = ""): Asked = Asked(name: name(op), plain: plain, written: written, unary: op)
proc pair(op: BinaryOp; plain: string; written = ""): Asked = Asked(name: name(op), plain: plain, written: written, two: true, binary: op)

const asked* = [
  one(uNegative, "-a"), one(uAbs, "abs(a)", "size(a)"), one(uSign, "sign(a)", "c_sign(a)"),
  one(uFloor, "floor(a)"), one(uCeil, "ceil(a)"), one(uTrunc, "trunc(a)"), one(uRound, "round(a)"),
  one(uSqrt, "sqrt(a)", "c_sqrt(a)"), one(uReciprocal, "1.0 / a", "c_divide(1.0, a)"),
  one(uExp, "exp(a)", "c_exp(a)"), one(uExpm1, "exp(a) - 1.0", "c_expm1(a)"),
  one(uLog, "log(a)", "c_log(a)"), one(uLog1p, "log(1.0 + a)", "c_log1p(a)"), one(uLog2, "log2(a)", "c_log2(a)"), one(uLog10, "log(a) * 0.434294482", "c_log10(a)"),
  one(uSin, "sin(a)", "c_sin(a)"), one(uCos, "cos(a)", "c_cos(a)"), one(uTan, "tan(a)", "c_tan(a)"),
  one(uAsin, "asin(a)", "c_asin(a)"), one(uAcos, "acos(a)", "c_acos(a)"), one(uAtan, "atan(a)", "c_atan(a)"),
  one(uSinh, "sinh(a)", "c_sinh(a)"), one(uCosh, "cosh(a)", "c_cosh(a)"), one(uTanh, "tanh(a)", "c_tanh(a)"),
  one(uAsinh, "asinh(a)", "c_asinh(a)"), one(uAcosh, "acosh(a)", "c_acosh(a)"), one(uAtanh, "atanh(a)", "c_atanh(a)"),
  pair(bAdd, "a + b"), pair(bSubtract, "a - b"), pair(bMultiply, "a * b"), pair(bDivide, "a / b", "c_divide(a, b)"),
  pair(bFloorDivide, "floor(a / b)", "c_floor_divide(a, b)"), pair(bRemainder, "a - b * floor(a / b)", "c_remainder(a, b)"),
  pair(bPow, "pow(a, b)", "c_pow(a, b)"), pair(bAtan2, "atan2(a, b)", "c_atan2(a, b)"), pair(bHypot, "sqrt(a * a + b * b)", "c_hypot(a, b)"),
  pair(bLogaddexp, "log(exp(a) + exp(b))", "c_logaddexp(a, b)"), pair(bCopysign, "select(abs(a), -abs(a), b < 0.0)", "sign_of(a, b)"),
  pair(bNextafter, "a", "c_nextafter(a, b)"),
  pair(bMaximum, "max(a, b)", "c_maximum(a, b)"), pair(bMinimum, "min(a, b)", "c_minimum(a, b)"),
  pair(bEqual, "f32(a == b)", "f32(c_equal(a, b))"), pair(bLess, "f32(a < b)", "f32(c_less(a, b))"), pair(bLessEqual, "f32(a <= b)", "f32(c_less_equal(a, b))")]

proc kernelOf*(formula: string; two: bool): string =
  ## A kernel that computes the formula for every item.
  result = "@group(0) @binding(0) var<storage, read> xs: array<f32>;\n"
  if two: result.add "@group(0) @binding(1) var<storage, read> ys: array<f32>;\n"
  result.add &"@group(0) @binding({1 + ord(two)}) var<storage, read_write> zs: array<f32>;\n" & """
@compute @workgroup_size(64)
fn main(@builtin(global_invocation_id) id: vec3u, @builtin(num_workgroups) n: vec3u) {
  let i = id.x + id.y * n.x * 64u;
  if (i < arrayLength(&zs)) {
    let a = xs[i];
""" & (if two: "    let b = ys[i];\n" else: "") & "    zs[i] = " & formula & ";\n  }\n}\n"
  result.add needed(formula)

proc judged*[T](f: Asked; got: T; want, x, y: seq[float]): Judgement =
  mixin `[]`
  result = newJudgement()
  for i in 0 ..< x.len:
    if f.two and f.binary == bCopysign and y[i] != y[i]: continue      # the sign of what is not a number is nobody's business
    result.judge(float(got[i]), want[i], x[i], (if f.two: y[i] else: 1.0), f.two and isLoose(f.binary))

proc line*(f: Asked; which: string; j: Judgement): string =
  ## `far | function | whose | worst | worst of the everyday arguments | mean | where | odd wrong of odd, the first | zeros of the wrong sign | tiny numbers that became 0`
  let at = (if f.two: &"{j.at} {j.atToo}" else: &"{j.at}")
  let oddAt = (if j.oddWrong == 0: "" elif f.two: &"{j.oddAt} {j.oddAtToo} gives {j.oddGot}" else: &"{j.oddAt} gives {j.oddGot}")
  &"far | {f.name} | {which} | {j.worst:.2f} | {j.everyday:.2f} | {j.total / max(1, j.judged).float:.3f} | {at} | {j.oddWrong} | {j.odd} | {oddAt} | {j.zerosWrong} | {j.zeros} | {j.tinyLost} | {j.tiny}"
