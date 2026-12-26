# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1", "scikit-learn==1.10.0"]
# ///
"""scikit-learn's side of the post. `uv run theirs.py` writes wine.txt and diabetes.txt (the two tables, which come with scikit-learn) and
theirs.json (what its two models answer on them); `uv run theirs.py --times` prints its times on the shapes of times.nim."""
import json, os, sys, time
from pathlib import Path

os.environ |= {"OPENBLAS_NUM_THREADS": "1", "OMP_NUM_THREADS": "1"}
import numpy as np
from sklearn.datasets import load_diabetes, load_wine
from sklearn.decomposition import PCA
from sklearn.linear_model import LinearRegression

here = Path(__file__).parent
wine, sick = load_wine(), load_diabetes(scaled=False)


def write(name, about, X, last):
    lines = [f"# {about}"] + [" ".join(repr(float(v)).removesuffix(".0") for v in row) + f" {t:g}" for row, t in zip(X, last)]
    (here / name).write_text("\n".join(lines) + "\n")


def times():
    shapes = [("wine", wine.data / wine.data.std(axis=0), wine.target.astype(float)), ("diabetes", sick.data, sick.target)]
    r = np.random.RandomState(1)
    for m, n in [(10000, 20), (300, 200)]:
        X = r.random_sample((m, n))
        shapes.append((f"{m}x{n}", X, r.random_sample(m)))
    for name, X, y in shapes:
        for what, run in [("pca", lambda: PCA(n_components=2, svd_solver="covariance_eigh" if len(X) >= 10 * X.shape[1] else "full").fit(X)),
                          ("line", lambda: LinearRegression().fit(X, y))]:
            best, spent = np.inf, 0.0
            while spent < 0.5:
                start = time.perf_counter_ns()
                run()
                took = time.perf_counter_ns() - start
                best, spent = min(best, took), spent + took / 1e9
            print(what, name, best)


if "--times" in sys.argv:
    times()
    sys.exit()
write("wine.txt", "178 wines: thirteen measurements, and which of three growers made it (0, 1, 2). From scikit-learn's load_wine.", wine.data, wine.target)
write("diabetes.txt", "442 people: age, sex, body mass index, blood pressure, six measures of the blood, and how far the illness went in a year. From scikit-learn's load_diabetes.",
      sick.data, sick.target)
Z = (wine.data - wine.data.mean(axis=0)) / wine.data.std(axis=0)
raw, two, line = PCA(n_components=2).fit(wine.data), PCA(n_components=2).fit(Z), LinearRegression().fit(sick.data, sick.target)
one = LinearRegression().fit(sick.data[:, 2:3], sick.target)
json.dump({"about": "scikit-learn 1.10.0's answers on wine.txt and diabetes.txt; written by theirs.py", "wineNames": wine.feature_names,
           "rawRatio": raw.explained_variance_ratio_.tolist(), "components": two.components_.tolist(), "ratio": two.explained_variance_ratio_.tolist(),
           "transformed": two.transform(Z).ravel().tolist(), "coef": line.coef_.tolist(), "intercept": line.intercept_,
           "score": line.score(sick.data, sick.target), "oneCoef": one.coef_.tolist(), "oneIntercept": one.intercept_,
           "oneScore": one.score(sick.data[:, 2:3], sick.target)}, open(here / "theirs.json", "w"))
