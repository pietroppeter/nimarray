# The same scikit-learn and SciPy functions with NumPy's arrays and with PyTorch's, on one processor and no GPU:
# the best of a few runs, in milliseconds, on one thread and on all of them.
#   SCIPY_ARRAY_API=1 python on_a_processor.py THREADS OUT.json
import json, sys, time
import numpy as np
import scipy
import scipy.signal
import scipy.special
import sklearn
import torch
from sklearn.datasets import make_classification
from sklearn.decomposition import PCA
from sklearn.discriminant_analysis import LinearDiscriminantAnalysis
from sklearn.linear_model import LogisticRegression, Ridge
from threadpoolctl import threadpool_limits

threads = int(sys.argv[1])
threadpool_limits(threads)
torch.set_num_threads(threads)
sklearn.set_config(array_api_dispatch=True)


def best(f, times=5):
    runs = []
    for _ in range(times):
        start = time.perf_counter()
        f()
        runs.append((time.perf_counter() - start) * 1e3)
    return min(runs)


X, y = make_classification(100_000, 100, random_state=0)
z = X @ np.ones(100)
wave = np.random.default_rng(0).normal(size=5_000_000)
A, b, c, w = map(torch.asarray, (X, y, z, wave))
rows = [
    ("LogisticRegression", lambda X, y, z, w: LogisticRegression().fit(X, y)),
    ("Ridge, solver svd", lambda X, y, z, w: Ridge(solver="svd").fit(X, z)),
    ("LinearDiscriminantAnalysis", lambda X, y, z, w: LinearDiscriminantAnalysis().fit(X, y)),
    ("PCA, 10 components", lambda X, y, z, w: PCA(10, svd_solver="covariance_eigh").fit(X)),
    ("scipy.special.logsumexp", lambda X, y, z, w: scipy.special.logsumexp(X, axis=1)),
    ("scipy.signal.fftconvolve", lambda X, y, z, w: scipy.signal.fftconvolve(w, w[:1000])),
]
out = {"threads": threads, "numpy": np.__version__, "scipy": scipy.__version__, "sklearn": sklearn.__version__,
       "torch": torch.__version__, "rows": 100_000, "features": 100, "samples": len(wave), "welch_answers_with": type(scipy.signal.welch(w)[1]).__module__, "results": []}
for name, f in rows:
    try:
        answer = f(A, b, c, w)
        if not hasattr(answer, "fit"): assert isinstance(answer, torch.Tensor)  # not turned into NumPy's on the way
        theirs = best(lambda: f(A, b, c, w))
    except Exception as e:
        theirs, why = None, f"{type(e).__name__}: {e}"[:200]
        print(name, why)
    out["results"].append({"name": name, "numpy_ms": best(lambda: f(X, y, z, wave)), "torch_ms": theirs})
json.dump(out, open(sys.argv[2], "w"), indent=1)
