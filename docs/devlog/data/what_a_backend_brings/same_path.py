# The same fit on one processor, four ways: NumPy as scikit-learn runs it (its loss is compiled code of scikit-learn's own),
# NumPy sent through the path that every other array takes, and nimarray with each of two backends.
# One thread, the best of nine. The package nimarray is the try-out of the post nimarray for Python, built from v0.1.2.
#   SCIPY_ARRAY_API=1 OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 PYTHONPATH=<try-out> python same_path.py cpu|arraymancer OUT.json
import collections, json, sys, time
import nimarray as xp
import nimarray._ctypes_door as door
import numpy as np
import scipy
import sklearn
import sklearn.linear_model._logistic as logistic
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from threadpoolctl import threadpool_limits

threadpool_limits(1)
sklearn.set_config(array_api_dispatch=True)
backend, out = sys.argv[1:]
xp.set_backend(backend)
is_numpy = logistic._is_numpy_namespace


def fit_ms(X, y, times=9):
    runs = []
    for _ in range(times):
        start = time.perf_counter()
        model = LogisticRegression().fit(X, y)
        runs.append((time.perf_counter() - start) * 1e3)
    return min(runs), model


def by_function(X, y):
    """Milliseconds inside nimarray, for each function the fit calls: the best of nine for each."""
    best, counts, real = {}, None, door.call
    import nimarray
    for _ in range(9):
        spent, calls = collections.Counter(), collections.Counter()
        def timed(name, *rest):
            start = time.perf_counter()
            answer = real(name, *rest)
            spent[name] += (time.perf_counter() - start) * 1e3
            calls[name] += 1
            return answer
        door.call = nimarray._door.call = timed
        LogisticRegression().fit(X, y)
        door.call = nimarray._door.call = real
        best = {k: min(best.get(k, 1e9), v) for k, v in spent.items()}
        counts = calls
    return [{"name": k, "ms": v, "calls": counts[k]} for k, v in sorted(best.items(), key=lambda e: -e[1])]


result = {"backend": backend, "numpy": np.__version__, "scipy": scipy.__version__, "sklearn": sklearn.__version__, "fits": []}
for rows in (1000, 10_000, 100_000):
    X, y = make_classification(rows, 20, random_state=0)
    a, b = xp.asarray(X), xp.asarray(y)
    compiled, m = fit_ms(X, y)
    logistic._is_numpy_namespace = lambda _: False
    same, s = fit_ms(X, y)
    logistic._is_numpy_namespace = is_numpy
    ours, q = fit_ms(a, b)
    result["fits"].append({"rows": rows, "features": 20, "numpy_compiled_ms": compiled, "numpy_same_path_ms": same, "nimarray_ms": ours,
                           "steps": [int(k.n_iter_[0]) for k in (m, s, q)],
                           "apart": float(np.abs(np.asarray(q.coef_) / m.coef_ - 1).max()),
                           "inside": by_function(a, b)})
json.dump(result, open(out, "w"), indent=1)
