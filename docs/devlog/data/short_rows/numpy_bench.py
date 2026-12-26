# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
"""The largest of each row in NumPy, on tables like bench.nim's: `name|nanoseconds a number`. Run by measure.sh."""
import time
import numpy as np


def put(name, items, call):
    batch = max(1, 10_000 // items)
    fastest = 1e30
    for _ in range(9):
        reps, elapsed, start = 0, 0, time.perf_counter_ns()
        while elapsed < 10_000_000:
            for _ in range(batch):
                call()
            reps += batch
            elapsed = time.perf_counter_ns() - start
        fastest = min(fastest, elapsed / reps)
    print(f"{name}|{fastest / items:.3f}")


for name in ["float64", "float32", "int64", "int32", "uint8"]:
    for k in [2, 3, 5, 8, 10, 15, 16, 20, 50, 200]:
        z = np.random.RandomState(3).randn(18000 // k, k)
        z = z.astype(name) if name.startswith("float") else (z * 20 + 60).astype(name)
        put(f"max {name} {k}", z.size, lambda: z.max(axis=1))
