# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1"]
# ///
"""The lines of bench.nim, asked of SciPy. measure.sh runs it."""
import time

import numpy as np
from scipy.optimize.elementwise import bracket_minimum, bracket_root, find_minimum, find_root


def best(name, f):
    least, runs, began = float("inf"), 0, time.perf_counter()
    while runs < 3 or time.perf_counter() - began < 0.6:
        t = time.perf_counter()
        f()
        least = min(least, time.perf_counter() - t)
        runs += 1
    print(f"{name} | {least * 1000:.4f}")


for n in (1, 100, 100_000):
    M, c, far = np.linspace(0.05, 3.1, n), np.linspace(3.0, 7.0, n), np.linspace(3.0, 1000.0, n)
    best(f"findRoot {n}", lambda: find_root(lambda x, M, e: x - e * np.sin(x) - M, (0.0, np.pi), args=(M, 0.5)))
    best(f"findMinimum {n}", lambda: find_minimum(lambda x, c: x * x * x * x - c * x * x + x, (0.0, 1.4, 4.0), args=(c,)))
    best(f"bracketRoot {n}", lambda: bracket_root(lambda x, c: x * x * x - 2 * x - c, 0.0, args=(far,)))
    best(f"bracketMinimum {n}", lambda: bracket_minimum(lambda x, c: (x - c) * (x - c) + 2, 0.0, args=(far,)))
