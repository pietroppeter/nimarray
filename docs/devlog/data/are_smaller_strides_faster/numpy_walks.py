# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
# Asks NumPy the questions of library.nim, for the post *Are smaller strides faster?*: the
# sum of a square array and of its transpose, along each axis, a + a, aT + aT and a + aT,
# and Pauli Virtanen's two arrays (his chapter times np.median on them; the sum is timed
# too). Prints one line of JSON, nanoseconds per item. Run by measure.sh with uv.
import json
import time

import numpy as np

ROUNDS, ROUND_NS = 11, 20_000_000


def ns_each(f):
    """The fastest of ROUNDS rounds; a round repeats f for at least ROUND_NS."""
    fastest = float("inf")
    for _ in range(ROUNDS):
        reps, start, elapsed = 0, time.perf_counter_ns(), 0
        while elapsed < ROUND_NS:
            f()
            reps += 1
            elapsed = time.perf_counter_ns() - start
        fastest = min(fastest, elapsed / reps)
    return fastest


square = []
for n in (1000, 1024, 4000):
    a = np.arange(float(n * n)).reshape(n, n)
    aT = a.T
    assert not aT.flags.c_contiguous and aT.base is not None
    cases = {
        "sum": lambda: a.sum(),
        "sum_transposed": lambda: aT.sum(),
        "sum_axis0": lambda: a.sum(axis=0),
        "sum_axis1": lambda: a.sum(axis=1),
        "add": lambda: a + a,
        "add_transposed": lambda: aT + aT,
        "add_mixed": lambda: a + aT,
    }
    row = {"n": n}
    for name, f in cases.items():
        row[name] = round(ns_each(f) / (n * n), 2)
    square.append(row)

x = np.zeros((20000,))
y = np.zeros((20000 * 67,))[::67]
virtanen = {
    "count": 20000,
    "strides_bytes": [x.strides[0], y.strides[0]],
    "stride1_ns": round(ns_each(lambda: x.sum()) / 20000, 2),
    "stride67_ns": round(ns_each(lambda: y.sum()) / 20000, 2),
    "median_stride1_ns": round(ns_each(lambda: np.median(x)) / 20000, 2),
    "median_stride67_ns": round(ns_each(lambda: np.median(y)) / 20000, 2),
}
order = "F" if (a.T + a.T).flags.f_contiguous else "C"
print(json.dumps({"target": f"NumPy {np.__version__}", "square": square, "virtanen": virtanen,
                  "transposed_sum_layout": order}))
