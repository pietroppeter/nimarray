# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
"""Times NumPy's matmul (OpenBLAS) on the tables of time.nim, and prints the same line of JSON. Run by measure.sh."""
import json
import sys
import time

import numpy as np

line = {}
for shape in sys.argv[1:]:
    sides = [int(side) for side in shape.split("x")]
    n, k, m = sides if len(sides) == 3 else sides * 3
    x = (np.arange(n * k) * 7 % 101 / 101).reshape(n, k)
    y = (np.arange(k * m) * 13 % 97 / 97).reshape(k, m)
    muls = n * k * m
    inner = max(1, 2_000_000 // muls)
    best = 1e30
    for _ in range(max(3, min(60, 1_000_000_000 // (muls * inner)))):
        start = time.perf_counter_ns()
        for _ in range(inner):
            np.matmul(x, y)
        best = min(best, (time.perf_counter_ns() - start) / inner / muls)
    line[shape] = round(best, 4)
print(json.dumps(line))
