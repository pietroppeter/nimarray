# The products of columns.nim in NumPy, on one thread: the same lines.
import sys
import time
import numpy as np

n, k = int(sys.argv[1]), int(sys.argv[2])
rng = np.random.RandomState(1)
X = rng.uniform(0, 100, (n, k))
for m in (1, 2, 3, 4, 6, 8, 12, 16, 32, 128):
    W, fastest = rng.uniform(0, 100, (k, m)), 1e30
    for _ in range(15):
        start = time.perf_counter_ns()
        X @ W
        fastest = min(fastest, (time.perf_counter_ns() - start) / (n * k * m))
    print(n, k, m, fastest, sep=" | ", flush=True)
