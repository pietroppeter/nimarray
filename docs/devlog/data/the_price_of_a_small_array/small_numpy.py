# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
# Asks NumPy the questions of bench.nim, for the post *The price of a small array*: the same
# operations on ten items, one addition at several sizes, and how many bytes an array takes.
# Prints one line of JSON, nanoseconds for one whole operation. The loop of the timing itself
# (Python calling a function) is timed too, as `an empty call`. Run by measure.py with uv.
import json
import sys
import time

import numpy as np

SIZES = (1, 2, 3, 4, 10, 30, 100, 300, 1000, 3000)
ROUNDS, ROUND_NS, BATCH = 11, 10_000_000, 1000


def ns(f):
    """The fastest of ROUNDS rounds; a round repeats f for at least ROUND_NS."""
    fastest = float("inf")
    for _ in range(ROUNDS):
        reps, start, elapsed = 0, time.perf_counter_ns(), 0
        while elapsed < ROUND_NS:
            for _ in range(BATCH):
                f()
            reps += BATCH
            elapsed = time.perf_counter_ns() - start
        fastest = min(fastest, elapsed / reps)
    return round(fastest, 2)


def ramp(n, first):
    return first + (np.arange(n) % 7).astype(np.float64)


a, b, t, x = ramp(10, 1.0), ramp(10, 2.0), ramp(10, 3.0), ramp(10, 1.0).tolist()
i, one = np.arange(1, 11, dtype=np.int32), np.array([1.0])


def in_place():
    global t
    t += a


operations = {
    "a + b": lambda: a + b,
    "a + 1.0": lambda: a + 1.0,
    "-a": lambda: -a,
    "a < b": lambda: a < b,
    "a + one": lambda: a + one,
    "a + i": lambda: a + i,
    "t += a": in_place,
    "sum(a)": lambda: np.sum(a),
    "a[2 .. 5]": lambda: a[2:6],
    "a[3]": lambda: a[3],
    "reshape(a, [2, 5])": lambda: np.reshape(a, (2, 5)),
    "asarray(x)": lambda: np.asarray(x),
    "an empty call": lambda: None,
}
sizes = {}
for n in SIZES:
    p, q = ramp(n, 1.0), ramp(n, 2.0)
    sizes[str(n)] = ns(lambda: p + q)
print(json.dumps({
    "target": f"NumPy {np.__version__}",
    "operations": {k: ns(f) for k, f in operations.items()},
    "sizes": sizes,
    "bytes": {str(n): sys.getsizeof(ramp(n, 1.0) + 0) for n in (0, 10)},
}))
