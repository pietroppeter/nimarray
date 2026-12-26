# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1", "scikit-learn==1.10.0", "mpmath==1.4.1"]
# ///
"""scikit-learn's own fits of the nine cases of tools/fits.py, with the rows in float64 and in float32.
Prints: label | steps in 64 | steps in 32 | how far each stopped from the lowest point, as a part of the largest coefficient"""
import sys, warnings
from pathlib import Path

import numpy as np
from sklearn.linear_model import LogisticRegression

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "tools"))
import fits

warnings.filterwarnings("ignore")
for name, seed, n, d, labels, options in fits.REGRESSIONS:
    X, y, _ = fits.data(name, seed, n, d, labels)
    s = {"alpha": 1.0, "fit_intercept": True, "tol": 1e-4, "max_iter": 100, **options}
    codes = np.searchsorted(np.array(labels), y)
    two = len(labels) == 2
    Y = codes[:, None].astype(float) if two else np.eye(len(labels))[codes]
    lowest = np.array(fits.lowest_point(X, Y, s["alpha"], s["fit_intercept"], two)[0], dtype=float)[:, :d]
    told = []
    for dtype in (np.float64, np.float32):
        m = LogisticRegression(**s).fit(X.astype(dtype), y)
        told.append((m.n_iter_[0], np.abs(m.coef_ - lowest).max() / np.abs(lowest).max(), m.coef_.dtype))
    print(f"{name} | {told[0][0]} | {told[1][0]} | {told[0][1]:.1e} {told[1][1]:.1e} | {told[1][2]}")
