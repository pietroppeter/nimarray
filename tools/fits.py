# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1", "scikit-learn==1.10.0", "mpmath==1.4.1"]
# ///
"""scikit-learn's and SciPy's answers: whole programs, at the versions of reference/PIN.

    uv run tools/fits.py            write reference/scikit_learn/ and reference/scipy/
    uv run tools/fits.py --check    fail if the committed files are not what they say now
    uv run tools/fits.py --print    print the files as JSON, and write nothing

tools/reference.py asks NumPy for one function at a time, and one call has one answer. A fit has
several: the coefficients, the loss, the number of steps. So a case here has one `answer` line for
each, by name, and ends with `end`; the rest of the format is the referee's (tools/referee.nim).

An optimiser stops when it is close enough, not when it is there. So a fit is kept with two sets of
numbers: where scikit-learn stopped (`coef`, `intercept`, `loss`, `steps`), and the lowest point
itself (`lowestCoef`, `lowestIntercept`, `lowestLoss`), found by Newton's method with 50 digits and
rounded once at the end. `closeCoef`, `closeIntercept`, `closeLoss` and `closeSteps` are scikit-learn again,
with `tol` 1e-8. No case says how close a fit must be: whoever compares says it. Two answers help:
`stop` is why scikit-learn stopped (slope, loss or steps), with the largest slope there in `slopeLeft`;
and `reach` turns a slope into a distance: near the lowest point, a fit whose largest slope is s has no
coefficient farther from it than about `reach` times s.

To add a piece of SciPy or of scikit-learn: write a function that returns the text of its cases, and
put it in FILES at the end. The post *Two answers for every fit* explains the choices.

CI never runs this script (decision 0004): the files are committed. Rerun it when the pin moves or
a case is added.
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
import warnings

# The last bits of a matrix product and of an `exp` change with the processor. These settings ask
# every x86-64 machine of the last ten years for the same instructions, so the same files come out.
SAME = {"OPENBLAS_CORETYPE": "Haswell", "OPENBLAS_NUM_THREADS": "1", "OMP_NUM_THREADS": "1",
        "NPY_DISABLE_CPU_FEATURES": "X86_V4 AVX512_ICL AVX512_SPR"}

if __name__ == "__main__" and "--as-it-is" not in sys.argv and any(os.environ.get(k) != v for k, v in SAME.items()):
    sys.exit(subprocess.run([sys.executable, *sys.argv], env=os.environ | SAME).returncode)

import mpmath
import numpy as np
import scipy
import scipy.linalg
import scipy.optimize
import scipy.optimize.elementwise
import scipy.special
import sklearn
from sklearn._loss.loss import HalfBinomialLoss, HalfMultinomialLoss
from sklearn.decomposition import PCA
from sklearn.linear_model import LinearRegression, LogisticRegression
from sklearn.linear_model._linear_loss import LinearModelLoss

from reference import FORMAT, ROOT, argument_text, array_text

mpmath.mp.dps = 50


def pinned(key: str) -> str:
    for line in (ROOT / "reference" / "PIN").read_text().splitlines():
        if line.startswith(key + "="):
            return line.split("=", 1)[1].strip()
    raise SystemExit(f"ERROR reference/PIN has no {key} line")


def program(name: str, given: dict, answers: dict) -> list[str]:
    """A case with several answers."""
    return ([f"case {name}"] + [argument_text(k, v) for k, v in given.items()]
            + [f"answer {k} str {v}" if isinstance(v, str) else f"answer {k} {array_text(v)}" for k, v in answers.items()]
            + ["end"])


def call(name: str, tol: int, given: dict, answer) -> list[str]:
    """A case with one answer, as tools/reference.py writes it."""
    return [f"case {name}", f"tol {tol}"] + [argument_text(k, v) for k, v in given.items()] + [f"out {array_text(answer)}"]


# ---------------------------------------------------------------------------------------------
# a logistic regression

# name, seed, rows, columns, the labels, and what differs from scikit-learn's defaults
REGRESSIONS = [
    ("two-classes", 1, 40, 3, [0, 1], {}),
    ("no-intercept", 2, 40, 3, [0, 1], {"fit_intercept": False}),
    ("weak-penalty", 3, 40, 3, [0, 1], {"alpha": 0.01}),
    ("strong-penalty", 4, 40, 3, [0, 1], {"alpha": 100.0}),
    ("no-penalty", 5, 60, 2, [0, 1], {"alpha": 0.0}),
    ("uneven-columns", 6, 40, 3, [0, 1], {}),
    ("three-classes", 7, 45, 3, [10, 20, 30], {}),
    ("three-classes-no-intercept", 8, 45, 3, [10, 20, 30], {"fit_intercept": False}),
    ("three-steps", 1, 40, 3, [0, 1], {"max_iter": 3}),
]


def data(name, seed, n, d, labels):
    """The rows, their classes and five new rows, from NumPy's legacy generator: nimarray's
    `randomState(seed)` draws the same numbers. Only sums, products and comparisons, so that
    every machine makes the same data."""
    r = np.random.RandomState(seed)
    X = r.random_sample((n, d)) * 4 - 2
    k = 1 if len(labels) == 2 else len(labels)
    slopes = r.random_sample((d, k)) * 4 - 2
    score = X @ slopes + (r.random_sample((n, k)) * 6 - 3)      # the noise is what makes classes overlap
    at = score[:, 0] > 0 if k == 1 else np.argmax(score, axis=1)
    y = np.array(labels, dtype=np.int64)[at.astype(np.int64)]
    new = r.random_sample((5, d)) * 4 - 2
    if name == "uneven-columns":
        X, new = X * [1.0, 100.0, 0.01], new * [1.0, 100.0, 0.01]
    return X, y, new


def lowest_point(X, Y, alpha, intercept, two):
    """The coefficients where the loss is lowest, by Newton's method with 50 digits. `Y` is a column
    of 0 and 1 for two classes, one column per class otherwise. Returns (coefficients, loss, reach):
    the coefficients with one row per column of `Y` and the intercept last, and the largest sum of a row,
    without signs, of the inverse of the second derivatives there."""
    mp = mpmath.mp
    n, k = X.shape[0], Y.shape[1]
    rows = [[mp.mpf(float(v)) for v in row] + ([mp.mpf(1)] if intercept else []) for row in X]
    want = [[int(v) for v in row] for row in Y]
    d, p = X.shape[1], len(rows[0])
    penalty = mp.mpf(alpha) / n

    def look(w, slopes=True):
        loss = penalty / 2 * sum(w[c * p + j] ** 2 for c in range(k) for j in range(d))
        grad, hess = mp.zeros(k * p, 1), mp.zeros(k * p, k * p)
        for x, t in zip(rows, want):
            z = [mp.fsum(w[c * p + j] * x[j] for j in range(p)) for c in range(k)]
            e = [mp.exp(v) for v in z]
            total = mp.fsum(e) + (1 if two else 0)
            q = [v / total for v in e]
            loss += (mp.log(total) - sum(z[c] for c in range(k) if t[c])) / n
            if not slopes:
                continue
            for a in range(k):
                for i in range(p):
                    grad[a * p + i] += (q[a] - t[a]) * x[i] / n
                    for b in range(k):
                        s = q[a] * ((1 if a == b else 0) - q[b]) / n
                        for j in range(p):
                            hess[a * p + i, b * p + j] += s * x[i] * x[j]
        for c in range(k):
            for j in range(d):
                grad[c * p + j] += penalty * w[c * p + j]
                hess[c * p + j, c * p + j] += penalty
        if not two and intercept:     # adding a number to every intercept changes nothing: ask for sum zero
            for a in range(k):
                for b in range(k):
                    hess[a * p + d, b * p + d] += 1
        return loss, grad, hess

    w = mp.zeros(k * p, 1)
    for _ in range(100):
        loss, grad, hess = look(w)
        far = max(abs(g) for g in grad)
        if far < mp.mpf(10) ** -30:
            back = mp.inverse(hess)
            if not two and intercept:     # take out what the line above that asks for sum zero put in
                for a in range(k):
                    for b in range(k):
                        back[a * p + d, b * p + d] -= mp.mpf(1) / k ** 2
            reach = max(mp.fsum(abs(back[i, j]) for j in range(k * p)) for i in range(k * p))
            return np.array([[float(w[c * p + j]) for j in range(p)] for c in range(k)]), float(loss), float(reach)
        step = mp.lu_solve(hess, grad)
        size = mp.mpf(1)
        while far > 1e-9 and look(w - size * step, False)[0] > loss:     # near the bottom a whole step is right
            size /= 2
        w = w - size * step
    raise SystemExit("ERROR Newton's method did not arrive")


def why(loss_and_slope, start, settings, fit) -> str:
    """Why the optimiser stopped, which scikit-learn does not keep: the same call again, which must give the same fit."""
    got = scipy.optimize.minimize(loss_and_slope, start, method="L-BFGS-B", jac=True, options={
        "maxiter": settings["max_iter"], "maxls": 50, "gtol": settings["tol"], "ftol": 64 * np.finfo(float).eps})
    k = len(fit.coef_)
    w = got.x.reshape((k, -1), order="F")
    assert np.array_equal(w[:, :fit.coef_.shape[1]], fit.coef_) and got.nit == fit.n_iter_[0]
    return {"CONVERGENCE: NORM OF PROJECTED GRADIENT <= PGTOL": "slope",
            "CONVERGENCE: RELATIVE REDUCTION OF F <= FACTR*EPSMCH": "loss",
            "STOP: TOTAL NO. OF ITERATIONS REACHED LIMIT": "steps"}[got.message]


def regression_cases() -> list[str]:
    lines = ["function logisticRegression"]
    for name, seed, n, d, labels, changes in REGRESSIONS:
        X, y, new = data(name, seed, n, d, labels)
        settings = {"alpha": 1.0, "fit_intercept": True, "tol": 1e-4, "max_iter": 100} | changes
        two, intercept = len(labels) == 2, settings["fit_intercept"]
        with warnings.catch_warnings():
            warnings.simplefilter("ignore")      # three-steps is stopped on purpose, and says so
            fit = LogisticRegression(**settings).fit(X, y)
            close = LogisticRegression(**settings | {"tol": 1e-8, "max_iter": 1000}).fit(X, y)
        assert fit.solver_ == "lbfgs" and list(fit.classes_) == labels
        codes = np.searchsorted(fit.classes_, y).astype("float64")
        k = 1 if two else len(labels)
        model = LinearModelLoss(HalfBinomialLoss() if two else HalfMultinomialLoss(n_classes=k), fit_intercept=intercept)
        strength = settings["alpha"] / n

        def loss_and_slope(w):
            """At `w`, a row for each class and the intercept last: what scikit-learn hands to the optimiser."""
            flat = w[0] if two else np.asfortranarray(w)
            loss, slope = model.loss_gradient(flat.copy("K"), X, codes, l2_reg_strength=strength)
            return np.float64(loss), np.atleast_2d(slope)

        def together(f):
            return np.hstack([f.coef_, f.intercept_[:, None]]) if intercept else f.coef_

        loss, left = loss_and_slope(together(fit))
        flat = lambda v: model.loss_gradient(v, X, codes, l2_reg_strength=strength)
        stop = why(flat, np.zeros(k * (d + intercept)), settings, fit)
        # one point that is no answer: the loss and its slope there test the formula without an optimiser
        at = np.array([[(i + 1) * 0.25 * (-1) ** (i + c) for i in range(d + intercept)] for c in range(k)])
        if name == "uneven-columns":
            at = at / ([1.0, 100.0, 0.01] + [1.0] * intercept)
        loss_at, slope_at = loss_and_slope(at)
        Y = codes[:, None] if two else np.eye(k)[codes.astype(int)]
        lowest, lowest_loss, reach = lowest_point(X, Y, settings["alpha"], intercept, two)
        given = {"seed": seed, "X": X, "y": y, "new": new, "alpha": settings["alpha"], "intercept": intercept,
                 "tol": settings["tol"], "maxSteps": settings["max_iter"], "at": at}
        answers = {"lossAt": loss_at, "slopeAt": slope_at, "classes": fit.classes_, "coef": fit.coef_,
                   "intercept": fit.intercept_, "steps": np.int64(fit.n_iter_[0]), "loss": loss,
                   "stop": stop, "slopeLeft": np.float64(np.abs(left).max()),
                   "closeCoef": close.coef_, "closeIntercept": close.intercept_, "closeSteps": np.int64(close.n_iter_[0]),
                   "closeLoss": loss_and_slope(together(close))[0],
                   "probabilities": fit.predict_proba(new), "predictions": fit.predict(new),
                   "lowestCoef": lowest[:, :d], "lowestIntercept": lowest[:, d] if intercept else np.zeros(k),
                   "lowestLoss": np.float64(lowest_loss), "reach": np.float64(reach)}
        lines += program(name, given, answers)
    return lines


# ---------------------------------------------------------------------------------------------
# SciPy: the optimiser on functions whose lowest point is known

def bowl(x):
    """Steep one way and flat the other: 1, 10, 100, 1000 times a square, lowest at 1, 2, 3, 4."""
    c, m = 10.0 ** np.arange(len(x)), np.arange(len(x)) + 1.0
    return np.sum(c * (x - m) ** 2), 2 * c * (x - m)


def rosenbrock(x):
    """A curved valley, lowest at 1, 1, ..., 1: Rosenbrock's function, as SciPy has it."""
    return scipy.optimize.rosen(x), scipy.optimize.rosen_der(x)


def quartic(x):
    """So flat at its bottom, 0, that a small slope is still far away."""
    return np.sum(x ** 4), 4 * x ** 3


def exponentials(x):
    """A wall on one side and a gentle slope on the other: lowest at log(3)."""
    return np.sum(np.exp(x) - 3 * x), np.exp(x) - 3


def waves(x):
    """A wavy bowl: it curves down as often as up, and has many low places."""
    return np.sum(np.sin(x) + x * x / 50), np.cos(x) + x / 25


def barrier(x):
    """x - log(x), lowest at 1. There is nothing at 0 and below: it answers infinity there."""
    with np.errstate(all="ignore"):
        return np.sum(x - np.log(x)) if np.all(x > 0) else np.inf, 1 - 1 / x


def low_places(near):
    """The low places of `waves` nearest to `near`, with 50 digits."""
    return [float(mpmath.findroot(lambda v: mpmath.cos(v) + v / 25, v)) for v in near]


# name, function, start, the lowest point, and what differs from SciPy's defaults
DESCENTS = [("bowl", bowl, [0.0, 0.0, 0.0, 0.0], [1.0, 2.0, 3.0, 4.0], {}),
            ("rosenbrock", rosenbrock, [-1.2, 1.0], [1.0, 1.0], {}),
            ("rosenbrock-ten", rosenbrock, [-1.2, 1.0] * 5, [1.0] * 10, {}),
            ("quartic", quartic, [1.0, 2.0], [0.0, 0.0], {}),
            ("exponentials", exponentials, [-20.0, 8.0], [float(mpmath.log(3))] * 2, {}),
            ("waves", waves, [1.0, 2.0, -9.0, 20.0], low_places([-1.5, 4.5, -7.5, 16.5]), {}),
            ("at-the-bottom", bowl, [1.0, 2.0], [1.0, 2.0], {}),
            ("five-steps", rosenbrock, [-1.2, 1.0], [1.0, 1.0], {"maxiter": 5}),
            ("ten-looks", rosenbrock, [-1.2, 1.0], [1.0, 1.0], {"maxfun": 10}),
            ("two-tries", rosenbrock, [-1.2, 1.0], [1.0, 1.0], {"maxls": 2}),
            ("one-try", rosenbrock, [-1.2, 1.0], [1.0, 1.0], {"maxls": 1}),
            ("barrier", barrier, [10.0], [1.0], {})]


def two_hills(b1, b2):
    g = lambda b: np.sqrt(1 + b * b) - b
    return lambda a: (g(b1) * np.sqrt((1 - a) ** 2 + b2 * b2) + g(b2) * np.sqrt(a * a + b1 * b1),
                      g(b1) * (a - 1) / np.sqrt((1 - a) ** 2 + b2 * b2) + g(b2) * a / np.sqrt(a * a + b1 * b1))


def bumpy(a):
    b, turns = 0.01, 39 * np.pi / 2
    v, s = (1 - a, -1.0) if a <= 1 - b else (a - 1, 1.0) if a >= 1 + b else ((a - 1) ** 2 / (2 * b) + b / 2, (a - 1) / b)
    return v + 2 * (1 - b) / (39 * np.pi) * np.sin(turns * a), s + (1 - b) * np.cos(turns * a)


# the six functions of one variable that Moré and Thuente tried their search on, and two that no search can satisfy
ALONG = [("slow-return", lambda a: (-a / (a * a + 2), (a * a - 2) / (a * a + 2) ** 2)),
         ("flat-start", lambda a: ((a + 0.004) ** 5 - 2 * (a + 0.004) ** 4, 5 * (a + 0.004) ** 4 - 8 * (a + 0.004) ** 3)),
         ("bumpy", bumpy),
         ("two-hills", two_hills(0.001, 0.001)),
         ("hill-on-the-right", two_hills(0.01, 0.001)),
         ("hill-on-the-left", two_hills(0.001, 0.01)),
         ("forever-down", lambda a: (-a, -1.0)),
         ("wrong-slope", lambda a: (a * a + a, -2 * a - 1))]


def search_cases() -> list[str]:
    """One step from 0, whose first look is at 1. The function is stretched by `scale`, so that this is far too short, about right or far
    too long, as in the paper. `looks` is every place SciPy looked at."""
    lines = ["function search"]
    for name, f in ALONG:
        for scale in [1e-3, 1e-1, 10.0, 1e3]:
            looks = []

            def g(x):
                looks.append(float(x[0]))
                v, s = f(scale * x[0])
                return float(v), np.array([scale * s])

            got = scipy.optimize.minimize(g, np.zeros(1), jac=True, method="L-BFGS-B", options={"maxiter": 1, "gtol": 0, "ftol": 0})
            lines += program(f"{name}-{scale:g}", {"scale": scale}, {"looks": np.array(looks), "steps": np.int64(got.nit), "x": got.x})
    return lines


def optimize_cases() -> list[str]:
    """`heights` is the function after each step. SciPy stops at 5 on the barrier, and calls it a success:
    the case is here because ours does not (decision 0075)."""
    lines = ["function lbfgsb"]
    for name, f, start, lowest, changes in DESCENTS:
        heights = []
        got = scipy.optimize.minimize(f, np.array(start), jac=True, method="L-BFGS-B", options=changes,
                                      callback=lambda intermediate_result: heights.append(float(intermediate_result.fun)))
        assert len(heights) == got.nit
        stop = {"CONVERGENCE: NORM OF PROJECTED GRADIENT <= PGTOL": "slope",
                "CONVERGENCE: RELATIVE REDUCTION OF F <= FACTR*EPSMCH": "loss",
                "STOP: TOTAL NO. OF ITERATIONS REACHED LIMIT": "steps",
                "STOP: TOTAL NO. OF F,G EVALUATIONS EXCEEDS LIMIT": "looks", "ABNORMAL: ": "stuck"}[got.message]
        # the value is computed again: when SciPy goes back to where a step started, `fun` is not of `x`
        lines += program(name, {"start": np.array(start)} | changes,
                         {"x": got.x, "value": np.float64(f(got.x)[0]), "steps": np.int64(got.nit),
                          "evaluations": np.int64(got.nfev), "stop": stop, "heights": np.array(heights), "lowest": np.array(lowest)})
    return lines + search_cases()


# ---------------------------------------------------------------------------------------------
# SciPy: the special functions a logistic regression stands on

def special_cases() -> list[str]:
    edges = np.array([0.0, -0.0, 1.0, -1.0, 1e-9, 30.0, -30.0, 40.0, -40.0, 700.0, -700.0, 800.0, -800.0, np.inf, -np.inf, np.nan])
    r = np.random.RandomState(0)
    numbers = r.random_sample(24) * 20 - 10
    rows = r.random_sample((4, 3)) * 20 - 10
    lines = []
    for ours, theirs in [("expit", scipy.special.expit), ("logExpit", scipy.special.log_expit)]:
        lines.append(f"function {ours}")
        lines += call("edges", 4, {"x": edges}, theirs(edges)) + call("numbers", 4, {"x": numbers}, theirs(numbers))
    lines.append("function logsumexp")
    f = scipy.special.logsumexp
    lines += call("all", 4, {"x": numbers}, f(numbers))
    lines += call("rows", 4, {"x": rows, "axis": 1}, f(rows, axis=1))
    lines += call("columns-kept", 4, {"x": rows, "axis": 0, "keepdims": True}, f(rows, axis=0, keepdims=True))
    lines += call("large", 4, {"x": np.array([1000.0, 1000.0, 999.0])}, f(np.array([1000.0, 1000.0, 999.0])))
    lines += call("minus-infinity", 4, {"x": np.array([-np.inf, 0.5])}, f(np.array([-np.inf, 0.5])))
    lines += call("nothing-but-minus-infinity", 4, {"x": np.full(2, -np.inf)}, f(np.full(2, -np.inf)))
    return lines


# ---------------------------------------------------------------------------------------------
# SciPy: many small problems at once, in scipy.optimize.elementwise

# The functions, by the name a case calls them. All but the last two only add, subtract, multiply and
# divide, so every machine gives them the same bits; `exp` and `sin` may differ in the last one.
ELEMENTWISE = {
    "cubic": lambda x, c: x * x * x - 2 * x - c,
    "line": lambda x, c: x - c,
    "bump": lambda x, c: x * x + c,
    "inverse": lambda x, c: 1 / x - c,
    "parabola": lambda x, c: (x - c) * (x - c) + 2,
    "quartic": lambda x, c: x * x * x * x - c * x * x + x,
    "slide": lambda x, c: x * c,
    "kepler": lambda x, M, e: x - e * np.sin(x) - M,
    "chain": lambda x, c: np.exp(x) - c * x,
}


def elementwise_case(search: str, name: str, f: str, places: dict, args=(), stop_after=None, **settings) -> list[str]:
    """One call of `search` (find_root, ...): `places` and `settings` by name, arrays or numbers."""
    call = getattr(scipy.optimize.elementwise, search)
    given = {"f": f} | {k: np.asarray(v) for k, v in places.items()} | {f"arg{i}": np.asarray(a) for i, a in enumerate(args)}
    arrays = [k for k in settings if k in ("xl0", "xr0", "xmin", "xmax", "factor")]
    given |= {k: np.asarray(v) if k in arrays else v for k, v in settings.items()}
    values = [np.asarray(v) for v in places.values()]
    finds = search.startswith("find")
    keywords = {k: np.asarray(v) if k in arrays else v for k, v in settings.items()}
    if finds:
        tolerances = {k: keywords.pop(k) for k in ("xatol", "xrtol", "fatol", "frtol") if k in keywords}
        keywords["tolerances"] = tolerances
        if stop_after is not None:
            given["stopAfter"], seen = stop_after, []

            def callback(res):
                seen.append(res)
                if len(seen) == stop_after:
                    raise StopIteration

            keywords["callback"] = callback
    with np.errstate(all="ignore"):
        got = call(ELEMENTWISE[f], tuple(values), args=args, **keywords) if finds else call(ELEMENTWISE[f], *values, args=args, **keywords)
    answers = {"success": got.success, "status": got.status}
    if finds:
        answers |= {"x": got.x, "fX": got.f_x}
    answers |= {"nfev": got.nfev, "nit": got.nit}
    names = ["left", "right"] if len(got.bracket) == 2 else ["left", "middle", "right"]
    answers |= dict(zip(names, got.bracket)) | {"f" + n.capitalize(): v for n, v in zip(names, got.f_bracket)}
    return program(name, given, answers)


def elementwise_cases() -> list[str]:
    nan, inf = np.nan, np.inf
    r = np.random.RandomState(1)
    lines = ["function findRoot"]

    def root(name, f, left, right, *args, **settings):
        nonlocal lines
        lines += elementwise_case("find_root", name, f, {"left": left, "right": right}, args, **settings)

    several = np.array([[3.0, 4.0, 5.0], [-0.5, 100.0, nan]])       # two with no change of sign, one with a NaN
    root("several", "cubic", 0.0, np.array([[3.0], [4.0]]), several)
    root("one", "cubic", 0.0, 3.0, 5.0)
    root("many", "cubic", r.random_sample(60) * -10 - 3, r.random_sample(60) * 10 + 3, r.random_sample(60) * 8 - 4)
    root("single-precision", "cubic", np.float32(0), np.float32([2, 3, 4]), np.float32([3, 4, 5]))
    root("whole-numbers", "cubic", 0, np.array([2, 3, 4]), np.array([3, 4, 5]))
    root("backwards", "cubic", np.array([3.0, 4.0]), 0.0, 5.0)
    root("already-there", "line", np.array([1.0, 0.0, 2.0]), np.array([2.0, 2.0, 2.0]), np.array([1.0, 2.0, 2.0]))
    root("infinite-places", "line", np.array([-inf, 0.0, nan]), np.array([1.0, inf, 1.0]), 0.5)
    root("a-jump", "inverse", np.array([-1.0, -3.0]), np.array([2.0, 1.0]), 0.0)
    root("far-apart", "cubic", -1e100, 1e100, np.array([1.0, 1e10]))
    root("four-steps", "cubic", 0.0, 4.0, np.array([3.0, 4.0, 5.0]), maxiter=4)
    root("no-steps", "cubic", 0.0, 2.0, np.array([3.0, 4.0, 5.0]), maxiter=0)
    root("loose-in-x", "cubic", 0.0, 4.0, np.array([3.0, 4.5, 5.0]), xatol=1e-3, xrtol=1e-3)
    root("loose-in-f", "cubic", 0.0, 4.0, np.array([3.0, 4.5, 5.0]), fatol=1e-2)
    root("loose-in-f-by-size", "cubic", 0.0, 4.0, np.array([3.0, 4.5, 5.0]), frtol=1e-2)
    root("stopped", "cubic", 0.0, 3.0, np.array([3.0, 4.0, 5.0]), stop_after=5)
    root("nothing", "cubic", np.zeros((0, 2)), 3.0, 5.0)
    root("orbits", "kepler", 0.0, np.pi, np.linspace(0.05, 3.1, 20)[:, None], np.array([0.0167, 0.2056, 0.5, 0.9, 0.967]))
    root("exponentials", "chain", 1.0, 5.0, np.array([3.0, 4.0, 10.0]))

    lines.append("function findMinimum")

    def minimum(name, f, left, middle, right, *args, **settings):
        nonlocal lines
        lines += elementwise_case("find_minimum", name, f, {"left": left, "middle": middle, "right": right}, args, **settings)

    minimum("several", "parabola", -5.0, np.array([[0.0], [1.0]]), 5.0, np.array([1.0, 1.5, 2.0, 7.0, nan]))
    minimum("one", "parabola", 0.0, 0.5, 1.5, 1.0)
    minimum("many", "quartic", 0.0, r.random_sample(60) * 0.5 + 1.2, 4.0, r.random_sample(60) * 4 + 3)
    minimum("single-precision", "quartic", np.float32(0), np.float32(1.4), np.float32(4), np.float32([3, 4, 5]))
    minimum("whole-numbers", "parabola", 0, 3, 9, np.array([2, 3, 4]))
    minimum("out-of-order", "parabola", np.array([5.0, 0.0]), np.array([-5.0, 5.0]), np.array([0.0, -5.0]), 1.0)
    minimum("infinite-places", "parabola", np.array([-inf, 0.0, 0.0]), 1.0, np.array([2.0, inf, nan]), 1.0)
    minimum("already-there", "parabola", 1.0, 1.0, np.array([1.0, 2.0]), 1.0)
    minimum("four-steps", "quartic", 0.0, 1.4, 4.0, np.array([3.0, 4.0, 5.0]), maxiter=4)
    minimum("no-steps", "quartic", 0.0, 1.4, 4.0, np.array([3.0, 4.0, 5.0]), maxiter=0)
    minimum("loose-in-x", "quartic", 0.0, 1.4, 4.0, np.array([3.0, 4.0, 5.0]), xatol=1e-2, xrtol=1e-2)
    minimum("loose-in-f", "quartic", 0.0, 1.4, 4.0, np.array([3.0, 4.0, 5.0]), fatol=1e-3, frtol=1e-3)
    minimum("strict", "quartic", 0.0, 1.4, 4.0, np.array([3.0, 4.0, 5.0]), xatol=0.0, xrtol=0.0, fatol=0.0, frtol=0.0)
    minimum("stopped", "quartic", 0.0, 1.4, 4.0, np.array([3.0, 4.0, 5.0]), stop_after=5)
    minimum("nothing", "parabola", np.zeros((0, 2)), 1.0, 2.0, 1.0)
    minimum("exponentials", "chain", 0.0, 1.0, 5.0, np.array([3.0, 4.0, 10.0]))

    lines.append("function bracketRoot")

    def around_root(name, f, xl0, *args, **settings):
        nonlocal lines
        lines += elementwise_case("bracket_root", name, f, {"xl0": xl0}, args, **settings)

    around_root("several", "cubic", 0.0, np.array([3.0, 4.0, 5.0, 1e6, nan]))
    around_root("one", "cubic", 0.0, 5.0)
    around_root("many", "cubic", r.random_sample(60) * 40 - 20, r.random_sample(60) * 1000 - 500)
    around_root("both-ends", "cubic", np.array([[-1.0], [0.0]]), np.array([3.0, 400.0, -90.0]), xr0=np.array([[0.5], [7.0]]))
    around_root("single-precision", "cubic", np.float32([0, 1]), np.float32(500))
    around_root("whole-numbers", "cubic", np.array([0, 1, 2]), 500)
    around_root("limits", "line", np.array([0.0, 1.0, 2.0]), np.array([[0.1], [3.9], [9.0], [-1.0]]), xmin=-0.5, xmax=4.0)
    around_root("one-limit", "line", np.array([0.0, 1.0]), np.array([[50.0], [-50.0]]), xmin=np.array([-1.0, -100.0]))
    around_root("at-the-limit", "line", 0.0, np.array([1.0, -1.0]), xmin=-1.0, xmax=1.0)
    around_root("other-factors", "line", 0.0, 1000.0, factor=np.array([1.5, 3.0, 10.0]))
    around_root("on-the-root", "line", np.array([1.0, 0.0, 0.5]), 1.0)
    around_root("both-sides", "bump", np.array([-1.0, -0.5, -2.0]), np.array([-4.0, -4.0, -16.0]), xr0=np.array([1.0, 0.5, 1.0]))
    around_root("no-root", "bump", 0.0, np.array([1.0, -100.0]))
    around_root("wrong-start", "line", np.array([0.0, 2.0, -9.0, nan]), 5.0, xr0=1.0, xmin=-5.0)
    around_root("three-steps", "line", 0.0, np.array([5.0, 500.0]), maxiter=3)
    around_root("no-steps", "line", 0.0, np.array([0.5, 500.0]), maxiter=0)
    around_root("nothing", "line", np.zeros((0, 2)), 1.0)
    around_root("exponentials", "chain", np.array([1.0, 2.0]), np.array([3.0, 40.0]))

    lines.append("function bracketMinimum")

    def around_minimum(name, f, xm0, *args, **settings):
        nonlocal lines
        lines += elementwise_case("bracket_minimum", name, f, {"xm0": xm0}, args, **settings)

    around_minimum("several", "parabola", 0.0, np.array([1.0, 1.5, 2.0, -300.0, nan]))
    around_minimum("one", "parabola", 0.0, 1.0)
    around_minimum("many", "parabola", r.random_sample(60) * 40 - 20, r.random_sample(60) * 1000 - 500)
    around_minimum("all-three", "parabola", 0.0, np.array([3.0, 400.0, -90.0]), xl0=-1.0, xr0=np.array([[0.5], [7.0]]))
    around_minimum("left-only", "parabola", 0.0, np.array([3.0, -90.0]), xl0=-3.0)
    around_minimum("single-precision", "parabola", np.float32([0, 1]), np.float32(500))
    around_minimum("whole-numbers", "parabola", np.array([0, 1, 2]), 500)
    around_minimum("limits", "parabola", np.array([0.0, 1.0, 2.0]), np.array([[0.1], [3.9], [9.0], [-1.0]]), xmin=-0.5, xmax=4.0)
    around_minimum("one-limit", "parabola", np.array([0.0, 1.0]), np.array([[50.0], [-50.0]]), xmin=np.array([-1.0, -100.0]))
    around_minimum("other-factors", "parabola", 0.0, 1000.0, factor=np.array([1.5, 3.0, 10.0]))
    around_minimum("no-minimum", "slide", 0.0, np.array([1.0, -1.0, 0.0]))
    around_minimum("wrong-start", "parabola", np.array([0.0, 2.0, -9.0, nan]), 5.0, xl0=-1.0, xr0=1.0, xmin=-5.0)
    around_minimum("three-steps", "parabola", 0.0, np.array([5.0, 500.0]), maxiter=3)
    around_minimum("no-steps", "parabola", 0.0, np.array([0.1, 500.0]), maxiter=0)
    around_minimum("nothing", "parabola", np.zeros((0, 2)), 1.0)
    around_minimum("exponentials", "chain", 0.0, np.array([3.0, 4.0, 1000.0]))
    return lines


# ---------------------------------------------------------------------------------------------
# a triangle, a Cholesky factor, a least squares
#
# Each case has SciPy's answer (`x`), the exact answer rounded once (`exact`), and `reach`: how far, at most, a number of the
# answer moves when every number given moves by a part `e` of itself, divided by `e`. So a good solver is a few roundings
# times `reach` away from `exact`, whatever the table. For a triangle and a Cholesky factor the reach is a number for each number of the answer.


def many_digits(a) -> mpmath.matrix:
    """A table with 120 digits; a row of numbers becomes a column."""
    a = np.asarray(a)
    a = a[:, None] if a.ndim == 1 else a
    m = mpmath.matrix(*a.shape)
    for i, j in np.ndindex(a.shape):
        m[i, j] = mpmath.mpc(complex(a[i, j])) if np.iscomplexobj(a) else mpmath.mpf(float(a[i, j]))
    return m


def rounded(m: mpmath.matrix, like) -> np.ndarray:
    like = np.asarray(like)
    f = complex if np.iscomplexobj(like) else (lambda v: float(mpmath.re(v)))
    return np.array([f(m[i, j]) for i in range(m.rows) for j in range(m.cols)], dtype=like.dtype).reshape(like.shape)


def sizes(m: mpmath.matrix) -> mpmath.matrix:
    return m.apply(abs)


def triangle_solved(t: mpmath.matrix, b: mpmath.matrix) -> mpmath.matrix:
    """The X for which T X = B, by substitution: from the top for a lower triangle, from the bottom for an upper one."""
    n = t.rows
    lower = all(t[i, j] == 0 for i in range(n) for j in range(i + 1, n))
    x = mpmath.matrix(n, b.cols)
    for c in range(b.cols):
        for i in range(n) if lower else range(n - 1, -1, -1):
            x[i, c] = (b[i, c] - mpmath.fsum(t[i, j] * x[j, c] for j in range(n) if j != i)) / t[i, i]
    return x


def triangle_read(a, trans=0, lower=False, unit_diagonal=False) -> mpmath.matrix:
    """What solve_triangular reads of `a`: one half, with ones on the diagonal if asked, turned if asked."""
    t = np.tril(a) if lower else np.triu(a)
    if unit_diagonal:
        np.fill_diagonal(t, 1)
    return many_digits({0: t, 1: t.T, 2: t.conj().T}[trans])


def triangle_case(name: str, a, b, **settings) -> list[str]:
    ours = {"trans": "trans", "lower": "lower", "unit_diagonal": "unitDiagonal"}
    given = {"a": a, "b": b} | {ours[k]: v for k, v in settings.items()}
    try:
        x = scipy.linalg.solve_triangular(a, b, **settings)
    except scipy.linalg.LinAlgError:
        return program(name, given, {"refused": "yes"})
    if x.size == 0:
        return program(name, given, {"x": x, "exact": x, "reach": np.abs(x)})
    t = triangle_read(a, **settings)
    exact = triangle_solved(t, many_digits(b))
    reach = sizes(triangle_solved(t, mpmath.eye(t.rows))) * (sizes(t) * sizes(exact))
    return program(name, given, {"x": x, "exact": rounded(exact, x), "reach": rounded(reach, np.abs(x).astype(float))})


def cholesky_case(name: str, table, b, lower: bool) -> list[str]:
    c, _ = scipy.linalg.cho_factor(table, lower=lower)
    x = scipy.linalg.cho_solve((c, lower), b)
    first, second = triangle_read(c, 0 if lower else 2, lower), triangle_read(c, 2 if lower else 0, lower)
    half = triangle_solved(first, many_digits(b))
    exact = triangle_solved(second, half)
    one = mpmath.eye(first.rows)
    moved = sizes(triangle_solved(first, one)) * (sizes(first) * sizes(half))
    reach = sizes(triangle_solved(second, one)) * (sizes(second) * sizes(exact) + moved)
    return program(name, {"table": table, "c": c, "b": b, "lower": lower},
                   {"x": x, "exact": rounded(exact, x), "reach": rounded(reach, np.abs(x).astype(float))})


def least_squares_case(name: str, a, b, cond=None) -> list[str]:
    given = {"a": a, "b": b} | ({} if cond is None else {"cond": cond})
    x, residues, rank, s = scipy.linalg.lstsq(a, b, cond=cond)
    answers = {"x": x, "residues": residues, "rank": int(rank), "s": s}
    if np.asarray(a).size == 0:
        return program(name, given, answers | {"exact": x, "exactResidues": residues, "reach": 0.0})
    A, B = many_digits(a), many_digits(b)
    wide = A.rows < A.cols
    U, S, V = (mpmath.svd_c if np.iscomplexobj(a) else mpmath.svd_r)(A.H if wide else A)
    if wide:
        U, V = V.H, U.H
    kept = [k for k in range(len(S)) if S[k] > (np.finfo(x.dtype).eps if cond is None else cond) * S[0]]
    assert len(kept) == rank, name
    exact = mpmath.matrix(A.cols, B.cols)
    for k in kept:
        exact += V[k, :].H * (U[:, k].H * B) / S[k]
    left = B - A * exact
    smallest = S[kept[-1]] if kept else mpmath.mpf(1)
    reach = (S[0] * length(exact) + length(B)) / smallest + S[0] * length(left) / smallest ** 2
    exact_residues = residues
    if np.size(residues) and rank == A.cols:
        exact_residues = rounded(mpmath.matrix([mpmath.fsum(abs(left[i, c]) ** 2 for i in range(A.rows)) for c in range(B.cols)]), residues)
    return program(name, given, answers | {"exact": rounded(exact, x), "exactResidues": exact_residues, "reach": float(reach)})


def linalg_cases() -> list[str]:
    with mpmath.workdps(120):
        return linalg_lines()


def linalg_lines() -> list[str]:
    r = np.random.RandomState(4)

    def numbers(*shape, whole=False):
        x = r.random_sample(shape) * 4 - 2
        return np.round(x * 4).astype(np.int64) if whole else x

    def table(n, imaginary=False):
        """Any numbers, with a diagonal away from zero: the half that is not asked for is full of numbers too."""
        a = numbers(n, n) + (1j * numbers(n, n) if imaginary else 0)
        a[np.arange(n), np.arange(n)] = (numbers(n) + 4) * np.where(numbers(n) > 0, 1, -1)
        return a

    lines = ["function solveTriangular"]

    def triangle(*args, **settings):
        nonlocal lines
        lines += triangle_case(*args, **settings)

    scipys = np.array([[3, 0, 0, 0], [2, 1, 0, 0], [1, 0, 1, 0], [1, 1, 1, 1]])
    triangle("scipys-example", scipys, np.array([4, 2, 4, 2]), lower=True)
    triangle("upper", table(5), numbers(5))
    triangle("lower", table(5), numbers(5), lower=True)
    triangle("upper-turned", table(5), numbers(5), trans=1)
    triangle("lower-turned", table(5), numbers(5, 3), trans=1, lower=True)
    triangle("ones-down", table(5), numbers(5, 2), lower=True, unit_diagonal=True)
    triangle("ones-down-and-a-zero", table(4) * (1 - np.eye(4)), numbers(4), unit_diagonal=True)
    triangle("complex", table(4, True), numbers(4) + 1j * numbers(4))
    triangle("complex-turned", table(4, True), numbers(4, 2), trans=1, lower=True)
    triangle("complex-turned-conjugate", table(4, True), numbers(4, 2), trans=2, lower=True)
    triangle("complex-right-side", table(4), numbers(4) + 1j * numbers(4), lower=True)
    triangle("single-precision", table(6).astype(np.float32), numbers(6).astype(np.float32), lower=True)
    triangle("single-and-whole", table(3).astype(np.float32), numbers(3, whole=True))
    triangle("one", np.array([[4.0]]), np.array([[1.0, 2.0]]))
    triangle("nothing", np.zeros((0, 0)), np.zeros(0))
    triangle("no-columns", table(3), np.zeros((3, 0)))
    triangle("seventeen", table(17), numbers(17, 2))
    triangle("fifty", table(50) / 3 + 2 * np.eye(50), numbers(50), lower=True)
    triangle("fifty-and-a-table", table(50) / 3 + 2 * np.eye(50), numbers(50, 3))
    steps = 10.0 ** -np.arange(12)
    triangle("steep-rows", table(12) * steps[:, None], numbers(12), lower=True)
    triangle("steep-columns", table(12) * steps, numbers(12), lower=True)
    triangle("steep-both", table(24) * 10.0 ** -(np.arange(24) % 7)[:, None] * 10.0 ** -(np.arange(24) % 5), numbers(24))
    triangle("wilkinsons", 2 * np.eye(40) - np.ones((40, 40)), np.ones(40))         # each step doubles
    triangle("almost-no-answer", table(20) * (1 - np.eye(20)) + 0.1 * np.eye(20), numbers(20), lower=True)
    broken = table(5)
    broken[2, 2] = 0
    triangle("a-zero-on-the-diagonal", broken, numbers(5))

    lines.append("function choSolve")

    def positive(n, imaginary=False):
        g = numbers(n, n + 1) + (1j * numbers(n, n + 1) if imaginary else 0)
        a = g @ g.conj().T / n
        return (a + a.conj().T) / 2

    for name, a, b, lower in [
            ("lower", positive(4), numbers(4), True), ("upper", positive(4), numbers(4), False),
            ("a-table", positive(6), numbers(6, 3), True), ("complex-lower", positive(4, True), numbers(4), True),
            ("complex-upper", positive(4, True), numbers(4, 2) + 1j * numbers(4, 2), False),
            ("single-precision", positive(5).astype(np.float32), numbers(5).astype(np.float32), True),
            ("thirty-three", positive(33), numbers(33, 2), True),
            ("hilberts", 1 / (np.arange(1.0, 9)[:, None] + np.arange(8.0)), np.ones(8), True)]:
        lines += cholesky_case(name, a, b, lower)

    lines.append("function lstsq")

    def least(*args, **settings):
        nonlocal lines
        lines += least_squares_case(*args, **settings)

    x = np.array([1, 2.5, 3.5, 4, 5, 7, 8.5])
    y = np.array([0.3, 1.1, 1.5, 2.0, 3.2, 6.6, 8.6])
    least("scipys-example", np.stack([np.ones(7), x * x], axis=1), y)
    least("tall", numbers(8, 3), numbers(8))
    least("tall-and-a-table", numbers(8, 3), numbers(8, 2))
    least("square", table(4), numbers(4))
    least("wide", numbers(3, 6), numbers(3))
    least("wide-and-a-table", numbers(3, 6), numbers(3, 2))
    twice = numbers(8, 4, whole=True)
    twice[:, 3] = twice[:, 0] - twice[:, 1]
    least("a-column-too-many", twice, numbers(8, whole=True))
    least("a-row-twice", np.array([[1.0, 2, 3], [1, 2, 3]]), np.array([[1.0, 2.0], [3.0, 2.0]]))
    least("complex", numbers(6, 3) + 1j * numbers(6, 3), numbers(6) + 1j * numbers(6))
    least("complex-wide", numbers(2, 4) + 1j * numbers(2, 4), numbers(2))
    least("single-precision", numbers(9, 3).astype(np.float32), numbers(9).astype(np.float32))
    least("cut", numbers(8, 3) * [1.0, 1.0, 1e-6], numbers(8), cond=1e-3)
    least("not-cut", numbers(8, 3) * [1.0, 1.0, 1e-6], numbers(8))
    least("uneven-columns", numbers(20, 3) * [1.0, 1e6, 1e-4], numbers(20))
    least("a-curve", np.linspace(0, 10, 21)[:, None] ** np.arange(7), numbers(21))
    least("a-perfect-fit", numbers(10, 2, whole=True), np.zeros(10))
    least("sixty-rows", numbers(60, 5), numbers(60, 2))
    least("zeros", np.zeros((3, 2)), numbers(3))
    least("no-rows", np.zeros((0, 2)), np.zeros(0))
    least("no-columns", np.zeros((3, 0)), np.array([1.0, 2.0, 2.0]))
    return lines


# ---------------------------------------------------------------------------------------------
# two models that stand on a decomposition
#
# As above, each answer that can be worked out has an exact one, and a reach. The mean is taken out with 120 digits too, so
# `reach` also counts what a rounding of the mean does.


def centred(a) -> tuple[mpmath.matrix, mpmath.matrix]:
    """The columns less their means, and the means as a row."""
    A = many_digits(a)
    means = mpmath.matrix([[mpmath.fsum(A[:, j]) / A.rows for j in range(A.cols)]])
    return A - mpmath.ones(A.rows, 1) * means, means


def length(m) -> mpmath.mpf:
    return mpmath.sqrt(mpmath.fsum(abs(v) ** 2 for v in m))


def linear_case(name: str, X, y, new, **settings) -> list[str]:
    fit = LinearRegression(**settings).fit(X, y)
    intercept = settings.get("fit_intercept", True)
    A, xmean = centred(X) if intercept else (many_digits(X), mpmath.zeros(1, X.shape[1]))
    B, ymean = centred(y) if intercept else (many_digits(y), mpmath.zeros(1, 1 if y.ndim == 1 else y.shape[1]))
    wide = A.rows < A.cols
    U, S, V = mpmath.svd_r(A.T if wide else A)
    if wide:
        U, V = V.T, U.T
    kept = [k for k in range(len(S)) if S[k] > settings.get("tol", 1e-6) * S[0]]
    assert len(kept) == fit.rank_, name
    coef = mpmath.zeros(A.cols, B.cols)
    for k in kept:
        coef += V[k, :].T * (U[:, k].T * B) / S[k]
    at = ymean - xmean * coef
    size, smallest = length(many_digits(X)), S[kept[-1]]
    reach = (size * length(coef) + length(many_digits(y))) / smallest + size * length(B - A * coef) / smallest ** 2
    answers = {"coef": fit.coef_, "intercept": np.asarray(fit.intercept_, dtype=float), "rank": int(fit.rank_), "singular": fit.singular_,
               "predictions": fit.predict(new), "score": float(fit.score(X, y)),
               "exactCoef": rounded(coef.T, fit.coef_), "exactIntercept": rounded(at, np.asarray(fit.intercept_, dtype=float)) if intercept else 0.0, "reach": float(reach)}
    return program(name, {"X": X, "y": y, "new": new, "fitIntercept": intercept}, answers)


def pca_case(name: str, X, new, **settings) -> list[str]:
    fit = PCA(**settings).fit(X)
    k = fit.n_components_
    A, means = centred(X)
    wide = A.rows < A.cols
    U, S, V = mpmath.svd_r(A.T if wide else A)
    if wide:
        V = U.T
    size = length(many_digits(X))
    by_table = fit._fit_svd_solver == "covariance_eigh"
    spread = [v ** 2 if by_table else v for v in S] + [mpmath.mpf(0)] * (len(S) < A.cols)      # and the directions in which nothing lies
    reach = [(size ** 2 if by_table else size) / min(abs(spread[i] - v) for j, v in enumerate(spread) if j != i) if len(spread) > 1 else mpmath.mpf(1)
             for i in range(k)]
    exact = V[:k, :] if k else mpmath.matrix(0, A.cols)
    for i in range(k):
        largest = max(range(A.cols), key=lambda j: abs(exact[i, j]))
        if exact[i, largest] < 0:
            exact[i, :] = -exact[i, :]
    ours = {"n_components": "nComponents", "whiten": "whiten", "svd_solver": "svdSolver"}
    turned = fit.transform(new)
    answers = {"n": int(k), "solver": fit._fit_svd_solver, "components": fit.components_, "explainedVariance": fit.explained_variance_,
               "explainedVarianceRatio": fit.explained_variance_ratio_, "singularValues": fit.singular_values_, "mean": fit.mean_,
               "noiseVariance": float(fit.noise_variance_), "transformed": turned, "back": fit.inverse_transform(turned),
               "exactComponents": rounded(exact, fit.components_), "exactSingularValues": np.array([float(v) for v in S[:k]]),
               "reach": np.array([float(v) for v in reach])}
    return program(name, {"X": X, "new": new} | {ours[a]: v for a, v in settings.items()}, answers)


def linear_cases() -> list[str]:
    with mpmath.workdps(120):
        r = np.random.RandomState(5)
        numbers = lambda *shape: r.random_sample(shape) * 4 - 2
        lines = ["function linearRegression"]

        def line(name, X, y=None, **settings):
            nonlocal lines
            if y is None:
                y = X @ numbers(X.shape[1]) + 3 + numbers(X.shape[0]) / 4
            lines += linear_case(name, X, y, numbers(4, X.shape[1]) if X.dtype.kind == "f" else X[:4], **settings)

        line("one-column", numbers(12, 1))
        line("three-columns", numbers(30, 3))
        line("no-intercept", numbers(30, 3), fit_intercept=False)
        X = numbers(20, 3)
        line("two-answers", X, X @ numbers(3, 2) + numbers(20, 2) / 4)
        line("two-answers-no-intercept", X, X @ numbers(3, 2) + numbers(20, 2) / 4, fit_intercept=False)
        line("a-column-twice", X[:, [0, 1, 2, 1]])
        line("more-columns-than-rows", numbers(4, 7))
        line("far-from-zero", numbers(25, 2) + [1000.0, -5000.0])
        line("uneven-columns", numbers(25, 3) * [1.0, 1000.0, 0.01])
        line("a-loose-tolerance", numbers(25, 3) * [1.0, 1.0, 0.01], tol=0.1)
        line("whole-numbers", r.randint(-9, 10, (15, 3)), r.randint(-9, 10, 15))
        return lines


def pca_cases() -> list[str]:
    with mpmath.workdps(120):
        r = np.random.RandomState(6)
        numbers = lambda *shape: r.random_sample(shape) * 4 - 2

        def cloud(n, d):
            """Rows that spread more in some directions than in others, away from zero."""
            return numbers(n, d) * (1 + np.arange(d)[::-1]) @ (np.eye(d) + numbers(d, d) / 4) + numbers(d) * 3

        lines = ["function pca"]

        def add(name, X, **settings):
            nonlocal lines
            lines += pca_case(name, X, X[:3] + 0.5, **settings)

        add("all", cloud(20, 4))
        add("two-of-four", cloud(20, 4), n_components=2)
        add("two-of-six-whitened", cloud(25, 6), n_components=2, whiten=True)
        add("most-of-the-spread", cloud(25, 6), n_components=0.9)
        add("tall", cloud(60, 3))                                    # by its table of covariances
        add("tall-by-its-singular-values", cloud(60, 3), svd_solver="full")
        add("tall-two-whitened", cloud(80, 4), n_components=2, whiten=True)
        add("tall-most-of-the-spread", cloud(80, 5), n_components=0.8)
        add("more-columns-than-rows", cloud(6, 9), n_components=4)
        add("small-by-its-covariances", cloud(12, 4), n_components=3, svd_solver="covariance_eigh")
        add("one-column", cloud(9, 1))
        return lines


# ---------------------------------------------------------------------------------------------
# writing: where each file goes, the constant it exports, what it holds

FILES = [("scikit_learn/logistic_regression.nim", "logisticRegressionCases", "scikit-learn's logistic regression", regression_cases),
         ("scikit_learn/linear_regression.nim", "linearRegressionCases", "scikit-learn's linear regression", linear_cases),
         ("scikit_learn/pca.nim", "pcaCases", "scikit-learn's PCA", pca_cases),
         ("scipy/optimize.nim", "optimizeCases", "SciPy's L-BFGS-B on functions whose lowest point is known", optimize_cases),
         ("scipy/elementwise.nim", "elementwiseCases", "scipy.optimize.elementwise: roots, minima and where to look for them", elementwise_cases),
         ("scipy/special.nim", "specialCases", "scipy.special: the functions a logistic regression stands on", special_cases),
         ("scipy/linalg.nim", "linalgCases", "scipy.linalg: a triangle, a Cholesky factor, a least squares", linalg_cases)]


def build() -> dict[str, str]:
    files = {}
    for path, constant, about, cases in FILES:
        files["reference/" + path] = "\n".join([
            f"## {about}: written by tools/fits.py, do not edit.",
            "## The text is in the referee's format (tools/referee.nim).",
            f'const {constant}* = """', f"nimarray-reference {FORMAT}", f"numpy {np.__version__}",
            f"scipy {scipy.__version__}", f"scikit-learn {sklearn.__version__}", *cases(), '"""', ""])
    return files


def main() -> int:
    for key, module in [("NUMPY", np), ("SCIPY", scipy), ("SCIKIT_LEARN", sklearn)]:
        if module.__version__ != pinned(key):
            print(f"ERROR reference/PIN says {key} {pinned(key)}, this is {module.__version__}")
            return 1
    files = build()
    if "--print" in sys.argv:
        print(json.dumps(files))
        return 0
    check, stale = "--check" in sys.argv, 0
    for name, text in files.items():
        path = ROOT / name
        if not path.exists() or path.read_text() != text:
            stale += 1
            if check:
                print(f"ERROR {name} is not what scikit-learn and SciPy say here")
            else:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(text)
    n = sum(text.count("\ncase ") for text in files.values())
    print(f"fits: scikit-learn {sklearn.__version__}, SciPy {scipy.__version__}, {n} cases, {stale} files "
          + ("differ" if check else "written"))
    return 1 if check and stale else 0


if __name__ == "__main__":
    sys.exit(main())
