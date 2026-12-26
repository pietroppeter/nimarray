"""Times scikit-learn on the tables that fits.nim left in build/fits: on the processor with NumPy, and on Apple's GPU with PyTorch.
Needs numpy, scipy, scikit-learn 1.10.0 and torch, and SCIPY_ARRAY_API=1 in the environment.
Prints: what | rows | columns | classes | who | milliseconds, the best of three | steps"""
import time
import warnings
from pathlib import Path

import numpy as np
import sklearn
import torch
from sklearn.decomposition import PCA
from sklearn.linear_model import LogisticRegression

warnings.filterwarnings("ignore")
sklearn.set_config(array_api_dispatch=True)


def best(work):
    times = []
    for _ in range(3):
        start = time.perf_counter()
        steps = work()
        times.append(time.perf_counter() - start)
    return f"{min(times) * 1000:.2f} | {steps}"


def regression(X, y):
    m = LogisticRegression().fit(X, y)
    float(m.coef_[0, 0])
    return int(m.n_iter_[0])


def directions(X):
    m = PCA(8, svd_solver="covariance_eigh").fit(X)
    float(m.components_[0, 0])
    return m.n_components_


files = sorted(Path("build/fits").glob("X-*"), key=lambda f: [int(k) for k in f.name.split("-")[1:]])
for file in files:
    rows, columns, classes = (int(k) for k in file.name.split("-")[1:])
    X = np.fromfile(file, np.float32).reshape(rows, columns)
    y = np.fromfile(str(file).replace("X-", "y-"), np.int32)
    places = [("scikit-learn, NumPy", X, y)]
    if torch.backends.mps.is_available():
        places.append(("scikit-learn, PyTorch on the GPU", torch.asarray(X, device="mps"), torch.asarray(y, device="mps")))
    for who, a, b in places:
        for what in ("regression", "pca"):
            if what == "pca" and classes != 2: continue
            try: told = best(lambda: regression(a, b) if what == "regression" else directions(a))
            except Exception as e: told = f"- | {type(e).__name__}: {str(e).splitlines()[0][:150]}"
            print(f"{what} | {rows} | {columns} | {classes if what == 'regression' else 0} | {who} | {told}", flush=True)
