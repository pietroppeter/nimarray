# /// script
# dependencies = ["numpy==2.5.5"]
# ///
"""Asks NumPy the fifteen questions of hurts.nim, and writes hurts.txt: uv run hurts.py"""
import os
import numpy as np
np.seterr(all="ignore")

guests = [np.array([v]) for v in (1.0, -0.0, 5e-324, 1.7976931348623157e308, np.inf, np.nan)] + [np.array([-128], np.int8)]
same = lambda a, b: np.array_equal(a, b, equal_nan=np.asarray(a).dtype.kind == "f")
one = lambda x: np.ones(1, x.dtype)
unique = lambda v: np.unique(v, equal_nan=False).size          # the standard's way: every NaN is a value of its own

def backwards(x):
    v = np.concatenate([x, x, -x, one(x)])
    return same(np.sum(v), np.sum(np.flip(v)))
def between(x):
    v = np.concatenate([x, x])
    return bool(v.min() <= v.mean() <= v.max())
def twice(x):
    v = np.concatenate([x, one(x)])
    return unique(np.concatenate([v, v])) == unique(v)
def any_order(x):
    v = np.concatenate([one(x), x, one(x) * 0])
    return same(np.sort(v), np.sort(np.flip(v)))

sayings = [
    lambda x: (x == x).all(), lambda x: (x - x == 0).all(), lambda x: (x * 0 == 0).all(), lambda x: (x / x == 1).all(),
    lambda x: same((x + x) - x, x), lambda x: same((x + 1) - 1, x), lambda x: same(1 / (1 / x), x), lambda x: same(1 / x, 1 / (x + 0)),
    lambda x: (x < x + 1).all(), lambda x: (abs(x) >= 0).all(), lambda x: ((x < 1) | (x >= 1)).all(),
    backwards, between, twice, any_order]
rows = ["".join("." if x.dtype == np.int8 and s in (3, 6, 7) else "ny"[bool(f(x))] for x in guests) for s, f in enumerate(sayings)]
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "hurts.txt"), "w").write(" ".join(rows) + "\n")
print(" ".join(rows))
