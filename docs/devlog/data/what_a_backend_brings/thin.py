# The products of a tall table that a logistic regression asks for, on one thread: the best of forty, in milliseconds.
#   SCIPY_ARRAY_API=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 PYTHONPATH=<try-out> python thin.py cpu|arraymancer OUT.json
import json, sys, time
import nimarray as xp
import numpy as np
from threadpoolctl import threadpool_limits

threadpool_limits(1)
backend, out = sys.argv[1:]
xp.set_backend(backend)


def best(f, times=40):
    runs = []
    for _ in range(times):
        start = time.perf_counter()
        f()
        runs.append((time.perf_counter() - start) * 1e3)
    return min(runs)


X, w, g = np.random.default_rng(0).random((100_000, 20)), np.ones(20), np.ones(100_000)
x, v, u = map(xp.asarray, (X, w, g))
rows = [("X @ w", lambda: X @ w, lambda: x @ v), ("X.T @ g", lambda: X.T @ g, lambda: x.T @ u),
        ("X.T @ X", lambda: X.T @ X, lambda: x.T @ x)]
json.dump({"backend": backend, "rows": 100_000, "features": 20,
           "products": [{"name": n, "numpy_ms": best(f), "nimarray_ms": best(h)} for n, f, h in rows]}, open(out, "w"), indent=1)
