# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
# What bench.nim times, in NumPy, for the post *Every loop over plain rows*. Prints a line per case,
# `size name nanoseconds an item`; run by measure.sh with uv.
import time

import numpy as np

ROUNDS, ROUND_NS = 9, 10_000_000


def put(n, name, items, f):
    batch = max(1, 10_000 // items)
    fastest = float("inf")
    for _ in range(ROUNDS):
        reps, start, elapsed = 0, time.perf_counter_ns(), 0
        while elapsed < ROUND_NS:
            for _ in range(batch):
                f()
            reps += batch
            elapsed = time.perf_counter_ns() - start
        fastest = min(fastest, elapsed / reps)
    print(n, name, f"{fastest / items:.3f}")


def numbers(n, first, dtype=np.float64):
    return (first + (np.arange(n) % 7) * 2.0).astype(dtype)


def shuffled(n):
    out, seed = list(range(n)), 12345
    for i in range(n - 1, 0, -1):
        seed = (seed * 1103 + 12289) % 1048576
        j = seed % (i + 1)
        out[i], out[j] = out[j], out[i]
    return np.array(out)


def run(n):
    a, b = numbers(n, 1.0), numbers(n, 0.5)
    i, j = numbers(n, 1.0, np.int64), numbers(n, 3.0, np.int64)
    p, q = numbers(n, 1.0, np.uint8), numbers(n, 3.0, np.uint8)
    m = a > b
    tens, fives = a.reshape(-1, 10), a.reshape(-1, 5)
    x = shuffled(n)
    half = x % 2 == 0
    w = a.copy()

    def add_one():
        w[half] += 1.0

    def zero():
        w[half] = 0.0

    f = x.astype(np.float64)
    places, few = np.argsort(f), f // 100.0
    z = a + 1j * b
    cases = {
        "a + b": lambda: a + b,
        "a + 1.0": lambda: a + 1.0,
        "a < b": lambda: a < b,
        "a < 3.0": lambda: a < 3.0,
        "bytes <": lambda: p < q,
        "sqrt": lambda: np.sqrt(a),
        "sqrt(a * a)": lambda: np.sqrt(a * a),
        "abs": lambda: np.abs(a),
        "-a": lambda: -a,
        "floor": lambda: np.floor(b),
        "exp": lambda: np.exp(b),
        "isnan": lambda: np.isnan(a),
        "a // b": lambda: a // b,
        "a % b": lambda: a % b,
        "int64 //": lambda: i // j,
        "int64 and": lambda: i & j,
        "bytes and": lambda: p & q,
        "bools and": lambda: m & m,
        "to float32": lambda: a.astype(np.float32),
        "to int64": lambda: a.astype(np.int64),
        "int64 to float64": lambda: i.astype(np.float64),
        "bytes to float64": lambda: p.astype(np.float64),
        "bool to int64": lambda: m.astype(np.int64),
        "where": lambda: np.where(m, a, b),
        "sum": lambda: np.sum(a),
        "sum float32": lambda: np.sum(a.astype(np.float32)),
        "sum int64": lambda: np.sum(i),
        "sum bytes": lambda: np.sum(p),
        "max": lambda: np.max(a),
        "any": lambda: np.any(a < 0.0),
        "argmax": lambda: np.argmax(a),
        "variance": lambda: np.var(a),
        "cumulativeSum": lambda: np.cumsum(a),
        "sum but nan": lambda: np.sum(np.where(np.isnan(a), 0.0, a)),
        "argmax of tens": lambda: np.argmax(tens, axis=1),
        "sum of tens": lambda: np.sum(tens, axis=1),
        "table - column": lambda: fives - fives[:, 1:2],
        "table - row": lambda: fives - fives[1],
        "a[mask]": lambda: a[half],
        "w[mask] += 1": add_one,
        "w[mask] = 0": zero,
        "nonzero": lambda: np.nonzero(half),
        "a[places]": lambda: a[x],
        "sort": lambda: np.sort(f, kind="stable"),
        "argsort": lambda: np.argsort(f, kind="stable"),
        "searchsorted": lambda: np.searchsorted(np.sort(f), f),
        "uniqueValues": lambda: np.unique(few),
        "uniqueCounts": lambda: np.unique(few, return_counts=True),
        "isin": lambda: np.isin(f, few),
        "takeAlongAxis": lambda: np.take_along_axis(f, places, axis=-1),
        "complex abs": lambda: np.abs(z),
        "complex sum": lambda: np.sum(z),
        "complex *": lambda: z * z,
        "complex * and +": lambda: z * z + z,
        "complex /": lambda: z / z,
        "complex exp": lambda: np.exp(z),
        "complex sqrt": lambda: np.sqrt(z),
    }
    for name, case in cases.items():
        put(n, name, n, case)


a = numbers(12, 1.0).reshape(3, 4)
row = a[0]
for name, case in {
    "a[1]": lambda: a[1],
    "a[1, 2]": lambda: a[1, 2],
    "row[1 .. 2]": lambda: row[1:3],
    "a[_, 1]": lambda: a[:, 1],
    "row + 1.0": lambda: row + 1.0,
    "row + row": lambda: row + row,
    "a + a": lambda: a + a,
    "sum(row)": lambda: np.sum(row),
    "a.T": lambda: a.T,
    "item(a, [1, 2])": lambda: a.item(1, 2),
}.items():
    put(1, name, 1, case)
for n in (10, 1000, 1_000_000):
    run(n)
for side in (1000, 1024):
    s = numbers(side * side, 1.0).reshape(side, side)
    put(side, "sum down", side * side, lambda: np.sum(s, axis=0))
    put(side, "sum across", side * side, lambda: np.sum(s, axis=1))
    put(side, "max down", side * side, lambda: np.max(s, axis=0))
    put(side, "s + s.T", side * side, lambda: s + s.T)
for side in (10, 100, 400):
    s = numbers(side * side, 1.0).reshape(side, side)
    put(side, "matmul", side**3, lambda: s @ s)
