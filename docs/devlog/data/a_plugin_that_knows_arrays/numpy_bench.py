# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
# What bench.nim times, in NumPy, for the post *A plugin that knows arrays*. Prints one line of JSON,
# nanoseconds an item; run by measure.sh with uv.
import json
import time

import numpy as np

ROUNDS, ROUND_NS = 9, 10_000_000


def ns_each(f, batch):
    fastest = float("inf")
    for _ in range(ROUNDS):
        reps, start, elapsed = 0, time.perf_counter_ns(), 0
        while elapsed < ROUND_NS:
            for _ in range(batch):
                f()
            reps += batch
            elapsed = time.perf_counter_ns() - start
        fastest = min(fastest, elapsed / reps)
    return fastest


rows = []
for n in (10, 1000, 100_000, 1_000_000):
    a, b, c = (first + (np.arange(n) % 7) * 0.25 for first in (1.0, 0.5, 0.25))
    rate = c.mean()
    table = a.reshape(-1, 10)
    means, spread = table.mean(axis=0), table.std(axis=0) + 1.0
    cases = {
        "one": lambda: a + b,
        "two": lambda: a + b * c,
        "twelve": lambda: (((((a * b + a) * b + a) * b + a) * b + a) * b + a) * b + a,
        "sigmoid": lambda: 1 / (1 + np.exp(-a)),
        "step": lambda: a - rate * b,
        "centred": lambda: (table - means) / spread,
    }
    batch = max(1, 10_000 // n)
    rows.append({"n": n} | {name: round(ns_each(f, batch) / n, 3) for name, f in cases.items()})
print(json.dumps({"sizes": rows}))
