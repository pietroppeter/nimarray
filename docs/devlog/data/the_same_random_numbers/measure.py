# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
# Compares 100,000 draws of each kind, as each target of nimarray makes them (bits.nim), with
# NumPy's from the same seed, and counts how many units in the last place apart they are.
#
#     uv run measure.py c.txt js.txt nimony.txt > normals.json
import json
import pathlib
import platform
import sys

import numpy as np

N = 100000
numpy_draws = {
    "random_sample": np.random.RandomState(0).random_sample(N),
    "uniform": np.random.RandomState(0).uniform(-3.0, 7.5, N),
    "standard_normal": np.random.RandomState(0).standard_normal(N),
    "normal": np.random.RandomState(0).normal(10.0, 0.5, N),
    "exponential": np.random.RandomState(0).exponential(1.0, N),
}


def read(path: str) -> dict:
    out, name = {}, None
    for line in pathlib.Path(path).read_text().split():
        if len(line) == 16 and all(ch in "0123456789abcdef" for ch in line):
            out[name].append(int(line, 16))
        else:
            name = line
            out[name] = []
    return out


def ordered(bits: np.ndarray) -> np.ndarray:
    """The place of each float along the line of floats, so that a difference counts ulps."""
    signed = bits.astype(np.int64)
    return np.where(signed < 0, np.int64(-(2**63)) - signed, signed)


rows = []
for path in sys.argv[1:]:
    target = pathlib.Path(path).stem
    theirs = read(path)
    for kind, values in numpy_draws.items():
        ours = np.array(theirs[kind], dtype=np.uint64)
        away = np.abs(ordered(ours) - ordered(values.view(np.uint64)))
        rows.append({"target": target, "draw": kind, "n": int(N),
                     "same_bits": int((away == 0).sum()), "one_ulp": int((away == 1).sum()),
                     "two_ulp": int((away == 2).sum()), "more": int((away > 2).sum()),
                     "farthest": int(away.max())})
json.dump({"about": "100,000 draws of each kind from seed 0: nimarray's targets against NumPy, by measure.py",
           "numpy": np.__version__, "machine": platform.machine() + ", " + platform.libc_ver()[0] + " " + platform.libc_ver()[1],
           "rows": rows}, sys.stdout, indent=1)
print()
