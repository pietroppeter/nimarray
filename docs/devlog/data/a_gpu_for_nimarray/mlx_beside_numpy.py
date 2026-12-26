# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy", "mlx"]
# ///
"""NumPy on the processor and MLX, Apple's array library, on the GPU: the same operations on the same float32 numbers."""
import json, math, sys, time
import numpy as np, mlx.core as mx

def best(f, seconds=0.6, least=5):
    f(); b = math.inf; end = time.perf_counter() + seconds; n = 0
    while n < least or time.perf_counter() < end:
        t = time.perf_counter(); f(); b = min(b, time.perf_counter() - t); n += 1
    return b * 1e3

rng = np.random.default_rng(0)
rows = []
def case(name, items, f, *arrays):
    there = [mx.array(a) for a in arrays]; mx.eval(there)
    near = f(np, *arrays); far = np.array(f(mx, *there))
    row = dict(name=name, items=items, numpy=best(lambda: f(np, *arrays)),
               mlx=best(lambda: mx.eval(f(mx, *there))),
               mlx_with_copies=best(lambda: np.array(f(mx, *[mx.array(a) for a in arrays]))),
               apart=float(np.max(np.abs(near - far) / np.maximum(1e-6, np.abs(near)))))
    rows.append(row); print(json.dumps(row), flush=True)

for n in [10, 1000, 10_000, 100_000, 1_000_000, 10_000_000]:
    a, b = rng.random((2, n), dtype=np.float32)
    case("a + b", n, lambda m, a, b: a + b, a, b)
    case("exp(a) * sin(b)", n, lambda m, a, b: m.exp(a) * m.sin(b), a, b)
    case("sum(a)", n, lambda m, a: m.sum(a), a)
for n in [64, 256, 512, 1024, 2048, 4096]:
    a, b = rng.random((2, n, n), dtype=np.float32)
    case("a @ b (square)", n, lambda m, a, b: a @ b, a, b)
# the two products of a fit: rows x 20
for n in [1000, 100_000, 1_000_000]:
    X = rng.random((n, 20), dtype=np.float32); w = rng.random(20, dtype=np.float32); g = rng.random(n, dtype=np.float32)
    case("X @ w", n, lambda m, X, w: X @ w, X, w)
    case("X.T @ g", n, lambda m, X, g: X.T @ g, X, g)
try:
    x = mx.array([1.0], dtype=mx.float64); mx.eval(mx.add(x, x, stream=mx.gpu)); print("float64 on the GPU: works")
except Exception as e:
    print("float64 on the GPU:", type(e).__name__, str(e)[:200])
json.dump(dict(about="NumPy and MLX on one Mac, milliseconds, the best of many runs", numpy=np.__version__, mlx=mx.__version__, device=str(mx.default_device()), rows=rows), open(sys.argv[1] if len(sys.argv) > 1 else "mlx.json", "w"), indent=1)
