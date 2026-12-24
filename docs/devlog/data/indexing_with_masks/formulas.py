# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""The formulas of the post in NumPy: runs each one, writes its values for the Nim side
(numpy_values.nim) and its text for the page (formulas.json).

    uv run formulas.py
"""
import inspect, json, textwrap
from pathlib import Path
import numpy as np

here = Path(__file__).parent
SK = "https://github.com/scikit-learn/scikit-learn/blob/d7914e80432c3d0ae44911ab67b4aeb0e3c2d391/sklearn/"
SP = "https://github.com/scipy/scipy/blob/4164158619ac4514cef8d6a63367625d870ba4bd/scipy/"
formulas = []


def formula(title, source, link, *arguments):
    def keep(f):
        formulas.append((f.__name__.replace("_", "-"), title, source, link, arguments, f))
        return f
    return keep


r = np.random.RandomState(0)
M = np.round(r.randn(4, 3), 3)
C = np.round(M.T @ M, 3)
P = np.array([[0.7, 0.2, 0.1], [0.1, 0.8, 0.1], [0.3, 0.3, 0.4], [0.25, 0.5, 0.25]])
y = np.array([0, 1, 2, 1])
w = np.array([0.5, 0.0, 2.0])
x = np.array([1.5, -0.5, 0.0, -2.0, 0.25])
gaps = np.array([1.0, np.nan, 3.0, np.inf, 5.5])
grid = np.arange(24.0).reshape(2, 3, 4) ** 2


@formula("Small values set to zero", "scikit-learn, `_nmf.py`", SK + "decomposition/_nmf.py#L346", np.abs(M), np.array(0.5))
def floor_small(W, eps):
    W[W < eps] = 0
    return W


@formula("Small values set to zero, as a choice", "the same, without a write", "", np.abs(M), np.array(0.5))
def floor_small_recorded(W, eps):
    return np.where(W < eps, 0, W)


@formula("The step sizes of t-SNE", "scikit-learn, `_t_sne.py`", SK + "manifold/_t_sne.py#L402", np.ones(5), x, x[::-1].copy())
def step_gains(gains, update, grad):
    inc = update * grad < 0.0
    dec = np.invert(inc)
    gains[inc] += 0.2
    gains[dec] *= 0.8
    return gains


@formula("A function in two branches", "scikit-learn, `_data.py`, simplified", SK + "preprocessing/_data.py#L3595", x)
def two_branches(x):
    out = np.zeros_like(x)
    pos = x >= 0
    out[pos] = np.exp(x[pos]) - 1
    out[~pos] = 1 - np.exp(-x[~pos])
    return out


@formula("A function in two branches, as a choice", "the same, without a mask between the brackets", "", x)
def two_branches_recorded(x):
    return np.where(x >= 0, np.exp(x) - 1, 1 - np.exp(-x))


@formula("The mean of what is finite", "NumPy's user guide, its `x[~np.isnan(x)]`", "https://numpy.org/doc/stable/user/basics.indexing.html#boolean-array-indexing", gaps)
def mean_of_finite(x):
    return np.mean(x[np.isfinite(x)])


@formula("The mean of what is finite, as a choice", "the same, without a shorter array", "", gaps)
def mean_of_finite_recorded(x):
    ok = np.isfinite(x)
    return np.sum(np.where(ok, x, 0)) / np.count_nonzero(ok)


@formula("The mean of one class", "scikit-learn, `discriminant_analysis.py`", SK + "discriminant_analysis.py#L122", M, y)
def class_mean(X, y):
    return np.mean(X[y == 1], axis=0)


@formula("Only the bins in use", "scikit-learn, `calibration.py`", SK + "calibration.py#L1479", np.array([1.0, 0.0, 3.0, 0.0]), np.array([4.0, 0.0, 4.0, 5.0]))
def bins_in_use(hits, total):
    used = total != 0
    return hits[used] / total[used]


@formula("Eigenvectors without the null space", "scikit-learn, `_kernel_pca.py`", SK + "decomposition/_kernel_pca.py#L374", C, w)
def drop_null_space(V, w):
    return V[:, w > 0]


@formula("Eigenvectors by falling eigenvalue", "scikit-learn, `discriminant_analysis.py`", SK + "discriminant_analysis.py#L561", C, w)
def sort_eigenvectors(V, w):
    return V[:, np.argsort(w)[::-1]]


@formula("From codes back to labels", "scikit-learn, `_label_propagation.py`", SK + "semi_supervised/_label_propagation.py#L336", np.array([10, 20, 30]), y)
def decode_labels(classes, codes):
    return classes[codes]


@formula("Some columns, in an order", "the plain form", "", M)
def some_columns(X):
    return X[:, [2, 0]]


@formula("The covariance of some variables", "SciPy, `_multivariate.py`", SP + "stats/_multivariate.py#L951", C, np.array([2, 0]))
def marginal_covariance(C, dims):
    return C[np.ix_(dims, dims)]


@formula("The cross-entropy of a classifier", "the textbook form", "", P, y)
def cross_entropy(P, y):
    return -np.mean(np.log(P[np.arange(len(P)), y]))


@formula("One 1 per row", "scikit-learn, `mixture/_base.py`", SK + "mixture/_base.py#L128", P, y)
def responsibilities(R, y):
    R = np.zeros_like(R)
    R[np.arange(len(R)), y] = 1
    return R


@formula("Steps along the last axis", "SciPy, `_quantile.py`", SP + "stats/_quantile.py#L485", grid)
def last_axis_steps(w):
    return w[..., 1:] - w[..., :-1]


@formula("A new axis at the end", "SciPy, `_bary_rational.py`", SP + "interpolate/_bary_rational.py#L112", grid)
def columns_of_points(x):
    return x[..., None] * np.array([1.0, 10.0])


@formula("The analytic signal", "SciPy, `_signaltools.py`", SP + "signal/_signaltools.py#L2633", grid)
def analytic_signal(Xf):
    n = Xf.shape[-1]
    Xf[..., 1: n // 2] *= 2.0
    Xf[..., n // 2 + 1:] = 0.0
    return Xf


def number(v):
    if np.isnan(v): return "NaN"
    if np.isinf(v): return "Inf" if v > 0 else "NegInf"
    return repr(float(v))


def numbers(a):
    a = np.asarray(a)
    whole = a.dtype.kind in "iu"
    shape = f"@[{', '.join(str(n) for n in a.shape)}]" if a.ndim else "newSeq[int](0)"
    f = "newSeq[float](0)" if whole else f"@[{', '.join(number(v) for v in a.ravel())}]"
    i = f"@[{', '.join(str(int(v)) for v in a.ravel())}]" if whole else "newSeq[int](0)"
    return f"Numbers(whole: {str(whole).lower()}, shape: {shape}, f: {f}, i: {i})"


lines = ["## NumPy's values for the formulas of the post. Written by formulas.py: do not edit.",
         "type", "  Numbers* = object", "    whole*: bool", "    shape*: seq[int]", "    f*: seq[float]", "    i*: seq[int]",
         "  Case* = object", "    name*: string", "    arguments*: seq[Numbers]", "    answer*: Numbers", "",
         "proc cases*(): seq[Case] =", "  ## Every formula with its arguments and NumPy's answer.", "  result = @[]"]
about = []
for name, title, source, link, arguments, f in formulas:
    answer = f(*[np.array(a) for a in arguments])
    lines.append(f'  result.add Case(name: "{name}", arguments: @[')
    lines.append(",\n".join("    " + numbers(a) for a in arguments) + "],")
    lines.append(f"    answer: {numbers(answer)})")
    body = textwrap.dedent("\n".join(inspect.getsource(f).split("\ndef ")[1].split("\n")[1:])).strip()
    about.append({"name": name, "title": title, "source": source, "link": link, "numpy": body})
(here / "numpy_values.nim").write_text("\n".join(lines) + "\n")
(here / "formulas.json").write_text(json.dumps({"about": "The formulas of the post as NumPy writes them, written by formulas.py.", "numpy": np.__version__, "formulas": about}, indent=1) + "\n")
print(len(about), "formulas")
