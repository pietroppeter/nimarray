# How long a fit, a matrix product and one call take, next to NumPy on one thread: the best of a few runs.
# Writes speed-<way in>-<backend>.json in the folder given.
#   python speed.py OUT [BACKEND]
import json, os, sys, time
os.environ["SCIPY_ARRAY_API"] = "1"
import nimarray as xp
import numpy as np
import sklearn
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from threadpoolctl import threadpool_limits

threadpool_limits(1)
sklearn.set_config(array_api_dispatch=True)
backend = sys.argv[2] if len(sys.argv) > 2 else "cpu"
xp.set_backend(backend)


def best(f, times=5, calls=1):
    """The shortest run in microseconds, for one call, and the last answer."""
    runs = []
    for _ in range(times):
        start = time.perf_counter()
        for _ in range(calls): answer = f()
        runs.append((time.perf_counter() - start) / calls * 1e6)
    return min(runs), answer


out = {"way": xp.way_in, "backend": backend, "fits": [], "products": [], "calls": []}
for n in (100, 1000, 10_000, 100_000):
    X, y = make_classification(n, 20, random_state=0)
    a, b = xp.asarray(X), xp.asarray(y)
    numpy_us, m = best(lambda: LogisticRegression().fit(X, y))
    ours_us, q = best(lambda: LogisticRegression().fit(a, b))
    out["fits"].append({"rows": n, "numpy_ms": numpy_us / 1e3, "nimarray_ms": ours_us / 1e3,
                        "apart": float(np.abs(np.asarray(q.coef_) / m.coef_ - 1).max()),
                        "steps_numpy": int(m.n_iter_[0]), "steps_nimarray": int(q.n_iter_[0])})
for n in (100, 300, 1000):
    A = np.random.default_rng(0).random((n, n)); a = xp.asarray(A)
    out["products"].append({"n": n, "numpy_ms": best(lambda: A @ A)[0] / 1e3, "nimarray_ms": best(lambda: a @ a, 3)[0] / 1e3})
for n, calls in ((10, 5000), (1_000_000, 20)):
    A = np.ones(n); a = xp.asarray(A)
    for name, ours, numpys in (("x + x", lambda: a + a, lambda: A + A), ("exp(x)", lambda: xp.exp(a), lambda: np.exp(A)),
                               ("sum(x, axis=0)", lambda: xp.sum(a, axis=0), lambda: np.sum(A, axis=0)),
                               ("asarray, NumPy to nimarray", lambda: xp.asarray(A), lambda: A.copy()),
                               ("asarray, nimarray to NumPy", lambda: np.asarray(a), lambda: A.copy())):
        out["calls"].append({"items": n, "call": name, "nimarray_us": best(ours, calls=calls)[0],
                             "numpy_us": best(numpys, calls=calls)[0]})
json.dump(out, open(os.path.join(sys.argv[1], f"speed-{xp.way_in}-{backend}.json"), "w"))
