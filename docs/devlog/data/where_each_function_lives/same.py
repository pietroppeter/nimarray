# Asks NumPy, SciPy and scikit-learn the same questions, where two of them have the same function, and writes same.json.
# uv run --with numpy==2.5.5 --with scipy==1.18.1 --with scikit-learn==1.10.0 python same.py
import json, os, sys, time, warnings
os.environ.setdefault("OMP_NUM_THREADS", "1"); os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
warnings.filterwarnings("ignore")
from fractions import Fraction
import numpy as np
import scipy.fft as sf, scipy.linalg as sl, scipy.stats as st, scipy.special as sp
from scipy.cluster.hierarchy import linkage, ward
from scipy.cluster.vq import kmeans2
from scipy.integrate import trapezoid
from scipy.optimize import isotonic_regression as sp_isotonic
from scipy.spatial.distance import cdist
from sklearn import metrics, preprocessing
from sklearn.cluster import KMeans, linkage_tree, ward_tree
from sklearn.covariance import empirical_covariance
from sklearn.datasets import load_wine
from sklearn.feature_selection import f_oneway, r_regression
from sklearn.isotonic import isotonic_regression
from sklearn.metrics.pairwise import euclidean_distances
from sklearn.neighbors import KernelDensity
from sklearn.utils.extmath import softmax

out = {"about": "What same.py measured: `apart` is the largest relative difference between the two libraries' answers."}
def apart(a, b):
    a, b = np.asarray(a), np.asarray(b)
    if a.shape != b.shape: return "other shape"
    return float(np.max(np.abs(a - b)) / max(float(np.max(np.abs(b))), 1e-300))
def every(a, b):
    a = list(a) if isinstance(a, tuple) else [a]; b = list(b) if isinstance(b, tuple) else [b]
    found = [apart(x, y) for x, y in zip(a, b)]
    return "other shape" if "other shape" in found else max(found)

r = np.random.default_rng(0)
A = r.normal(size=(5, 5)); P = A @ A.T + np.eye(5); T = r.normal(size=(6, 4)); b = r.normal(size=5)
given = {"cholesky": (P,), "det": (A,), "eig": (A,), "eigh": (P,), "eigvals": (A,), "eigvalsh": (P,), "inv": (A,),
         "lstsq": (T, r.normal(size=6)), "norm": (T,), "pinv": (T,), "qr": (T,), "solve": (A, b), "svd": (T,), "svdvals": (T,)}
# lstsq: the solution only (the sum of what is left is an array in one, a number in the other); eigh: the eigenvalues, and the vectors up to a sign
out["linalg"] = {}
for name, args in given.items():
    x, y = getattr(np.linalg, name)(*args), getattr(sl, name)(*args)
    if name == "lstsq": x, y = x[0], y[0]
    if name == "eigh": x, y = (x[0], np.abs(x[1])), (y[0], np.abs(y[1]))
    out["linalg"][name] = every(x if not hasattr(x, "_fields") else tuple(x), y)
out["fft"] = {}
for name in ["fft", "ifft", "rfft", "irfft", "hfft", "ihfft", "fft2", "ifft2", "rfft2", "irfft2", "fftn", "ifftn", "rfftn", "irfftn", "fftshift", "ifftshift"]:
    z = r.normal(size=(8, 8)) if name[-1] in "2n" else r.normal(size=16)
    out["fft"][name] = apart(getattr(np.fft, name)(z), getattr(sf, name)(z))
for name in ["fftfreq", "rfftfreq"]: out["fft"][name] = apart(getattr(np.fft, name)(9), getattr(sf, name)(9))

wine = load_wine(); X, kind = wine.data, wine.target
groups = [X[kind == k] for k in range(3)]
x = X[:, 0]; at = np.linspace(11, 15, 9); kde = st.gaussian_kde(x); width = float(np.sqrt(kde.covariance[0, 0]))
y = r.normal(size=50).cumsum(); z = r.normal(size=(4, 5)) * 30; Z = linkage(X, "average"); tree = linkage_tree(X, linkage="average", return_distance=True)
out["pairs"] = {
  "scale": apart(preprocessing.scale(X), st.zscore(X)),
  "f_oneway": max(apart(f_oneway(*groups)[0], st.f_oneway(*groups)[0]), apart(f_oneway(*groups)[1], st.f_oneway(*groups)[1])),
  "r_regression": apart(r_regression(X[:, 1:], x), [st.pearsonr(c, x)[0] for c in X[:, 1:].T]),
  "isotonic_regression": apart(isotonic_regression(y), sp_isotonic(y).x),
  "softmax": apart(softmax(z), sp.softmax(z, axis=1)),
  "auc": apart(metrics.auc(at, kde(at)), trapezoid(kde(at), at)),
  "empirical_covariance": apart(empirical_covariance(X), np.cov(X.T, bias=True)),
  "KernelDensity": apart(np.exp(KernelDensity(bandwidth=width).fit(x[:, None]).score_samples(at[:, None])), kde(at)),
  "ward_tree": apart(ward_tree(X, return_distance=True)[-1], ward(X)[:, 2]),
  "linkage_tree": apart(tree[-1], Z[:, 2]),
}
def spread(c): return float((cdist(X, c) ** 2).min(1).sum())
runs = {"kmeans2": [spread(kmeans2(X, 3, rng=s)[0]) for s in range(100)],
        "kmeans2, more rounds": [spread(kmeans2(X, 3, iter=300, rng=s)[0]) for s in range(100)],
        "KMeans": [float(KMeans(3, random_state=s).fit(X).inertia_) for s in range(100)]}
best = min(min(v) for v in runs.values())
out["kmeans"] = {k: sum(q < best * 1.0001 for q in v) for k, v in runs.items()}

# two points a few centimetres apart, on a map whose coordinates are metres
p, q = [500000.12, 5030000.34], [500000.15, 5030000.38]
exact = float(sum((Fraction(a) - Fraction(b)) ** 2 for a, b in zip(p, q))) ** 0.5
out["distance"] = {"p": p, "q": q, "exact": exact, "scipy": float(cdist([p], [q])[0, 0]), "scikit-learn": float(euclidean_distances([p], [q])[0, 0])}
B = r.normal(size=(2000, 50)); C = r.normal(size=(2000, 50))
def fastest(f):
    took = []
    for _ in range(7):
        t = time.perf_counter(); f(); took.append(time.perf_counter() - t)
    return min(took) * 1e3
out["distance"]["ms"] = {"scipy": fastest(lambda: cdist(B, C)), "scikit-learn": fastest(lambda: euclidean_distances(B, C))}
v = r.normal(size=100000); w = r.integers(0, 100, size=100000); g = r.random(100000); M = r.normal(size=(200, 200))
out["numpy_ms"] = {"median": fastest(lambda: np.median(v)), "bincount": fastest(lambda: np.bincount(w, g, 100)), "lu": fastest(lambda: sl.lu_factor(M)), "cov": fastest(lambda: np.cov(B.T))}
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "same.json"), "w"), indent=1)
print(json.dumps(out, indent=1))
