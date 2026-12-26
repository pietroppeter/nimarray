# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
"""What bench.nim times, in NumPy: the same names, the same numbers (`RandomState(1)`), the same lines printed. The
way each is written is the one a user of NumPy would type. `python bench.py SIZE GROUP [ROUNDS]`."""
import sys
import time

import numpy as np

ROUND_NS = 10_000_000
SIZE, GROUP = int(sys.argv[1]), sys.argv[2]
ROUNDS = int(sys.argv[3]) if len(sys.argv) > 3 else 5


def total(x):
    x = np.asarray(x)
    return float(np.sum((np.abs(x) if np.iscomplexobj(x) else x).astype(np.float64)))


def clock(items, f):
    batch = 1 if items >= 10_000 else 10_000 // items
    fastest = float("inf")
    for _ in range(ROUNDS):
        runs, elapsed, start = 0, 0, time.perf_counter_ns()
        while elapsed < ROUND_NS:
            for _ in range(batch):
                f()
            runs += batch
            elapsed = time.perf_counter_ns() - start
        fastest = min(fastest, elapsed / runs)
    return fastest / items


def put(cases, items, unchecked=()):
    for name, f in cases.items():
        each = clock(items, f)
        print(GROUP, name, SIZE, each, "-" if name in unchecked else repr(total(f())), sep=" | ")


def elementwise(n):
    rng = np.random.RandomState(1)
    a, b = rng.uniform(0.5, 2.0, n), rng.uniform(0.5, 2.0, n)
    s, u = rng.uniform(-2.0, 2.0, n), rng.uniform(-0.9, 0.9, n)
    c = a + 1.0
    put({
        "a + b": lambda: a + b,
        "a + 1.0": lambda: a + 1.0,
        "a - b": lambda: a - b,
        "a * b": lambda: a * b,
        "a / b": lambda: a / b,
        "a // b": lambda: a // b,
        "a % b": lambda: a % b,
        "a ^ b": lambda: a**b,
        "-a": lambda: -a,
        "positive(a)": lambda: np.positive(a),
        "abs(s)": lambda: np.abs(s),
        "sign(s)": lambda: np.sign(s),
        "square(a)": lambda: np.square(a),
        "sqrt(a)": lambda: np.sqrt(a),
        "reciprocal(a)": lambda: np.reciprocal(a),
        "exp(s)": lambda: np.exp(s),
        "expm1(s)": lambda: np.expm1(s),
        "log(a)": lambda: np.log(a),
        "log1p(a)": lambda: np.log1p(a),
        "log2(a)": lambda: np.log2(a),
        "log10(a)": lambda: np.log10(a),
        "logaddexp(a, s)": lambda: np.logaddexp(a, s),
        "sin(s)": lambda: np.sin(s),
        "cos(s)": lambda: np.cos(s),
        "tan(u)": lambda: np.tan(u),
        "asin(u)": lambda: np.asin(u),
        "acos(u)": lambda: np.acos(u),
        "atan(s)": lambda: np.atan(s),
        "atan2(s, a)": lambda: np.atan2(s, a),
        "sinh(s)": lambda: np.sinh(s),
        "cosh(s)": lambda: np.cosh(s),
        "tanh(s)": lambda: np.tanh(s),
        "asinh(s)": lambda: np.asinh(s),
        "acosh(c)": lambda: np.acosh(c),
        "atanh(u)": lambda: np.atanh(u),
        "hypot(a, b)": lambda: np.hypot(a, b),
        "copysign(a, s)": lambda: np.copysign(a, s),
        "nextafter(a, b)": lambda: np.nextafter(a, b),
        "floor(s)": lambda: np.floor(s),
        "ceil(s)": lambda: np.ceil(s),
        "trunc(s)": lambda: np.trunc(s),
        "round(s)": lambda: np.round(s),
        "maximum(a, b)": lambda: np.maximum(a, b),
        "minimum(a, b)": lambda: np.minimum(a, b),
        "clip(a, 0.8, 1.5)": lambda: np.clip(a, 0.8, 1.5),
    }, n)


def comparisons(n):
    rng = np.random.RandomState(1)
    a, b = rng.uniform(0.5, 2.0, n), rng.uniform(0.5, 2.0, n)
    s = rng.uniform(-2.0, 2.0, n)
    m, o = a > b, s > 0.0
    i, j = rng.randint(1, 1000, n), rng.randint(1, 10, n)
    put({
        "a == b": lambda: a == b,
        "a != b": lambda: a != b,
        "a < b": lambda: a < b,
        "a <= b": lambda: a <= b,
        "a > b": lambda: a > b,
        "a >= b": lambda: a >= b,
        "a < 1.0": lambda: a < 1.0,
        "isnan(a)": lambda: np.isnan(a),
        "isfinite(a)": lambda: np.isfinite(a),
        "isinf(a)": lambda: np.isinf(a),
        "signbit(s)": lambda: np.signbit(s),
        "logicalAnd(m, o)": lambda: np.logical_and(m, o),
        "logicalOr(m, o)": lambda: np.logical_or(m, o),
        "logicalXor(m, o)": lambda: np.logical_xor(m, o),
        "logicalNot(m)": lambda: np.logical_not(m),
        "i and j": lambda: i & j,
        "i or j": lambda: i | j,
        "i xor j": lambda: i ^ j,
        "not i": lambda: ~i,
        "i shl j": lambda: i << j,
        "i shr j": lambda: i >> j,
    }, n)


def reductions(n):
    rng = np.random.RandomState(1)
    a, near = rng.uniform(0.5, 2.0, n), rng.uniform(0.999, 1.001, n)
    m, yes, no = a > 1.0, a > 0.0, a < 0.0
    t = a.reshape(-1, 10)
    put({
        "sum(a)": lambda: np.sum(a),
        "prod(near)": lambda: np.prod(near),
        "max(a)": lambda: np.max(a),
        "min(a)": lambda: np.min(a),
        "mean(a)": lambda: np.mean(a),
        "variance(a)": lambda: np.var(a),
        "std(a)": lambda: np.std(a),
        "all(yes)": lambda: np.all(yes),
        "any(no)": lambda: np.any(no),
        "countNonzero(m)": lambda: np.count_nonzero(m),
        "argmax(a)": lambda: np.argmax(a),
        "argmin(a)": lambda: np.argmin(a),
        "cumulativeSum(a)": lambda: np.cumsum(a),
        "cumulativeProd(near)": lambda: np.cumprod(near),
        "diff(a)": lambda: np.diff(a),
        "sum(t, axis = 0)": lambda: np.sum(t, axis=0),
        "sum(t, axis = 1)": lambda: np.sum(t, axis=1),
        "mean(t, axis = 0)": lambda: np.mean(t, axis=0),
        "max(t, axis = 0)": lambda: np.max(t, axis=0),
        "max(t, axis = 1)": lambda: np.max(t, axis=1),
        "argmax(t, axis = 1)": lambda: np.argmax(t, axis=1),
        "cumulativeSum(t, axis = 0)": lambda: np.cumsum(t, axis=0),
    }, n)


def picking(n):
    rng = np.random.RandomState(1)
    a, b = rng.uniform(0.5, 2.0, n), rng.uniform(0.5, 2.0, n)
    m = rng.uniform(-1.0, 1.0, n) > 0.0
    x = rng.permutation(n)
    w = a.copy()

    def none():
        w[m] = 0.0
        return w

    def more():
        w[m] += 1.0

    put({
        "a[m]": lambda: a[m],
        "a[x]": lambda: a[x],
        "take(a, x)": lambda: np.take(a, x),
        "takeAlongAxis(a, x)": lambda: np.take_along_axis(a, x, axis=-1),
        "where(m, a, b)": lambda: np.where(m, a, b),
        "nonzero(m)": lambda: np.nonzero(m)[0],
        "w[m] = 0.0": none,
        "w[m] += 1.0": more,
    }, n, ["w[m] += 1.0"])


def sorting(n):
    rng = np.random.RandomState(1)
    a = rng.uniform(0.5, 2.0, n)
    few = rng.randint(0, 100, n).astype(np.float64)
    ordered, half = np.sort(a), a[: n // 2]
    put({
        "sort(a)": lambda: np.sort(a),
        # the standard's argsort is stable by default, and so is nimarray's
        "argsort(a)": lambda: np.argsort(a, stable=True),
        "searchsorted(ordered, a)": lambda: np.searchsorted(ordered, a),
        "uniqueValues(few)": lambda: np.unique_values(few),
        "uniqueCounts(few)": lambda: np.unique_counts(few).counts,
        "uniqueInverse(few)": lambda: np.unique_inverse(few).inverse_indices,
        "uniqueAll(few)": lambda: np.unique_all(few).counts,
        "uniqueValues(a)": lambda: np.unique_values(a),
        "isin(a, half)": lambda: np.isin(a, half),
    }, n)


def making(n):
    rng = np.random.RandomState(1)
    a, b = rng.uniform(0.5, 2.0, n), rng.uniform(0.5, 2.0, n)
    t, rows = a.reshape(-1, 10), n // 10
    put({
        "zeros(n)": lambda: np.zeros(n),
        "ones(n)": lambda: np.ones(n),
        "full(n, 7.0)": lambda: np.full(n, 7.0),
        "zerosLike(a)": lambda: np.zeros_like(a),
        "arange(n)": lambda: np.arange(n),
        "linspace(0.0, 1.0, n)": lambda: np.linspace(0.0, 1.0, n),
        "eye(rows, 10)": lambda: np.eye(rows, 10),
        "copy(a)": lambda: a.copy(),
        "tril(t)": lambda: np.tril(t),
        "triu(t)": lambda: np.triu(t),
        "concat([a, b])": lambda: np.concat([a, b]),
        "stack([a, b])": lambda: np.stack([a, b]),
        "stack([a, b], axis = 1)": lambda: np.stack([a, b], axis=1),
        "roll(a, 3)": lambda: np.roll(a, 3),
        "tile(a, 3)": lambda: np.tile(a, 3),
        "repeat(a, 3)": lambda: np.repeat(a, 3),
        "rng.randomSample(n)": lambda: rng.random_sample(n),
        "rng.standardNormal(n)": lambda: rng.standard_normal(n),
        "rng.permutation(n)": lambda: rng.permutation(n),
    }, n, ["rng.randomSample(n)", "rng.standardNormal(n)", "rng.permutation(n)"])


def dtypes(n):
    rng = np.random.RandomState(1)
    a, b = rng.uniform(0.5, 2.0, n), rng.uniform(0.5, 2.0, n)
    f, g = a.astype(np.float32), b.astype(np.float32)
    i, j = rng.randint(1, 100, n), rng.randint(1, 10, n)
    k, l = i.astype(np.int32), j.astype(np.int32)
    p, q = i.astype(np.uint8), j.astype(np.uint8)
    m, z = a > b, a + 1j * b
    put({
        "float32: f + g": lambda: f + g,
        "float32: f * g": lambda: f * g,
        "float32: f / g": lambda: f / g,
        "float32: f < g": lambda: f < g,
        "float32: sqrt(f)": lambda: np.sqrt(f),
        "float32: exp(f)": lambda: np.exp(f),
        "float32: sum(f)": lambda: np.sum(f),
        "float32: max(f)": lambda: np.max(f),
        "float32: sort(f)": lambda: np.sort(f),
        "int64: i + j": lambda: i + j,
        "int64: i * j": lambda: i * j,
        "int64: i // j": lambda: i // j,
        "int64: i % j": lambda: i % j,
        "int64: i < j": lambda: i < j,
        "int64: sum(i)": lambda: np.sum(i),
        "int64: max(i)": lambda: np.max(i),
        "int64: sort(i)": lambda: np.sort(i),
        "int32: k + l": lambda: k + l,
        "int32: sum(k)": lambda: np.sum(k),
        "uint8: p + q": lambda: p + q,
        "uint8: p < q": lambda: p < q,
        "uint8: sum(p)": lambda: np.sum(p),
        "bool: sum(m)": lambda: np.sum(m),
        "complex128: z + z": lambda: z + z,
        "complex128: z * z": lambda: z * z,
        "complex128: z / z": lambda: z / z,
        "complex128: abs(z)": lambda: np.abs(z),
        "complex128: conj(z)": lambda: np.conj(z),
        "complex128: exp(z)": lambda: np.exp(z),
        "complex128: sqrt(z)": lambda: np.sqrt(z),
        "complex128: sum(real(z) + imag(z))": lambda: np.sum(z.real + z.imag),
        "float64 to float32": lambda: a.astype(np.float32),
        "float32 to float64": lambda: f.astype(np.float64),
        "float64 to int64": lambda: a.astype(np.int64),
        "int64 to float64": lambda: i.astype(np.float64),
        "uint8 to float64": lambda: p.astype(np.float64),
        "bool to int64": lambda: m.astype(np.int64),
    }, n)


def views(n):
    rng = np.random.RandomState(1)
    a, wide = rng.uniform(0.5, 2.0, n), rng.uniform(0.5, 2.0, 2 * n)
    v, back, t = wide[::2], np.flip(a), a.reshape(-1, 10)
    row, column = t[0], t[:, 0:1]
    put({
        "v + v": lambda: v + v,
        "sum(v)": lambda: np.sum(v),
        "sqrt(v)": lambda: np.sqrt(v),
        "back + a": lambda: back + a,
        "t.T + t.T": lambda: t.T + t.T,
        # `copy` of nimarray keeps the order in memory, as np.copy does
        "copy(t.T)": lambda: np.copy(t.T),
        "sum(t.T, axis = 0)": lambda: np.sum(t.T, axis=0),
        "t - row": lambda: t - row,
        "t - column": lambda: t - column,
    }, n)


def formulas(n):
    rng = np.random.RandomState(1)
    a, b, c = (rng.uniform(0.5, 2.0, n) for _ in range(3))
    s, y = rng.uniform(-2.0, 2.0, n), np.sign(rng.uniform(-1.0, 1.0, n))
    t = rng.uniform(0.5, 2.0, n + 20).reshape(-1, 10)
    centres = rng.uniform(0.5, 2.0, 50).reshape(5, 10)
    put({
        "a + b * c": lambda: a + b * c,
        "standardise": lambda: (t - np.mean(t, axis=0)) / np.std(t, axis=0),
        "softmax": lambda: np.exp(t) / np.sum(np.exp(t), axis=1, keepdims=True),
        "logistic loss": lambda: np.sum(np.logaddexp(0.0, -y * s)) / n,
        "gaussian": lambda: np.exp(-0.5 * np.square((s - 0.1) / 0.7)) / 1.7546,
        "distances": lambda: np.sqrt(np.sum(np.square(t[:, None, :] - centres), axis=2)),
    }, n)


def product(n):
    rng = np.random.RandomState(1)
    s, r = rng.uniform(0.5, 2.0, n * n).reshape(n, n), rng.uniform(0.5, 2.0, n * n).reshape(n, n)
    x, f = rng.uniform(0.5, 2.0, n), s.astype(np.float32)
    put({
        "matmul(s, r)": lambda: s @ r,
        "matmul(s.T, r)": lambda: s.T @ r,
        "float32: matmul(f, f)": lambda: f @ f,
        "tensordot(s, r, axes = 1)": lambda: np.tensordot(s, r, axes=1),
    }, n**3)
    put({
        "matmul(s, x)": lambda: s @ x,
        "vecdot(s, r)": lambda: np.vecdot(s, r),
        "s + s.T": lambda: s + s.T,
        "outer(x, x)": lambda: np.linalg.outer(x, x),
        "vectorNorm(s)": lambda: np.linalg.vector_norm(s),
        "vectorNorm(s, axis = 1)": lambda: np.linalg.vector_norm(s, axis=1),
        "matrixNorm(s, ord = 1)": lambda: np.linalg.matrix_norm(s, ord=1),
    }, n**2)
    put({"matrixPower(s / n, 3)": lambda: np.linalg.matrix_power(s / n, 3)}, 2 * n**3)
    put({"trace(s)": lambda: np.linalg.trace(s)}, n)
    put({"cross(s[_, 0 .. 2], r[_, 0 .. 2])": lambda: np.linalg.cross(s[:, :3], r[:, :3])}, 3 * n)


def decompositions(n):
    rng = np.random.RandomState(1)
    s = rng.uniform(0.5, 2.0, n * n).reshape(n, n)
    h = s + s.T
    p = s @ s.T + np.eye(n) * n
    put({
        "qr(s)": lambda: np.abs(np.linalg.qr(s).R),
        "eigh(h)": lambda: np.linalg.eigh(h).eigenvalues,
        "eigvalsh(h)": lambda: np.linalg.eigvalsh(h),
        "svd(s)": lambda: np.linalg.svd(s).S,
        "svdvals(s)": lambda: np.linalg.svdvals(s),
        "eig(s)": lambda: np.abs(np.linalg.eig(s).eigenvalues),
        "eigvals(s)": lambda: np.abs(np.linalg.eigvals(s)),
        "pinv(s)": lambda: np.linalg.pinv(s, rtol=None),
        "solve(p, x)": lambda: np.linalg.solve(p, s[:, 0]),
        "solve(p, s)": lambda: np.linalg.solve(p, s),
        "inv(p)": lambda: np.linalg.inv(p),
        "slogdet(p)": lambda: np.linalg.slogdet(p).logabsdet,
        "det(p / n)": lambda: np.linalg.det(p / n),
        "cholesky(p)": lambda: np.linalg.cholesky(p),
        "matrixRank(s)": lambda: np.linalg.matrix_rank(s),
    }, n**3)


def transforms(n):
    rng, f = np.random.RandomState(1), np.fft
    a = rng.uniform(0.5, 2.0, n)
    z = a + 1j * rng.uniform(0.5, 2.0, n)
    t, w = a.reshape(-1, 10), z.reshape(-1, 10)
    put({
        "fft(z)": lambda: f.fft(z),
        "ifft(z)": lambda: f.ifft(z),
        "rfft(a)": lambda: f.rfft(a),
        "irfft(z, n)": lambda: f.irfft(z, n),
        "hfft(z, n)": lambda: f.hfft(z, n),
        "ihfft(a)": lambda: f.ihfft(a),
        "fft(w)": lambda: f.fft(w),
        "rfft(t)": lambda: f.rfft(t),
        "fftn(w)": lambda: f.fftn(w),
        "ifftn(w)": lambda: f.ifftn(w),
        "rfftn(t)": lambda: f.rfftn(t),
        "irfftn(w)": lambda: f.irfftn(w),
        "fftfreq(n)": lambda: np.abs(f.fftfreq(n)),
        "rfftfreq(n)": lambda: f.rfftfreq(n),
        "fftshift(a)": lambda: f.fftshift(a),
        "ifftshift(a)": lambda: f.ifftshift(a),
    }, n)


def calls(n):
    rng = np.random.RandomState(1)
    t = rng.uniform(0.5, 2.0, 12).reshape(3, 4)
    put({
        "t[1]": lambda: t[1],
        "t[1, 2]": lambda: t[1, 2],
        "t[_, 1]": lambda: t[:, 1],
        "t[0 .. 1, 1 .. 2]": lambda: t[0:2, 1:3],
        "t.T": lambda: t.T,
        "diagonal(t)": lambda: np.linalg.diagonal(t),
        "reshape(t, [4, 3])": lambda: t.reshape(4, 3),
        "flip(t)": lambda: np.flip(t),
        "expandDims(t, 0)": lambda: np.expand_dims(t, 0),
        "squeeze(t[0 .. 0], 0)": lambda: np.squeeze(t[0:1], 0),
        "moveaxis(t, 0, 1)": lambda: np.moveaxis(t, 0, 1),
        "permuteDims(t, [1, 0])": lambda: np.permute_dims(t, (1, 0)),
        "broadcastTo(t, [2, 3, 4])": lambda: np.broadcast_to(t, (2, 3, 4)),
        "broadcastArrays(t, t[1])": lambda: np.broadcast_arrays(t, t[1])[1],
        "meshgrid(t[0], t[1])": lambda: np.meshgrid(t[0], t[1])[1],
        "unstack(t)": lambda: np.unstack(t)[2],
        "item(t, [1, 2])": lambda: t.item(1, 2),
        "empty(10)": lambda: np.empty(10),
        "asarray of ten numbers": lambda: np.asarray([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]),
    }, 1, ["item(t, [1, 2])", "empty(10)"])


def curves(n):
    rng = np.random.RandomState(1)
    a, b = rng.uniform(0.5, 2.0, n), rng.uniform(0.5, 2.0, n)
    f, m, x = a.astype(np.float32), rng.uniform(-1.0, 1.0, n) > 0.0, rng.permutation(n)
    few, t = rng.randint(0, 100, n).astype(np.float64), a.reshape(-1, 10)
    put({
        "a + b": lambda: a + b,
        "exp(a)": lambda: np.exp(a),
        "sum(a)": lambda: np.sum(a),
        "float32: sum(f)": lambda: np.sum(f),
        "cumulativeSum(a)": lambda: np.cumsum(a),
        "a[m]": lambda: a[m],
        "a[x]": lambda: a[x],
        "sort(a)": lambda: np.sort(a),
        "uniqueValues(few)": lambda: np.unique_values(few),
        "softmax": lambda: np.exp(t) / np.sum(np.exp(t), axis=1, keepdims=True),
    }, n)


globals()[GROUP](SIZE)
