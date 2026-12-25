# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scikit-learn==1.10.0"]
# ///
"""Asks scikit-learn for the line it finds on the points of points.nim, and writes expected.nim.
   uv run docs/devlog/data/watch_a_line_learn/oracle.py"""
import pathlib
import numpy as np
import sklearn
from sklearn.linear_model import LogisticRegression

def cloud(rng, across, up, wide):
    return np.array([across, up]) + wide * rng.standard_normal((14, 2))

def points(seed, first, second):
    rng = np.random.RandomState(seed)
    a = cloud(rng, *first)
    b = cloud(rng, *second)
    return np.clip(np.concatenate([a, b]), -0.95, 0.95), np.repeat([0.0, 1.0], 14)

mixed = points(3, (-0.3, -0.2, 0.34), (0.3, 0.25, 0.34))
apart = points(8, (-0.5, 0.1, 0.19), (0.45, -0.1, 0.19))

def columns(xy, curved):
    x, y = xy.T
    return np.stack([x, y, x * x, x * y, y * y] if curved else [x, y], axis=1)

def fit(p, curved=False, **how):
    m = LogisticRegression(max_iter=100000, **how).fit(columns(p[0], curved), p[1])
    return [float(m.intercept_[0]), *map(float, m.coef_[0])]

out = {
    "mixedStraight": ("overlapping points, no penalty, to the end", fit(mixed, alpha=0, tol=1e-12, solver="newton-cholesky")),
    "mixedCurved": ("the same, for a line that can bend", fit(mixed, True, alpha=0, tol=1e-12, solver="newton-cholesky")),
    "mixedDefault": ("overlapping points, as scikit-learn does it when nothing is said", fit(mixed)),
    "apartDefault": ("points with a street between them, as scikit-learn does it when nothing is said", fit(apart)),
}
text = f"## What scikit-learn {sklearn.__version__} answers on the points of points.nim. Written by oracle.py, do not edit.\n\n"
text += f"const sklearnVersion* = \"{sklearn.__version__}\"\n\n"
text += f"let\n  mixedPoints* = @{[float(v) for v in mixed[0].ravel()]}    ## the points themselves, from NumPy\n"
for name, (what, w) in out.items():
    text += f"  {name}* = @{w}    ## {what}\n"
pathlib.Path(__file__).with_name("expected.nim").write_text(text)
print(text)
