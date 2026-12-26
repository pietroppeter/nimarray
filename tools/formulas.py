# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""The formulas: real formulas in NumPy, their values, and what is known about each.

    uv run tools/formulas.py            write reference/formulas.nim and formulas/formulas.json
    uv run tools/formulas.py --check    fail if the committed files are not what NumPy says now

A formula is a few lines of NumPy that a user would type: from scikit-learn, from SciPy or from
a textbook. Each is a Python function here, so the text that is shown is the text that ran.
The script calls it on small inputs and writes

    reference/formulas.nim    the inputs and NumPy's answer, in the referee's format
                              (tools/referee.nim reads it, on the three targets)
    formulas/formulas.json    for each formula: its title, where it comes from, its NumPy text

The same formulas in nimarray are in formulas/formulas.nim, and tests/test_formulas.nim
compares them with these values on every backend. The post *How array formulas are written*
explains the collection; the user guide and the usage phase are meant to reuse it.

CI never runs this script (decision 0004): the files are committed. Rerun it when the pin
moves or a formula is added.
"""
from __future__ import annotations

import inspect
import json
import sys
import textwrap

import numpy as np

from reference import ROOT, FORMAT, array_text, pinned_numpy, rng

SKLEARN = "d7914e8"   # the commits the formulas were read at
SCIPY = "4164158"

FORMULAS = []


def formula(name, title, source, inputs, tol=0, link="", whole=0):
    """Registers a formula. `inputs` maps each argument to a function of a seeded generator;
    `tol` is how many units in the last place nimarray may be away: 4 for a formula with a
    matrix product, an `exp` or a `log`, as the referee gives those functions (decision 0009),
    64 for one that solves a system of equations, which loses as many digits as its
    table makes it, and 0, the same bits, for the others; `whole` is the same for a formula whose answer is
    complex, in epsilons of the modulus (decision 0052). What was measured is in
    docs/devlog/data/how_array_formulas_are_written/tolerances.txt."""
    def register(f):
        FORMULAS.append({"name": name, "title": title, "source": source, "link": link,
                         "inputs": inputs, "tol": tol, "whole": whole, "f": f})
        return f
    return register


def sk(path, line):
    return f"https://github.com/scikit-learn/scikit-learn/blob/{SKLEARN}/sklearn/{path}#L{line}"


def sp(path, line):
    return f"https://github.com/scipy/scipy/blob/{SCIPY}/scipy/{path}#L{line}"


# ---------------------------------------------------------------------------------------------
# inputs: small, seeded, and away from the places where rounding decides the answer

def normal(*shape):
    return lambda r: np.round(r.uniform(-2.0, 2.0, size=shape), 3)


def complex_normal(*shape):
    return lambda r: np.round(r.uniform(-2.0, 2.0, size=shape), 3) + 1j * np.round(r.uniform(-2.0, 2.0, size=shape), 3)


def positive(*shape):
    return lambda r: np.round(r.uniform(0.5, 3.0, size=shape), 3)


def probabilities(*shape):
    return lambda r: np.round(r.uniform(0.05, 0.95, size=shape), 3)


def zero_one(*shape):
    return lambda r: (r.uniform(size=shape) < 0.5).astype("float64")


def plus_minus(*shape):
    return lambda r: np.where(r.uniform(size=shape) < 0.5, -1.0, 1.0)


def labels(n, k):
    return lambda r: r.randint(0, k, size=n).astype("int64")


def increasing(n):
    return lambda r: np.round(np.cumsum(r.uniform(0.1, 1.0, size=n)), 3)


def number(value):
    return lambda r: np.float64(value)


def given(*values):
    return lambda r: np.array(values)


def with_gaps(r):
    x = np.round(r.uniform(-2.0, 2.0, size=7), 3)
    x[[1, 4]] = np.nan, np.inf
    return x


def symmetric_positive(n):
    def make(r):
        m = np.round(r.uniform(-1.0, 1.0, size=(n, n)), 3)
        return m @ m.T + n * np.eye(n)
    return make


# ---------------------------------------------------------------------------------------------
# the formulas

@formula("linear-predictor", "What a linear model predicts",
         "scikit-learn, `LinearModel._decision_function`", {"X": normal(6, 3), "w": normal(3), "b": number(0.25)},
         tol=4, link=sk("linear_model/_base.py", 299))
def linear_predictor(X, w, b):
    return X @ w + b


@formula("sigmoid", "The logistic function", "a textbook; SciPy has it as `scipy.special.expit`",
         {"z": normal(7)}, tol=4)
def sigmoid(z):
    return 1 / (1 + np.exp(-z))


@formula("log-loss", "The loss of a logistic regression", "a textbook; scikit-learn's `log_loss` for two classes",
         {"y": zero_one(8), "p": probabilities(8)}, tol=4)
def log_loss(y, p):
    return -np.mean(y * np.log(p) + (1 - y) * np.log(1 - p))


@formula("logistic-gradient", "The gradient of that loss", "a textbook",
         {"X": normal(6, 3), "y": zero_one(6), "w": normal(3)}, tol=4)
def logistic_gradient(X, y, w):
    p = 1 / (1 + np.exp(-(X @ w)))
    return X.T @ (p - y) / len(y)


@formula("gradient-step", "One step of gradient descent, in place", "a textbook",
         {"w": normal(3), "grad": normal(3), "rate": number(0.1)})
def gradient_step(w, grad, rate):
    w = w.copy()
    w -= rate * grad
    return w


@formula("least-squares-step", "A gradient step for least squares", "a textbook",
         {"X": normal(6, 3), "y": normal(6), "w": normal(3), "rate": number(0.05)}, tol=4)
def least_squares_step(X, y, w, rate):
    return w - rate * 2 / len(y) * X.T @ (X @ w - y)


@formula("mean-squared-error", "The mean squared error", "scikit-learn's `mean_squared_error`, for one output",
         {"y": normal(8), "pred": normal(8)})
def mean_squared_error(y, pred):
    return np.mean((y - pred) ** 2)


@formula("softmax", "Softmax, row by row", "scikit-learn, `sklearn.utils.extmath.softmax`",
         {"Z": normal(4, 3)}, tol=4, link=sk("utils/extmath.py", 973))
def softmax(Z):
    e = np.exp(Z - Z.max(axis=1, keepdims=True))
    return e / e.sum(axis=1, keepdims=True)


@formula("logsumexp", "The log of a sum of exponentials", "SciPy, `scipy.special.logsumexp`, the idea without its special cases",
         {"a": normal(9)}, tol=4, link=sp("special/_logsumexp.py", 241))
def logsumexp(a):
    m = a.max()
    return m + np.log(np.sum(np.exp(a - m)))


@formula("standardize", "Standardising columns", "scikit-learn, `StandardScaler`",
         {"X": normal(6, 3)}, tol=4, link=sk("preprocessing/_data.py", 1082))
def standardize(X):
    return (X - X.mean(axis=0)) / X.std(axis=0)


@formula("min-max", "Scaling columns between 0 and 1", "scikit-learn, `MinMaxScaler`",
         {"X": normal(6, 3)}, link=sk("preprocessing/_data.py", 529))
def min_max(X):
    low = X.min(axis=0)
    return (X - low) / (X.max(axis=0) - low)


@formula("normalize-rows", "Rows of length one", "scikit-learn, `sklearn.preprocessing.normalize`",
         {"X": normal(5, 3)}, link=sk("preprocessing/_data.py", 2066))
def normalize_rows(X):
    norms = np.sqrt((X * X).sum(axis=1))
    return X / norms[:, None]


@formula("distances-expanded", "Squared distances between two sets of points", "scikit-learn, `euclidean_distances`",
         {"X": normal(4, 3), "Y": normal(5, 3)}, tol=4, link=sk("metrics/pairwise.py", 385))
def distances_expanded(X, Y):
    XX = (X * X).sum(axis=1)[:, None]
    YY = (Y * Y).sum(axis=1)[None, :]
    return XX - 2 * X @ Y.T + YY


@formula("distances-broadcast", "The same distances, by broadcasting", "a NumPy idiom",
         {"X": normal(4, 3), "Y": normal(5, 3)})
def distances_broadcast(X, Y):
    return np.sqrt(((X[:, None, :] - Y[None, :, :]) ** 2).sum(axis=-1))


@formula("rbf-kernel", "A Gaussian kernel from squared distances", "scikit-learn, `rbf_kernel`",
         {"D": positive(4, 5), "gamma": number(0.5)}, tol=4, link=sk("metrics/pairwise.py", 1598))
def rbf_kernel(D, gamma):
    return np.exp(-gamma * D)


@formula("cosine-similarity", "Cosine similarity of the rows", "scikit-learn, `cosine_similarity`",
         {"X": normal(4, 3), "Y": normal(5, 3)}, tol=4)
def cosine_similarity(X, Y):
    nx = np.sqrt((X * X).sum(axis=1))
    ny = np.sqrt((Y * Y).sum(axis=1))
    return X @ Y.T / (nx[:, None] * ny[None, :])


@formula("covariance", "A covariance matrix", "scikit-learn, `empirical_covariance`; NumPy's `np.cov`",
         {"X": normal(7, 3)}, tol=4, link=sk("covariance/_empirical_covariance.py", 117))
def covariance(X):
    Xc = X - X.mean(axis=0)
    return Xc.T @ Xc / (X.shape[0] - 1)


@formula("moving-average", "A moving average over three items", "a NumPy idiom, with a running sum",
         {"a": normal(10)}, tol=4)
def moving_average(a):
    n = 3
    c = np.cumsum(a)
    c[n:] = c[n:] - c[:-n]
    return c[n - 1:] / n


@formula("trapezoid", "The area under a curve, by trapezoids", "SciPy, `scipy.integrate.trapezoid`",
         {"x": increasing(9), "y": positive(9)}, link=sp("integrate/_quadrature.py", 152))
def trapezoid(x, y):
    d = x[1:] - x[:-1]
    return np.sum(d * (y[1:] + y[:-1]) / 2.0)


@formula("central-difference", "A derivative, from the neighbours on both sides", "a textbook; the inside of `np.gradient`",
         {"f": normal(9), "h": number(0.5)})
def central_difference(f, h):
    return (f[2:] - f[:-2]) / (2 * h)


@formula("relu", "Negative numbers become zero", "a textbook (ReLU); scikit-learn's `inplace_relu`",
         {"z": normal(9)})
def relu(z):
    return np.maximum(z, 0)


@formula("relu-mask", "The same, written with a mask", "a NumPy idiom",
         {"z": normal(9)})
def relu_mask(z):
    z = z.copy()
    z[z < 0] = 0
    return z


@formula("hinge-loss", "The loss of a support vector machine", "scikit-learn, `hinge_loss`",
         {"y": plus_minus(8), "z": normal(8)}, link=sk("metrics/_classification.py", 3607))
def hinge_loss(y, z):
    return np.mean(np.maximum(0, 1 - y * z))


@formula("clip-probabilities", "Keeping probabilities away from 0 and 1", "scikit-learn, `log_loss`",
         {"p": probabilities(8), "eps": number(0.1)})
def clip_probabilities(p, eps):
    return np.clip(p, eps, 1 - eps)


@formula("accuracy", "The share of right answers", "scikit-learn, `accuracy_score`",
         {"y": labels(10, 3), "pred": labels(10, 3)})
def accuracy(y, pred):
    return np.mean(y == pred)


@formula("one-hot", "One column per class", "a NumPy idiom; scikit-learn's `LabelBinarizer`",
         {"y": labels(6, 3)})
def one_hot(y):
    return (y[:, None] == np.arange(3)).astype("float64")


@formula("predict-class", "The most probable class of each row", "scikit-learn, `LinearClassifierMixin.predict`",
         {"P": probabilities(5, 3)})
def predict_class(P):
    return np.argmax(P, axis=1)


@formula("nearest-centre", "The nearest centre of each point", "scikit-learn, the first half of a k-means step",
         {"X": normal(6, 2), "C": normal(3, 2)})
def nearest_centre(X, C):
    d = ((X[:, None, :] - C[None, :, :]) ** 2).sum(axis=-1)
    return d.argmin(axis=1)


@formula("power-iteration", "One step towards the largest eigenvector", "a textbook (power iteration)",
         {"A": symmetric_positive(4), "v": positive(4)}, tol=4)
def power_iteration(A, v):
    v = A @ v
    return v / np.sqrt(v @ v)


@formula("conjugate-gradient-step", "One step of the conjugate gradient method", "SciPy, `scipy.sparse.linalg.cg`",
         {"A": symmetric_positive(4), "x": normal(4), "r": normal(4), "p": normal(4)}, tol=4,
         link=sp("sparse/linalg/_isolve/iterative.py", 145))
def conjugate_gradient_step(A, x, r, p):
    alpha = r @ r / (p @ A @ p)
    return x + alpha * p


@formula("normal-equations", "Least squares, solved exactly", "a textbook (the normal equations); scikit-learn's `LinearRegression` uses `lstsq`",
         {"X": normal(8, 3), "y": normal(8)}, tol=64)
def normal_equations(X, y):
    return np.linalg.solve(X.T @ X, X.T @ y)


@formula("median-centre", "Subtracting each column's median", "scikit-learn, `RobustScaler`",
         {"X": normal(7, 3)})
def median_centre(X):
    return X - np.median(X, axis=0)


@formula("reverse-and-last", "The last item, and a list backwards", "everyday NumPy",
         {"a": normal(6)})
def reverse_and_last(a):
    return a[::-1] - a[-1]


@formula("every-other-row", "Every other row, and all but the first column", "everyday NumPy",
         {"X": normal(6, 4)})
def every_other_row(X):
    return X[::2, 1:]


# an array between the brackets: from the post An array between the brackets

@formula("floor-small", "Small values set to zero", "scikit-learn, `_nmf.py`",
         {"W": lambda r: np.abs(normal(4, 3)(r)), "eps": number(0.5)},
         link=sk("decomposition/_nmf.py", 346))
def floor_small(W, eps):
    W[W < eps] = 0
    return W


@formula("floor-small-recorded", "Small values set to zero, as a choice", "the same, without a write",
         {"W": lambda r: np.abs(normal(4, 3)(r)), "eps": number(0.5)})
def floor_small_recorded(W, eps):
    return np.where(W < eps, 0, W)


@formula("step-gains", "The step sizes of t-SNE", "scikit-learn, `_t_sne.py`",
         {"gains": positive(7), "update": normal(7), "grad": normal(7)}, tol=4,
         link=sk("manifold/_t_sne.py", 402))
def step_gains(gains, update, grad):
    inc = update * grad < 0.0
    dec = np.invert(inc)
    gains[inc] += 0.2
    gains[dec] *= 0.8
    return gains


@formula("two-branches", "A function in two branches", "scikit-learn, `_data.py`, simplified",
         {"x": normal(7)}, tol=4,
         link=sk("preprocessing/_data.py", 3595))
def two_branches(x):
    out = np.zeros_like(x)
    pos = x >= 0
    out[pos] = np.exp(x[pos]) - 1
    out[~pos] = 1 - np.exp(-x[~pos])
    return out


@formula("two-branches-recorded", "A function in two branches, as a choice", "the same, without a mask between the brackets",
         {"x": normal(7)}, tol=4)
def two_branches_recorded(x):
    return np.where(x >= 0, np.exp(x) - 1, 1 - np.exp(-x))


@formula("mean-of-finite", "The mean of what is finite", "NumPy's user guide, its `x[~np.isnan(x)]`",
         {"x": with_gaps},
         link="https://numpy.org/doc/stable/user/basics.indexing.html#boolean-array-indexing")
def mean_of_finite(x):
    return np.mean(x[np.isfinite(x)])


@formula("mean-of-finite-recorded", "The mean of what is finite, as a choice", "the same, without a shorter array",
         {"x": with_gaps})
def mean_of_finite_recorded(x):
    ok = np.isfinite(x)
    return np.sum(np.where(ok, x, 0)) / np.count_nonzero(ok)


@formula("class-mean", "The mean of one class", "scikit-learn, `discriminant_analysis.py`",
         {"X": normal(6, 3), "y": given(0, 1, 2, 1, 0, 1)},
         link=sk("discriminant_analysis.py", 122))
def class_mean(X, y):
    return np.mean(X[y == 1], axis=0)


@formula("bins-in-use", "Only the bins in use", "scikit-learn, `calibration.py`",
         {"hits": given(1.0, 0.0, 3.0, 0.0), "total": given(4.0, 0.0, 4.0, 5.0)},
         link=sk("calibration.py", 1479))
def bins_in_use(hits, total):
    used = total != 0
    return hits[used] / total[used]


@formula("drop-null-space", "Eigenvectors without the null space", "scikit-learn, `_kernel_pca.py`",
         {"V": normal(4, 4), "w": given(0.5, 0.0, 2.0, 1.25)},
         link=sk("decomposition/_kernel_pca.py", 374))
def drop_null_space(V, w):
    return V[:, w > 0]


@formula("sort-eigenvectors", "Eigenvectors by falling eigenvalue", "scikit-learn, `discriminant_analysis.py`",
         {"V": normal(4, 4), "w": given(0.5, 0.25, 2.0, 1.25)},
         link=sk("discriminant_analysis.py", 561))
def sort_eigenvectors(V, w):
    return V[:, np.argsort(w)[::-1]]


@formula("decode-labels", "From codes back to labels", "scikit-learn, `_label_propagation.py`",
         {"classes": given(10, 20, 30), "codes": labels(6, 3)},
         link=sk("semi_supervised/_label_propagation.py", 336))
def decode_labels(classes, codes):
    return classes[codes]


@formula("some-columns", "Some columns, in an order", "the plain form",
         {"X": normal(5, 3)})
def some_columns(X):
    return X[:, [2, 0]]


@formula("marginal-covariance", "The covariance of some variables", "SciPy, `_multivariate.py`",
         {"C": symmetric_positive(4), "dims": given(2, 0)},
         link=sp("stats/_multivariate.py", 951))
def marginal_covariance(C, dims):
    return C[np.ix_(dims, dims)]


@formula("cross-entropy", "The cross-entropy of a classifier", "the textbook form",
         {"P": probabilities(5, 3), "y": labels(5, 3)}, tol=4)
def cross_entropy(P, y):
    return -np.mean(np.log(P[np.arange(len(P)), y]))


@formula("responsibilities", "One 1 per row", "scikit-learn, `mixture/_base.py`",
         {"R": probabilities(5, 3), "y": labels(5, 3)},
         link=sk("mixture/_base.py", 128))
def responsibilities(R, y):
    R = np.zeros_like(R)
    R[np.arange(len(R)), y] = 1
    return R


@formula("last-axis-steps", "Steps along the last axis", "SciPy, `_quantile.py`",
         {"w": normal(2, 3, 4)},
         link=sp("stats/_quantile.py", 485))
def last_axis_steps(w):
    return w[..., 1:] - w[..., :-1]


@formula("columns-of-points", "A new axis at the end", "SciPy, `_bary_rational.py`",
         {"x": normal(2, 3)},
         link=sp("interpolate/_bary_rational.py", 112))
def columns_of_points(x):
    return x[..., None] * np.array([1.0, 10.0])


@formula("analytic-signal", "The analytic signal", "SciPy, `_signaltools.py`",
         {"Xf": normal(2, 3, 8)},
         link=sp("signal/_signaltools.py", 2633))
def analytic_signal(Xf):
    n = Xf.shape[-1]
    Xf[..., 1: n // 2] *= 2.0
    Xf[..., n // 2 + 1:] = 0.0
    return Xf


# ---------------------------------------------------------------------------------------------
# writing

def body(f) -> str:
    """The lines of a formula, without its `def` line: what a user would type."""
    lines = inspect.getsource(f).split("\n")
    start = next(i for i, line in enumerate(lines) if line.startswith("def "))
    return textwrap.dedent("\n".join(lines[start + 1:])).strip()


def signature(f) -> str:
    return ", ".join(inspect.signature(f).parameters)


@formula("low-pass", "How much of each frequency a low-pass filter lets through", "SciPy, `scipy.signal.freqs`",
         {"w": positive(8)}, tol=4, link=sp("signal/_filter_design.py", 245))
def low_pass(w):
    s = 1j * w
    return np.abs(1 / (1 + s))


@formula("roots-of-unity", "Points spread evenly on a circle", "a textbook; the angles of `scipy.signal.czt`",
         {"n": number(5.0)}, whole=4)
def roots_of_unity(n):
    k = np.arange(n)
    return np.exp(2j * np.pi * k / n)


@formula("fourier-by-definition", "A Fourier transform, by its definition", "a textbook",
         {"x": normal(8)}, whole=16)
def fourier_by_definition(x):
    n = np.arange(len(x))
    turns = np.exp(-2j * np.pi * (n[:, None] * n) / len(x))
    return (turns * x).sum(axis=1)


@formula("cross-spectrum", "The cross spectrum of two signals, averaged over windows", "SciPy, `scipy.signal.csd`",
         {"X": complex_normal(6, 5), "Y": complex_normal(6, 5)}, whole=4, link=sp("signal/_spectral_py.py", 934))
def cross_spectrum(X, Y):
    return (np.conj(X) * Y).mean(axis=0)


def build():
    cases, about = [], []
    for item in FORMULAS:
        r = rng("formula/" + item["name"])
        args = {name: make(r) for name, make in item["inputs"].items()}
        with np.errstate(all="ignore"):
            out = item["f"](*[np.array(v, copy=True) for v in args.values()])
        lines = [f"case {item['name']}", f"tol {item['tol']}"] + ([f"whole {item['whole']}"] if item["whole"] else [])
        lines += [f"in {name} {array_text(value)}" for name, value in args.items()]
        lines.append(f"out {array_text(out)}")
        cases.extend(lines)
        about.append({"name": item["name"], "title": item["title"], "source": item["source"],
                      "link": item["link"], "arguments": signature(item["f"]), "numpy": body(item["f"]),
                      "tol": item["tol"]})
    module = "\n".join([
        "## NumPy's values for the formulas of formulas/formulas.nim: written by tools/formulas.py,",
        "## do not edit. The text is in the referee's format (tools/referee.nim).",
        'const formulaCases* = """',
        f"nimarray-reference {FORMAT}",
        f"numpy {np.__version__}",
        "function formulas",
        *cases, '"""', ""])
    data = {"about": "The formulas of formulas/formulas.nim as NumPy writes them: written by tools/formulas.py, do not edit.",
            "numpy": np.__version__, "scikit_learn_commit": SKLEARN, "scipy_commit": SCIPY, "formulas": about}
    return {ROOT / "reference" / "formulas.nim": module,
            ROOT / "formulas" / "formulas.json": json.dumps(data, indent=1) + "\n"}


def main() -> int:
    check = "--check" in sys.argv[1:]
    pinned = pinned_numpy()
    if np.__version__ != pinned:
        print(f"ERROR reference/PIN says NumPy {pinned}, this is NumPy {np.__version__}")
        return 1
    stale = 0
    for path, text in build().items():
        old = path.read_text() if path.exists() else None
        if old != text:
            stale += 1
            if check:
                print(f"ERROR {path.relative_to(ROOT)} is not what NumPy {pinned} says")
            else:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(text)
    verb = "differ" if check else "written"
    print(f"formulas: NumPy {pinned}, {len(FORMULAS)} formulas, {stale} files {verb}")
    return 1 if check and stale else 0


if __name__ == "__main__":
    sys.exit(main())
