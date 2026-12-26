# Lists every public name of SciPy and scikit-learn at the pins, gives each a home by the rules of the post, and writes homes.json.
# uv run --with numpy==2.5.5 --with scipy==1.18.1 --with scikit-learn==1.10.0 python homes.py
import collections, importlib, inspect, json, os, re, warnings
warnings.filterwarnings("ignore")
import numpy as np
from sklearn.utils.discovery import all_estimators, all_functions

here = os.path.dirname(os.path.abspath(__file__))
root = os.path.abspath(os.path.join(here, "../../../.."))
standard = {f["name"] for f in json.load(open(os.path.join(root, "docs/data/coverage.json")))["functions"]}

# ---- SciPy: a home for each part, then the names that go elsewhere
parts = ["cluster.hierarchy", "cluster.vq", "constants", "datasets", "differentiate", "fft", "fftpack", "integrate", "interpolate", "io",
         "linalg", "linalg.blas", "linalg.lapack", "ndimage", "odr", "optimize", "optimize.elementwise", "signal", "signal.windows", "sparse",
         "sparse.csgraph", "sparse.linalg", "spatial", "spatial.distance", "spatial.transform", "special", "stats", "stats.contingency",
         "stats.mstats", "stats.qmc", "stats.sampling"]
NARRY, ALGY, LEARNY, NONE = "narry", "algy", "learny", "nowhere"
part_home = {p: ALGY for p in parts}
part_home |= {"cluster.hierarchy": LEARNY, "cluster.vq": LEARNY, "fftpack": NONE, "odr": NONE, "linalg.blas": NONE, "linalg.lapack": NONE, "stats.mstats": NONE}
why_none = {"fftpack": "SciPy calls it legacy: `fft` replaced it", "odr": "deprecated in SciPy 1.17, to be removed in 1.19", "linalg.blas": "doors to a borrowed library that narry does not have",
            "linalg.lapack": "the same", "stats.mstats": "for masked arrays: a missing number is a NaN here (decision 0057)"}
elsewhere = {("linalg", n): NARRY for n in ["cholesky", "det", "eig", "eigh", "eigvals", "eigvalsh", "inv", "norm", "pinv", "qr", "solve", "svd", "svdvals",
                                          "solve_triangular", "cho_solve", "LinAlgError", "lu", "lu_factor", "lu_solve"]}
elsewhere |= {("linalg", n): NONE for n in ["get_blas_funcs", "get_lapack_funcs", "find_best_blas_type", "LinAlgWarning", "cho_factor", "solve_lyapunov"]}
fft_names = importlib.import_module("scipy.fft").__all__
elsewhere |= {("fft", n): NARRY for n in fft_names if n in standard or n in ("fft2", "ifft2", "rfft2", "irfft2")}
elsewhere |= {("fft", n): NONE for n in fft_names if "backend" in n or "workers" in n}
elsewhere |= {("special", n): NARRY for n in ("expm1", "log1p", "round")}
elsewhere |= {("stats", n): NARRY for n in ("quantile",)}
elsewhere |= {("stats", "gaussian_kde"): LEARNY}

seen, legacy, scipy_rows = set(), 0, []
for part in parts:
    mod = importlib.import_module("scipy." + part)
    names = [n for n in mod.__all__ if not inspect.ismodule(getattr(mod, n, None))]
    count = collections.Counter()
    for n in names:
        if part.startswith("signal.windows") and ("signal", n) in seen: continue
        home = elsewhere.get((part, n), part_home[part])
        o = getattr(mod, n, None)
        if home == ALGY and re.search(r"^\s*\.\. legacy::", getattr(o, "__doc__", None) or "", re.M):
            home = NONE; legacy += 1
        if part == "sparse" and n.endswith("_matrix"): home = NONE; legacy += 1
        seen.add((part, n)); count[home] += 1
    scipy_rows.append({"part": part, "names": sum(count.values()), "homes": dict(count)} | ({"why": why_none[part]} if part in why_none else {}))
for (part, n) in elsewhere: assert (part, n) in seen, (part, n)

# ---- scikit-learn: everything is learny's, but these
down = {
  ALGY: {
    "distances": ["euclidean_distances", "manhattan_distances", "cosine_distances", "haversine_distances", "nan_euclidean_distances", "pairwise_distances",
                  "paired_euclidean_distances", "paired_manhattan_distances", "paired_cosine_distances", "paired_distances"],
    "one function, twice": ["isotonic_regression", "f_oneway", "softmax", "auc", "empirical_covariance", "scale"],
    "a large table's first directions": ["randomized_svd", "randomized_range_finder"],
  }}
functions = {n: f for n, f in all_functions()}
estimators = {n: c for n, c in all_estimators()}
for group in down[ALGY].values():
    for n in group: assert n in functions, n
sk = collections.defaultdict(collections.Counter)
moved = {n for g in down[ALGY].values() for n in g}
for n, o in list(functions.items()) + list(estimators.items()):
    part = o.__module__.split(".")[1]
    sk[part][NONE if part in ("utils", "_config", "externals", "callback", "base") and n not in moved else ALGY if n in moved else LEARNY] += 1

out = {"about": "Every public name of SciPy and scikit-learn at the pins and the library it would live in; written by homes.py, by the rules of the post.",
       "scipy": scipy_rows, "legacy": legacy, "moved": down[ALGY], "scikit_learn": [{"part": p, "names": sum(c.values()), "homes": dict(c)} for p, c in sorted(sk.items())]}

# ---- names in two places
out["linalg_numpy_scipy"] = sorted(set(np.linalg.__all__) & set(importlib.import_module("scipy.linalg").__all__))
out["fft_numpy_scipy"] = sorted(set(np.fft.__all__) & set(fft_names))
json.dump(out, open(os.path.join(here, "homes.json"), "w"), indent=1)
for r in scipy_rows + out["scikit_learn"]: print(r)
for lib in ("scipy", "scikit_learn"):
    t = collections.Counter()
    for r in out[lib]: t.update(r["homes"])
    print(lib, dict(t), sum(t.values()))
print("legacy", legacy)
