# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1"]
# ///
# What SciPy's L-BFGS-B says when the function has no number at some places. Writes no_number.json.
import json, pathlib, warnings
import numpy as np
from scipy.optimize import minimize

warnings.filterwarnings("ignore")
rows = []
for where, beyond in [("infinity", np.inf), ("NaN", np.nan)]:
    for start in ([10.0], [30.0, 2.0]):
        looks = []

        def f(x):
            looks.append([float(v) for v in x])
            return np.sum(x - np.log(x)) if np.all(x > 0) else beyond, 1 - 1 / x

        r = minimize(f, np.array(start), jac=True, method="L-BFGS-B")
        rows.append(dict(beyond=where, start=start, x=[float(v) for v in r.x], fun=str(float(r.fun)), success=bool(r.success),
                         message=r.message, steps=int(r.nit), looks=len(looks), places=looks if len(start) == 1 else []))
r = minimize(lambda x: ((1 - x[0]) ** 2 + 100 * (x[1] - x[0] ** 2) ** 2,
                        np.array([-2 * (1 - x[0]) - 400 * x[0] * (x[1] - x[0] ** 2), 200 * (x[1] - x[0] ** 2)])),
             np.array([-1.2, 1.0]), jac=True, method="L-BFGS-B", options={"maxls": 1})
back = dict(x=[float(v) for v in r.x], fun=float(r.fun), message=r.message)
r = minimize(lambda x: np.nan, np.array([1.3, 0.7, 0.8, 1.9, 1.2]), method="l-bfgs-b")      # the example of 2016
nelson = dict(success=bool(r.success), message=r.message)
pathlib.Path(__file__).with_name("no_number.json").write_text(json.dumps(dict(
    about="SciPy 1.18.1's answers where a function has no number, and after it gives up; written by no_number.py", rows=rows, back=back, nelson=nelson), indent=1) + "\n")
