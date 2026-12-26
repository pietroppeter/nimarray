# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1", "scikit-learn==1.10.0"]
# ///
"""What the others say: scikit-learn's Gaussian process on the eight looks of the page (gaussian.json), or, with --times, how long
SciPy's three functions take on the shapes of times.nim, one thread."""
import json
import os
import sys
import time
from pathlib import Path

os.environ["OPENBLAS_NUM_THREADS"] = "1"
import numpy as np
import scipy.linalg as la


def fastest(label, n, f):
    best, many, spent = float("inf"), 1, 0
    while spent < 4e8:
        start = time.perf_counter_ns()
        for _ in range(many):
            f()
        took = time.perf_counter_ns() - start
        spent += took
        if took < 5e6:
            many *= 2
        else:
            best = min(best, took / many)
    print(label, n, best)


def times():
    for n in [10, 50, 200, 1000]:
        r = np.random.RandomState(1)
        g = r.random_sample((n, n))
        K = g @ g.T / n + np.eye(n)
        L = np.linalg.cholesky(K)
        y = r.random_sample(n)
        fastest("solveTriangular", n, lambda: la.solve_triangular(L, y, lower=True))
        fastest("choSolve", n, lambda: la.cho_solve((L, True), y))
        fastest("solve", n, lambda: np.linalg.solve(K, y))
        if n <= 200:
            fastest("cholesky", n, lambda: np.linalg.cholesky(K))
            Y = r.random_sample((n, n))
            fastest("solveTriangular-table", n, lambda: la.solve_triangular(L, Y, lower=True))
    for m, n in [(20, 3), (100, 5), (1000, 20), (200, 200)]:
        r = np.random.RandomState(2)
        X, y = r.random_sample((m, n)), r.random_sample(m)
        fastest(f"lstsq-{n}", m, lambda: la.lstsq(X, y))
        if m > n:
            fastest(f"normal-{n}", m, lambda: np.linalg.solve(X.T @ X, X.T @ y))


def gaussian():
    from sklearn.gaussian_process import GaussianProcessRegressor
    from sklearn.gaussian_process.kernels import RBF
    hours = np.array([1.0, 4.0, 6.0, 7.5, 9.0, 14.0, 20.0, 22.0])
    degrees = np.array([9.0, 7.5, 8.0, 10.5, 14.0, 21.0, 14.5, 12.0])
    new = np.linspace(0, 24, 97)
    mean = degrees.mean()
    fit = GaussianProcessRegressor(36.0 * RBF(3.0), alpha=0.09, optimizer=None).fit(hours[:, None], degrees - mean)
    told, unsure = fit.predict(new[:, None], return_std=True)
    here = Path(__file__).parent / "gaussian.json"
    here.write_text(json.dumps({"about": "scikit-learn's GaussianProcessRegressor on the eight looks of the page, written by theirs.py",
                                "mean": list(told + mean), "unsure": list(unsure)}))


times() if "--times" in sys.argv else gaussian()
