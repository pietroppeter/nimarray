# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1", "scikit-learn==1.10.0"]
# ///
"""The fits of fits.nim in scikit-learn, on the same rows: a line per case, `classes columns rows seconds steps`.
How many threads it may use is set from outside (OMP_NUM_THREADS, OPENBLAS_NUM_THREADS)."""
import time
import warnings

import numpy as np
from sklearn.datasets import load_digits
from sklearn.linear_model import LogisticRegression

warnings.simplefilter("ignore")      # some fits stop at a hundred steps, as ours do


def points(rows, columns, classes):
    if rows == 1797:
        X, y = load_digits(return_X_y=True)
        return X / 16, y
    g = np.random.RandomState(42)
    truth = g.uniform(-1, 1, (columns, classes))
    X = g.uniform(-1, 1, (rows, columns))
    noise = g.uniform(-2, 2, (rows, classes))
    return X, np.argmax(X @ truth + noise, axis=1)


for classes, columns, rows in [(2, 20, 100), (2, 20, 1000), (2, 20, 10_000), (2, 20, 100_000), (10, 64, 100), (10, 64, 1000),
                               (10, 64, 1797), (10, 64, 10_000), (10, 64, 100_000)]:
    X, y = points(rows, columns, classes)
    fastest, spent, runs = 1e30, 0.0, 0
    while runs == 0 or (runs < 20 and spent < 1):
        start = time.perf_counter()
        model = LogisticRegression().fit(X, y)
        took = time.perf_counter() - start
        fastest, spent, runs = min(fastest, took), spent + took, runs + 1
    print(classes, columns, rows, f"{fastest:.6f}", int(model.n_iter_[0]))
