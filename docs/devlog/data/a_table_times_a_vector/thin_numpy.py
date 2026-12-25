# The products of thin.nim in NumPy, on one thread: the same lines.
#   OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 uv run --with numpy==2.5.3 thin_numpy.py float64 100000 20
import sys
import time
import numpy as np


def put(dt, n, k, what, work, f):
    batch, fastest, begun, rounds = max(1, 200_000 // work), 1e30, time.perf_counter(), 0
    while rounds < 12 or (time.perf_counter() - begun < 0.2 and rounds < 400):
        start = time.perf_counter_ns()
        for _ in range(batch):
            f()
        fastest = min(fastest, (time.perf_counter_ns() - start) / (batch * work))
        rounds += 1
    print(dt, n, k, what, fastest, sep=" | ", flush=True)


def one(dt, n, k):
    rng = np.random.RandomState(1)
    X = rng.uniform(0, 100, (n, k)).astype(dt)
    F = X.copy(order="F")
    w, g, W = (rng.uniform(0, 100, s).astype(dt) for s in (k, n, (k, 3)))
    put(dt, n, k, "X @ w", n * k, lambda: X @ w)
    put(dt, n, k, "X.T @ g", n * k, lambda: X.T @ g)
    put(dt, n, k, "F @ w", n * k, lambda: F @ w)
    put(dt, n, k, "F.T @ g", n * k, lambda: F.T @ g)
    put(dt, n, k, "g @ X", n * k, lambda: g @ X)
    put(dt, n, k, "X @ W, three columns", 3 * n * k, lambda: X @ W)
    G = rng.uniform(0, 100, (n, 3)).astype(dt)
    put(dt, n, k, "X.T @ G, three columns", 3 * n * k, lambda: X.T @ G)


one(sys.argv[1], int(sys.argv[2]), int(sys.argv[3]))
