# Writes expected.nim: what scikit-learn answers for the fits that check.nim makes, and the lowest points.
import warnings
import numpy as np
from fits import cases, learn, lowest

warnings.filterwarnings("ignore")
fmt = lambda v: "@[" + ", ".join(repr(float(x)) for x in v) + "]"
out = ["## scikit-learn 1.10.0's logistic regressions on the data of fits.py, and the lowest point of each loss,",
       "## for check.nim. Written by expected.py.", "", "type Expected* = object", "  name*: string", "  tol*: float",
       "  steps*: int", "  coef*, lowest*: seq[float]", "  reach*: float", "", "const answers* = ["]
for id, _, X, y, C in cases()[:6]:
    best, _, reach = lowest(X, y, C)
    for tol in (1e-4, 1e-8):
        w, k = learn(X, y, C, tol)
        out.append(f"  Expected(name: \"{id}\", tol: {tol!r}, steps: {k}, coef: {fmt(w)},\n    lowest: {fmt(best)}, reach: {reach!r}),")
from scipy.optimize import minimize
rosen = lambda x: ((1 - x[0]) ** 2 + 100 * (x[1] - x[0] ** 2) ** 2, np.array([-2 * (1 - x[0]) - 400 * x[0] * (x[1] - x[0] ** 2), 200 * (x[1] - x[0] ** 2)]))
path = []
r = minimize(rosen, np.array([-1.2, 1.0]), method="L-BFGS-B", jac=True, options=dict(gtol=1e-6, ftol=64 * np.finfo(float).eps, maxls=50), callback=lambda x: path.append(x.copy()))
out += ["]", "", "## Every step of SciPy's L-BFGS-B in Rosenbrock's valley, from (-1.2, 1), and how often it looked.",
        f"const valleyCalls* = {r.nfev}", "const valley* = ["] + [f"  ({float(a)!r}, {float(b)!r})," for a, b in path] + ["]"]
open("expected.nim", "w").write("\n".join(out) + "\n")
print(r.message, r.nit, r.nfev)
