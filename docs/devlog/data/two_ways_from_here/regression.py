# The same as regression.nim, with NumPy on one thread.
# Run: OPENBLAS_NUM_THREADS=1 uv run --with numpy==2.5.5 docs/devlog/data/two_ways_from_here/regression.py
import time
import numpy as np

def fastest(name, f):
    best = 1e9
    for _ in range(9):
        start = time.perf_counter(); f(); best = min(best, time.perf_counter() - start)
    print(f"{name}: {best * 1e3:.2f} ms")

X = np.random.RandomState(0).randn(20000, 50)
y = (X[:, 0] > 0).astype(float)
w = np.full(50, 0.01)

def step():
    p = 1 / (1 + np.exp(-(X @ w)))
    return -np.mean(y * np.log(p) + (1 - y) * np.log(1 - p)), X.T @ (p - y) / len(y)

fastest("z = X ∙ w", lambda: X @ w)
fastest("exp(z)", lambda: np.exp(X[:, 1]))
fastest("loss and gradient", step)
fastest("X.T ∙ X", lambda: X.T @ X)
