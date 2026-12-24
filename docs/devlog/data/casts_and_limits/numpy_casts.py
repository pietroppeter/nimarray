# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
# What NumPy answers when a float is cast to an integer that cannot hold it, asked two ways on
# one machine: each number alone in its array, and the same numbers at the start of a longer
# array, where NumPy takes several at a time.
# Run: uv run numpy_casts.py   It writes numpy_casts.json beside itself.
import json, pathlib, platform, warnings
import numpy as np

NUMBERS = ["-1.5", "300.7", "-3e9", "1e19", "inf", "-inf", "nan"]
DTYPES = ["int8", "uint8", "int32", "uint32", "int64", "uint64"]

warnings.simplefilter("ignore")      # RuntimeWarning: invalid value encountered in cast
rows = []
x = np.array([float(v) for v in NUMBERS], dtype="float32")
for d in DTYPES:
    alone = [str(int(x[k:k + 1].astype(d)[0])) for k in range(len(x))]
    together = [str(int(v)) for v in np.tile(x, 9).astype(d)[:len(x)]]
    rows.append({"dtype": d, "alone": alone, "together": together})
out = {"about": "What NumPy answers for float32 numbers, most of which an integer cannot hold: written by numpy_casts.py.",
       "numpy": np.__version__, "machine": platform.machine(), "numbers": NUMBERS, "rows": rows}
pathlib.Path(__file__).with_name("numpy_casts.json").write_text(json.dumps(out, indent=1) + "\n")
print(sum(a != b for r in rows for a, b in zip(r["alone"], r["together"])), "answers change with the company")
