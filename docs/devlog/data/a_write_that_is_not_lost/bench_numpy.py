# /// script
# dependencies = ["numpy==2.5.5"]
# ///
"""The same lines as bench.nim on a million float64, in NumPy: best of seven rounds, `name<tab>nanoseconds`."""
import timeit

import numpy as np

big = np.random.RandomState(1).random_sample(10**6) - 0.5
k = big < 0
w = big.copy()
p = np.argsort(big)
LINES = {"mask, 1e6": "big < 0", "big[k]": "big[k]", "where(k, 0, big)": "np.where(k, 0, big)", "w[k] = 0": "w[k] = 0",
         "w[k] += 1": "w[k] += 1", "big[p]": "big[p]", "w[p] = big": "w[p] = big"}
for name, line in LINES.items():
    print(name, round(min(timeit.repeat(line, number=5, repeat=7, globals=globals())) / 5 * 1e9), sep="\t")
