## The door of the post *nimarray for Python*, with the linear algebra that was missing then. `again.sh` puts this file in front of that post's
## door.nim, which it calls first_door.nim.
import std/json
import first_door except call
export first_door except call

proc order(p: JsonNode): float =
  if p["ord"].kind != JString: p["ord"].getFloat elif p["ord"].getStr == "inf": Inf else: -Inf

proc call*(name: string; xs: seq[Array]; p: JsonNode): Answer =
  template x: Array = xs[0]
  proc given(key: string): bool = not p{key}.isNil and p[key].kind != JNull
  let keepdims = p{"keepdims"}.getBool
  case name
  of "cholesky": @[cholesky(x, upper = p{"upper"}.getBool)]
  of "cross": @[cross(x, xs[1], p["axis"].getInt)]
  of "det": @[det(x)]
  of "diagonal": @[diagonal(x, p["offset"].getInt)]
  of "eig":
    let e = eig(x)
    @[e.eigenvalues, e.eigenvectors]
  of "eigh":
    let e = eigh(x)
    @[e.eigenvalues, e.eigenvectors]
  of "eigvals": @[eigvals(x)]
  of "eigvalsh": @[eigvalsh(x)]
  of "inv": @[inv(x)]
  of "matrix_power": @[matrixPower(x, p["n"].getInt)]
  of "matrix_rank": @[if given("rtol"): matrixRank(x, p["rtol"].getFloat) else: matrixRank(x)]
  of "outer": @[outer(x, xs[1])]
  of "pinv": @[if given("rtol"): pinv(x, p["rtol"].getFloat) else: pinv(x)]
  of "qr":
    let f = qr(x, p["mode"].getStr)
    @[f.Q, f.R]
  of "slogdet":
    let d = slogdet(x)
    @[d.sign, d.logabsdet]
  of "solve": @[solve(x, xs[1])]
  of "svd":
    let f = svd(x, fullMatrices = p["full_matrices"].getBool)
    @[f.U, f.S, f.Vh]
  of "svdvals": @[svdvals(x)]
  of "trace": @[trace(x, p["offset"].getInt)]
  of "vector_norm":
    if given("axis"):
      var axes: seq[int] = @[]
      if p["axis"].kind == JInt: axes.add p["axis"].getInt
      else: (for a in p["axis"]: axes.add a.getInt)
      @[vectorNorm(x, axes, ord = order(p), keepdims = keepdims)]
    else: @[vectorNorm(x, ord = order(p), keepdims = keepdims)]
  of "matrix_norm":
    if p["ord"].kind == JString and p["ord"].getStr in ["fro", "nuc"]: @[matrixNorm(x, p["ord"].getStr, keepdims = keepdims)]
    else: @[matrixNorm(x, order(p), keepdims = keepdims)]
  else: first_door.call(name, xs, p)
