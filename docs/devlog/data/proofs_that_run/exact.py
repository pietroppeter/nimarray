# /// script
# dependencies = ["numpy==2.5.5"]
# ///
"""The slope of a random polynomial between x and x+y, exactly: with fractions, which do not round.
The floats are the ones slopes.nim draws from the same seed (nimarray's random numbers are NumPy's).
  uv run docs/devlog/data/proofs_that_run/exact.py      writes exact.json beside this file"""
import json, pathlib
from fractions import Fraction as F
import numpy as np

rng = np.random.RandomState(1979)
c = [F(v) for v in rng.uniform(0.5, 1.5, 4).tolist()]
xs = [F(v) for v in rng.uniform(0.5, 1.5, 100).tolist()]
p = lambda x: sum(a * x**k for k, a in enumerate(c))
out = [[float((p(x + y) - p(x)) / y) for x in xs] for y in (F(float(f"1e-{k}")) for k in range(16))]
about = "The exact slopes, rounded to the nearest float: a list for each y = 1, 0.1, ... 1e-15, an item for each x. Written by exact.py."
pathlib.Path(__file__).with_name("exact.json").write_text(json.dumps({"about": about, "slopes": out}) + "\n")
