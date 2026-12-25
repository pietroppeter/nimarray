"""The same as masks.nim, in NumPy, and what a table with short rows and one with long rows cost to sum."""
import time

import numpy as np

n = 1_000_000
rng = np.random.RandomState(1)
a = rng.uniform(0.5, 2.0, n)
without = rng.uniform(-1.0, 1.0, n) > 0.0
repeats = np.arange(n) % 2 == 0
few = rng.randint(0, 100, n).astype(np.float64)


def timed(name, f):
    fastest = 1e30
    for _ in range(15):
        start = time.perf_counter_ns()
        f()
        fastest = min(fastest, time.perf_counter_ns() - start)
    print(name, fastest / n, sep=" | ")


timed("no pattern", lambda: a[without])
timed("a pattern", lambda: a[repeats])
timed("rows of 10", lambda: np.sum(a.reshape(-1, 10), axis=1))
timed("rows of 1000", lambda: np.sum(a.reshape(-1, 1000), axis=1))
timed("sort(few)", lambda: np.sort(few))
timed("unique_values(few)", lambda: np.unique_values(few))
