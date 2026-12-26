## The CPU backend, in float32, before the judge: a line for each function.
import std/strformat
import narry
import ../../../../tools/judge32

let x = numbers(4099'u32, 2000)
echo "numbers ", x.len
for op in UnaryOp:
  if op in {uBitwiseInvert, uLogicalNot, uConj, uReal, uImag, uIsnan, uIsinf, uIsfinite, uSignbit}: continue
  let got = values(unary(op, asarray(valuesOf(x, dtFloat32), bkCpu))).f
  let want = right(op, x)
  var j = newJudgement()
  for i in 0 ..< x.len: j.judge(got[i], want[i], x[i], 1.0)
  echo &"{name(op)} | {j.worst:.3f} | {j.at} | {j.total / j.judged.float:.3f} | {j.oddWrong}/{j.odd} {j.oddAt} {j.oddGot} | zeros {j.zerosWrong}/{j.zeros} | tiny {j.tinyLost}/{j.tiny}"
var a, b: seq[float]
couples(400_000, a, b)
for op in BinaryOp:
  if op in {bLogicalAnd, bLogicalOr, bLogicalXor, bBitwiseAnd, bBitwiseOr, bBitwiseXor, bBitwiseLeftShift, bBitwiseRightShift, bComplex, bEqual, bLess, bLessEqual, bNextafter}: continue
  let got = values(binary(op, asarray(valuesOf(a, dtFloat32), bkCpu), asarray(valuesOf(b, dtFloat32), bkCpu))).f
  let want = right(op, a, b)
  var j = newJudgement()
  for i in 0 ..< a.len: j.judge(got[i], want[i], a[i], b[i])
  echo &"{name(op)} | {j.worst:.3f} | {j.at} {j.atToo} | {j.total / j.judged.float:.3f} | {j.oddWrong}/{j.odd} {j.oddAt} {j.oddAtToo} {j.oddGot} | zeros {j.zerosWrong}/{j.zeros} | tiny {j.tinyLost}/{j.tiny}"
