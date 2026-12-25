# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1"]
# ///
# The same as speed.nim with SciPy: a step of L-BFGS-B, without the time spent in the function.
import time
import numpy as np
from scipy.optimize import minimize

for n, times in ((4, 200), (650, 100), (100_000, 2)):
    scale, best = np.exp(np.linspace(0, 6, n)), np.inf
    for _ in range(times):
        inside = 0.0

        def f(x):
            global inside
            start = time.perf_counter()
            z = x * scale
            answer = float(np.sum(np.logaddexp(z, -z) / scale + 0.005 * x * x)), np.tanh(z) + 0.01 * x
            inside += time.perf_counter() - start
            return answer

        start = time.perf_counter()
        r = minimize(f, np.ones(n), jac=True, method="L-BFGS-B", options=dict(gtol=0, ftol=0, maxiter=40))
        best = min(best, (time.perf_counter() - start - inside) / r.nit * 1e6)
    print(f"coefficients | {n} | {best:.1f}")
