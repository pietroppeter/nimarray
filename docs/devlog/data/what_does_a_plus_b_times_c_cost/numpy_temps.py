# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
# Asks NumPy the questions of library.nim, for the post *What does `a + b * c` cost?*:
# one operation, the expression, the product and then `+=`, the two operations written into
# arrays that are already there (`out=`), and `a * b + c - d`. Prints one line of JSON,
# nanoseconds per item. Run by measure.sh with uv.
import json
import time

import numpy as np

SIZES = (10, 1000, 10_000, 100_000, 1_000_000, 1_048_576)
ROUNDS, ROUND_NS = 11, 20_000_000


def ns_each(f, batch):
    """The fastest of ROUNDS rounds; a round repeats f for at least ROUND_NS."""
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


def ramp(n, first):
    return first + (np.arange(n) % 7).astype(np.float64)


def in_place(a, b, c):
    t = b * c
    t += a
    return t


def into(e, t, a, b, c):
    np.multiply(b, c, out=t)
    np.add(a, t, out=e)


rows = []
for n in SIZES:
    a, b, c, d = ramp(n, 1.0), ramp(n, 2.0), ramp(n, 3.0), ramp(n, 4.0)
    e, t = np.empty(n), np.empty(n)
    into(e, t, a, b, c)
    assert np.array_equal(e, a + b * c) and np.array_equal(in_place(a, b, c), e)
    cases = {
        "one_operation": lambda: a + b,
        "expression": lambda: a + b * c,
        "in_place": lambda: in_place(a, b, c),
        "into": lambda: into(e, t, a, b, c),
        "three_operations": lambda: a * b + c - d,
    }
    batch = max(1, 10_000 // n)
    rows.append({"n": n} | {name: round(ns_each(f, batch) / n, 2) for name, f in cases.items()})
print(json.dumps({"target": f"NumPy {np.__version__}", "sizes": rows}))
