# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
"""The turns of heal.nim in NumPy, timed as bench.nim times them. Prints JSON."""
import json
import time
import numpy as np

def around(a):
    total = np.zeros(a.shape)
    total[1:, :] += a[:-1, :]
    total[:-1, :] += a[1:, :]
    total[:, 1:] += a[:, :-1]
    total[:, :-1] += a[:, 1:]
    return total

def close(p):
    there = ~np.isnan(p)
    count = around(there)
    total = around(np.where(there, p, 0))
    edge = ~there & (count > 0)
    result = p.copy()
    result[edge] = total[edge] / count[edge]
    return result

def settle(p, r, c, up, down, left, right):
    nxt = (p[up, c] + p[down, c] + p[r, left] + p[r, right]) / 4
    moved = np.max(np.abs(nxt - p[r, c]))
    p[r, c] = nxt
    return moved

def whole(p, hole):
    return np.where(hole, around(p) / around(np.ones(p.shape)), p)

def ns_each(work):
    fastest = 1e30
    for _ in range(11):
        reps, start = 0, time.perf_counter_ns()
        while time.perf_counter_ns() - start < 20_000_000:
            work()
            reps += 1
        fastest = min(fastest, (time.perf_counter_ns() - start) / reps)
    return fastest

rows = []
for side in (100, 1000):
    y, x = np.arange(side)[:, None], np.arange(side)
    slope = (y + x) / (2 * side)
    hole = (x - side / 2) ** 2 + (y - side / 2) ** 2 <= (side / 10) ** 2
    r, c = np.nonzero(hole)
    at = (r, c, np.maximum(r - 1, 0), np.minimum(r + 1, side - 1), np.maximum(c - 1, 0), np.minimum(c + 1, side - 1))
    damaged, p, n = np.where(hole, np.nan, slope), np.where(hole, 0.5, slope), int(hole.sum())
    rows.append({"side": side, "missing": n, "settle": round(ns_each(lambda: settle(p, *at)) / n, 2),
                 "whole": round(ns_each(lambda: whole(p, hole)) / n, 2), "close": round(ns_each(lambda: close(damaged)) / n, 2)})
print(json.dumps({"target": f"NumPy {np.__version__}", "rows": rows}))
