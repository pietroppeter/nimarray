# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
"""The step of learn.nim in NumPy, timed as bench.nim times it. Prints JSON."""
import json
import time
import numpy as np

def learn(X, y, w, rate):
    p = 1 / (1 + np.exp(-(X @ w)))
    g = X.T @ (p - y) / X.shape[0]
    w -= rate * g
    return float(np.max(np.abs(g)))

def ns_each(work):
    fastest = 1e30
    for _ in range(11):
        reps, start = 0, time.perf_counter_ns()
        while time.perf_counter_ns() - start < 20_000_000:
            work()
            reps += 1
        fastest = min(fastest, (time.perf_counter_ns() - start) / reps)
    return fastest

rng = np.random.RandomState(3)
a = np.array([-0.3, -0.2]) + 0.34 * rng.standard_normal((14, 2))
b = np.array([0.3, 0.25]) + 0.34 * rng.standard_normal((14, 2))
xy = np.clip(np.concatenate([a, b]), -0.95, 0.95)
rows = []
for times in (1, 1000):
    X = np.tile(np.column_stack([np.ones(28), xy]), (times, 1))
    y, w = np.tile(np.repeat([0.0, 1.0], 14), times), np.zeros(3)
    rows.append({"points": len(y), "learn": int(ns_each(lambda: learn(X, y, w, 1.0)))})
print(json.dumps({"target": f"NumPy {np.__version__}", "rows": rows}))
