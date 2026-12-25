# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
# What bench.nim times, in NumPy, for the post *An array nobody can name*. Prints one line of JSON,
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
    a, b, c, x = (first + (np.arange(n) % 7) * 2.0 for first in (1.0, 0.5, 0.25, 0.0))
    p, q, i = a.astype(np.uint8), (a + 1).astype(np.uint8), a.astype(np.int32)

    def add_in_place():
        global x
        x += b

    chain = lambda: (((((a * b + a) * b + a) * b + a) * b + a) * b + a) * b + a
    cases = {
        "add": lambda: a + b,
        "expression": lambda: a + b * c,
        "chain": chain,
        "in_place": add_in_place,
        "bytes": lambda: p + q,
        "int32": lambda: i + i,
        "sum_of_chain": lambda: np.sum(chain()),
    }
    batch = max(1, 10_000 // n)
    rows.append({"n": n} | {name: round(ns_each(f, batch) / n, 3) for name, f in cases.items()})
print(json.dumps({"sizes": rows}))
