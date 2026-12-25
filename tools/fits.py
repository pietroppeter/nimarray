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
import scipy.optimize
import scipy.special
import sklearn
from sklearn._loss.loss import HalfBinomialLoss, HalfMultinomialLoss
from sklearn.linear_model import LogisticRegression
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
# writing: where each file goes, the constant it exports, what it holds

FILES = [("scikit_learn/logistic_regression.nim", "logisticRegressionCases", "scikit-learn's logistic regression", regression_cases),
         ("scipy/optimize.nim", "optimizeCases", "SciPy's L-BFGS-B on functions whose lowest point is known", optimize_cases),
         ("scipy/special.nim", "specialCases", "scipy.special: the functions a logistic regression stands on", special_cases)]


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
