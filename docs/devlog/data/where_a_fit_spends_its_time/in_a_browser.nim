## What this step added to src/nimarray/plain.nim, for `float64` in JavaScript, as it was that day. (The post Short rows gave every dtype the same.)
template plain*(op: static BinaryOp; a, b: float64): float64 =
  when op == bAdd: a + b
  elif op == bSubtract: a - b
  elif op == bMultiply: a * b
  elif op == bDivide: a / b
  else:
    let x = a
    let y = b
    when op == bMaximum: (if x > y or x != x: x else: y)
    else: (if x < y or x != x: x else: y)
