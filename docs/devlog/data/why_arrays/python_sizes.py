# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""Asks Python what a million numbers cost in a list, in the standard library's array and in
a NumPy array (NumPy at the version of reference/PIN), and times two loops against NumPy.
Prints one line of JSON; measure.sh puts it in measured.json.

    uv run docs/devlog/data/why_arrays/python_sizes.py
"""
import array
import json
import platform
import sys
import timeit

import numpy as np

N = 1_000_000
SIDE = 2000

numbers = [float(i) * 0.5 for i in range(N)]
as_array = array.array("d", numbers)
as_numpy = np.array(numbers)

list_bytes = sys.getsizeof(numbers) + sum(sys.getsizeof(x) for x in numbers)


def best(stmt, scope, number=3):
    return round(min(timeit.repeat(stmt, globals=scope, number=1, repeat=number)) * 1000, 2)


a, b = numbers, [x + 1.0 for x in numbers]
na, nb = np.array(a), np.array(b)
nested = [[float((r * 31 + c * 17) % 10) for c in range(SIDE)] for r in range(SIDE)]
grid = np.array(nested)
assert [sum(row[c] for row in nested) for c in range(3)] == list(grid.sum(axis=0)[:3])

print(json.dumps({
    "python": platform.python_version(),
    "numpy": np.__version__,
    "n": N,
    "one_float_bytes": sys.getsizeof(1.5),
    "list_bytes": list_bytes,
    "array_module_bytes": sys.getsizeof(as_array),
    "numpy_bytes": as_numpy.nbytes,
    "numpy_header_bytes": sys.getsizeof(as_numpy) - as_numpy.nbytes,
    "multiply_list_ms": best("[x * y for x, y in zip(a, b)]", {"a": a, "b": b}),
    "multiply_numpy_ms": best("na * nb", {"na": na, "nb": nb}, 7),
    "side": SIDE,
    "columns_list_ms": best("[sum(row[c] for row in nested) for c in range(SIDE)]", {"nested": nested, "SIDE": SIDE}),
    "columns_numpy_ms": best("grid.sum(axis=0)", {"grid": grid}, 7),
}))
