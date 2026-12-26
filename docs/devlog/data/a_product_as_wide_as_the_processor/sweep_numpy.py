# The products of sweep.nim in NumPy on one thread (set OPENBLAS_NUM_THREADS=1): nanoseconds a multiplication, the best of nine rounds.
#   python sweep_numpy.py [float32] 12x500x500 400x400x400T ...
import sys, time
import numpy as np

dtype = "float64"
for arg in sys.argv[1:]:
    if arg in ("float32", "float64"):
        dtype = arg
        continue
    side = arg.endswith("T")
    n, k, m = (int(p) for p in arg.rstrip("T").split("x"))
    rng = np.random.RandomState(7)
    a = rng.uniform(0.5, 2.0, (k, n)).astype(dtype).T if side else rng.uniform(0.5, 2.0, (n, k)).astype(dtype)
    b = rng.uniform(0.5, 2.0, (k, m)).astype(dtype)
    reps = max(1, 6_000_000 // (n * k * m))
    best = 1e30
    for _ in range(9):
        start = time.perf_counter_ns()
        for _ in range(reps):
            a @ b
        best = min(best, (time.perf_counter_ns() - start) / (reps * n * k * m))
    print(f"{dtype} | {n} | {k} | {m} | {'on its side' if side else 'in rows'} | {best}")
