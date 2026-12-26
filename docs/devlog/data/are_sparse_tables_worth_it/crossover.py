# The first question of crossover.nim asked to NumPy (OpenBLAS) and SciPy: how empty must a table of 2,000 by 2,000 be before the sparse product is faster? Prints the same
# numbers. One thread, or as many as given: crossover.py 4
import os, sys, time
n = sys.argv[1] if len(sys.argv) > 1 else "1"
os.environ["OPENBLAS_NUM_THREADS"] = n
import numpy as np, scipy.sparse as sp
def fastest(f):
    best = 1e9
    for _ in range(9):
        t = time.perf_counter(); f(); best = min(best, time.perf_counter() - t)
    return best * 1e3
rng = np.random.RandomState(1); full = rng.random_sample((2000, 2000)) + 0.5; lots = rng.random_sample((2000, 2000))
for k in (1, 20):
    w = rng.random_sample((2000, k)); r = rng.random_sample((k, 2000))
    for filled in (1.0, 0.5, 0.3, 0.2, 0.15, 0.1, 0.05, 0.02, 0.01, 0.001):
        x = full * (lots < filled); s = sp.csr_array(x)
        print(k, filled, *("%.4f" % fastest(f) for f in (lambda: x @ w, lambda: s @ w, lambda: r @ x, lambda: r @ s)))
