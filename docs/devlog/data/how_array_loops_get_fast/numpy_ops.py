# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
# The operations of library.nim in NumPy, for the post *How array loops get fast*. Prints one
# line of JSON, nanoseconds an item; run by measure.sh with uv, a second time with
# NPY_DISABLE_CPU_FEATURES set to every group above NumPy's baseline, which leaves NumPy the
# instructions a plain gcc build has (and a little more: its baseline is x86-64-v2).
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
    a, b, c = (first + (np.arange(n) % 7) / 8.0 for first in (1.25, 0.5, 0.75))
    p, q = (a * 8).astype(np.uint8), (b * 8).astype(np.uint8)
    cases = {
        "add": lambda: a + b,
        "add_bytes": lambda: p + q,
        "expression": lambda: a + b * c,
        "chain": lambda: (((((a * b + a) * b + a) * b + a) * b + a) * b + a) * b + a,
        "exp": lambda: np.exp(a),
        "sqrt": lambda: np.sqrt(a),
        "less": lambda: a < b,
        "sum": lambda: np.sum(a),
    }
    batch = max(1, 10_000 // n)
    rows.append({"n": n} | {name: round(ns_each(f, batch) / n, 3) for name, f in cases.items()})
print(json.dumps({"sizes": rows}))
