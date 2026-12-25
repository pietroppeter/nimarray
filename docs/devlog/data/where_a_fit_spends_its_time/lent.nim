## Two requests of the CPU backend answered by somebody else's code, or by other code of ours, chosen when the program runs:
## the matrix product and `exp` of float64. watch.nim asks here when it is built with -d:lent. It is a measurement, not a
## proposal: it opens the CPU backend's private fields, so that nothing is copied on the way (on JavaScript, WebAssembly has a
## memory of its own and the numbers must be copied: that is part of what is measured).
import std/[importutils, os]
import nimarray/[dtypes, ops, shapes, values]
import nimarray/backends/cpu {.all.}
privateAccess(CpuArray)
privateAccess(Buffer)

type
  Product* = enum ownProduct, openblas, arraymancer, wasmProduct
  Exp* = enum ownExp, plainNimExp, libmvec, wasmExp

var product* = ownProduct
var exponential* = ownExp

proc inOnePiece(a: CpuArray): bool =
  ## Whether the numbers follow each other, in reading order.
  a.dt == dtFloat64 and a.strides == rowStrides(a.shape)

when not defined(js):
  import std/[dynlib, math]
  type Row = ptr UncheckedArray[float64]

  # ---- OpenBLAS: the file that comes inside NumPy's wheel, so the same product NumPy uses
  type Dgemm = proc(order, transA, transB: cint; n, m, k: int64; alpha: float64; a: Row; lda: int64; b: Row; ldb: int64;
                    beta: float64; c: Row; ldc: int64) {.cdecl.}
  var dgemm: Dgemm
  proc openOpenblas*() =
    let lib = loadLib(getEnv("OPENBLAS_FILE"))
    doAssert lib != nil, "OPENBLAS_FILE must name NumPy's libscipy_openblas64_"
    dgemm = cast[Dgemm](lib.symAddr("scipy_cblas_dgemm64_"))
    doAssert dgemm != nil

  # ---- Arraymancer's product, in Nim, which picks the instructions of the processor
  when defined(mancer):
    import arraymancer/laser/tensor/datatypes
    import arraymancer/laser/primitives/matrix_multiplication/gemm

  proc lentProduct*(a, b: CpuArray): CpuArray =
    if product == ownProduct or a.dt != dtFloat64 or a.shape.len != 2 or b.shape.len != 2: return matrixProduct(a, b)
    let (n, k, m) = (a.shape[0], a.shape[1], b.shape[1])
    let o = newBuffer(dtFloat64, n * m)
    let x = cast[Row](addr a.buf.f64[a.offset])
    let y = cast[Row](addr b.buf.f64[b.offset])
    let z = cast[Row](addr o.f64[0])
    case product
    of openblas:
      # a table read by rows (101 in C's BLAS, 111 as it is) or by columns (112 turned): one of the two steps must be 1
      proc way(s: seq[int]; shape: seq[int]): (cint, int64) =
        if s[1] == 1 or shape[1] == 1: (111.cint, int64(max(s[0], shape[1]))) else: (112.cint, int64(max(s[1], shape[0])))
      let (ta, lda) = way(a.strides, a.shape)
      let (tb, ldb) = way(b.strides, b.shape)
      doAssert (a.strides[1] == 1 or a.strides[0] == 1 or a.shape[1] == 1) and (b.strides[1] == 1 or b.strides[0] == 1 or b.shape[1] == 1)
      dgemm(101, ta, tb, n, m, k, 1.0, x, lda, y, ldb, 0.0, z, m)
    of arraymancer:
      when defined(mancer):
        gemm_strided(n, m, k, 1.0, addr x[0], a.strides[0], a.strides[1], addr y[0], b.strides[0], b.strides[1], 0.0, addr z[0], m, 1)
      else: doAssert false, "built without Arraymancer"
    else: doAssert false
    result = fresh(o, @[n, m])

  # ---- exp, in plain Nim that a C compiler can turn into vector instructions
  {.push checks: off.}
  proc expRow(x, z: Row; n: int) =
    ## e^x is 2^k * e^r, with k whole and r at most half of ln 2 away from 0; e^r is a sum of thirteen terms. Two numbers added
    ## and taken away round to a whole number without a call, and k goes in the exponent of a float by moving bits. Right to a
    ## couple of units in the last place. Outside -708 .. 709 the C library's answers: checked after, since it is rare.
    const
      shift = 6755399441055744.0                  # 1.5 * 2^52
      perLn2 = 1.4426950408889634
      ln2high = 6.93147180369123816490e-01
      ln2low = 1.90821492927058770002e-10
    for i in 0 ..< n:
      let t = x[i] * perLn2 + shift
      let k = t - shift
      let r = (x[i] - k * ln2high) - k * ln2low
      var p = 1.0 / 6227020800.0
      p = p * r + 1.0 / 479001600.0
      p = p * r + 1.0 / 39916800.0
      p = p * r + 1.0 / 3628800.0
      p = p * r + 1.0 / 362880.0
      p = p * r + 1.0 / 40320.0
      p = p * r + 1.0 / 5040.0
      p = p * r + 1.0 / 720.0
      p = p * r + 1.0 / 120.0
      p = p * r + 1.0 / 24.0
      p = p * r + 1.0 / 6.0
      p = p * r + 0.5
      p = p * r + 1.0
      p = p * r + 1.0
      let power = cast[float64]((cast[uint64](t) + 1023'u64) shl 52)
      z[i] = p * power
    for i in 0 ..< n:
      if not (x[i] > -708.0 and x[i] < 709.0): z[i] = exp(x[i])
  {.pop.}

  # ---- exp of glibc's vector library, four numbers a call. The C is here because Nim has no type for four floats
  {.emit: """
#include <immintrin.h>
extern __m256d _ZGVdN4v_exp(__m256d);
extern double exp(double);
__attribute__((target("avx2"))) static void expByFour(const double* x, double* z, long long n) {
  long long i = 0;
  for (; i + 4 <= n; i += 4) _mm256_storeu_pd(z + i, _ZGVdN4v_exp(_mm256_loadu_pd(x + i)));
  for (; i < n; i++) z[i] = exp(x[i]);
}
""".}
  {.passL: "-lmvec -lm".}
  proc expByFour(x, z: Row; n: int64) {.importc, nodecl.}

  proc lentUnary*(op: UnaryOp; a: CpuArray): CpuArray =
    if op != uExp or exponential == ownExp or not inOnePiece(a) or size(a.shape) == 0: return unary(op, a)
    let n = size(a.shape)
    let o = newBuffer(dtFloat64, n)
    let x = cast[Row](addr a.buf.f64[a.offset])
    let z = cast[Row](addr o.f64[0])
    if exponential == libmvec: expByFour(x, z, n) else: expRow(x, z, n)
    result = fresh(o, a.shape)

else:
  # ---- WebAssembly: kernels.c, compiled by clang to a file of about a kilobyte, which has its own memory
  {.emit: """
const lentWasm = new WebAssembly.Instance(new WebAssembly.Module(require('fs').readFileSync(process.env.KERNELS_WASM))).exports;
let lentF64 = null;
function lentRoom(n) {
  const base = lentWasm.__heap_base.value;
  const need = base + 8 * n - lentWasm.memory.buffer.byteLength;
  if (need > 0) lentWasm.memory.grow(Math.ceil(need / 65536));
  if (lentF64 === null || lentF64.buffer !== lentWasm.memory.buffer) lentF64 = new Float64Array(lentWasm.memory.buffer);
  return base / 8;
}
function lentGemm(n, k, m, x, xo, xr, xc, y, yo, yr, yc) {
  const a = lentRoom(n * k + k * m + n * m), b = a + n * k, c = b + k * m, f = lentF64;
  for (let r = 0, t = a; r < n; r++) for (let j = 0, i = xo + r * xr; j < k; j++, i += xc) f[t++] = x[i];
  for (let r = 0, t = b; r < k; r++) for (let j = 0, i = yo + r * yr; j < m; j++, i += yc) f[t++] = y[i];
  lentWasm.product(n, k, m, 8 * a, 8 * b, 8 * c);
  const z = new Array(n * m);
  for (let i = 0; i < n * m; i++) z[i] = f[c + i];
  return z;
}
function lentExp(n, x, xo) {
  const a = lentRoom(n), f = lentF64;
  for (let i = 0; i < n; i++) f[a + i] = x[xo + i];
  lentWasm.exps(8 * a, n);
  const z = new Array(n);
  for (let i = 0; i < n; i++) z[i] = f[a + i];
  return z;
}
""".}
  proc jsGemm(n, k, m: int; x: seq[float64]; xo, xr, xc: int; y: seq[float64]; yo, yr, yc: int): seq[float64] {.
    importjs: "lentGemm(#, #, #, #, #, #, #, #, #, #, #)".}
  proc jsExp(n: int; x: seq[float64]; xo: int): seq[float64] {.importjs: "lentExp(#, #, #)".}

  proc lentProduct*(a, b: CpuArray): CpuArray =
    if product == ownProduct or a.dt != dtFloat64 or a.shape.len != 2 or b.shape.len != 2: return matrixProduct(a, b)
    let (n, k, m) = (a.shape[0], a.shape[1], b.shape[1])
    let o = newBuffer(dtFloat64, 0)
    o.f64 = jsGemm(n, k, m, a.buf.f64, a.offset, a.strides[0], a.strides[1], b.buf.f64, b.offset, b.strides[0], b.strides[1])
    result = fresh(o, @[n, m])

  proc lentUnary*(op: UnaryOp; a: CpuArray): CpuArray =
    if op != uExp or exponential == ownExp or not inOnePiece(a): return unary(op, a)
    let o = newBuffer(dtFloat64, 0)
    o.f64 = jsExp(size(a.shape), a.buf.f64, a.offset)
    result = fresh(o, a.shape)
