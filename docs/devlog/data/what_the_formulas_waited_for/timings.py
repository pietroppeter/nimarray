# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""NumPy's side of timings.nim: `uv run timings.py`. Best of 9 runs, in nanoseconds an item."""
import time

import numpy as np


def best(items, f):
    low = 1e300
    for _ in range(9):
        start = time.perf_counter_ns()
        f()
        low = min(low, (time.perf_counter_ns() - start) / items)
    return low


for side in [100, 1000, 1024, 2000]:
    a = (np.arange(side * side) * 7919 % 1009 / 1000.0).reshape(side, side)
    t = a.T
    print(f"add side {side}: a + a {best(a.size, lambda: a + a):.2f}, a.T + a.T {best(a.size, lambda: t + t):.2f} (ns an item)")
for rows, columns in [(100_000, 10), (1000, 1000)]:
    a = (np.arange(rows * columns) * 7919 % 1009 / 1000.0).reshape(rows, columns)
    print(f"argmax {rows}x{columns} axis 1: argmax {best(a.size, lambda: a.argmax(axis=1)):.2f}, "
          f"max {best(a.size, lambda: a.max(axis=1)):.2f} (ns an item)")
