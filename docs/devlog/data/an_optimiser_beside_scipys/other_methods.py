# /// script
# requires-python = ">=3.12"
# dependencies = ["scipy==1.18.1"]
# ///
"""SciPy's methods on x - log(x), infinity at 0 and below, from 10. The lowest point is at 1.

Run `uv run other_methods.py`: it writes other_methods.json beside itself. With another SciPy
(`uv run --no-project --with scipy==1.14.1 python other_methods.py --print`) it only prints.
"""
import json
import sys
from pathlib import Path

import numpy as np
import scipy
from scipy.optimize import minimize


def f(x):
    return x[0] - np.log(x[0]) if x[0] > 0 else np.inf


def slope(x):
    return np.array([1 - 1 / x[0]])


rows = []
for method in ("L-BFGS-B", "BFGS", "CG", "SLSQP", "trust-constr", "TNC", "Nelder-Mead", "Powell"):
    given = {} if method in ("Nelder-Mead", "Powell") else {"jac": slope}
    r = minimize(f, [10.0], method=method, **given)
    rows.append({"method": method, "x": float(r.x[0]), "success": bool(r.success), "message": str(r.message)})

told = {"about": "SciPy's methods on x - log(x) from 10, written by other_methods.py", "scipy": scipy.__version__, "rows": rows}
if "--print" in sys.argv:
    print(json.dumps(told, indent=1))
else:
    Path(__file__).with_suffix(".json").write_text(json.dumps(told, indent=1) + "\n")
