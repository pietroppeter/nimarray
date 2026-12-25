# Where scikit-learn's logistic regression stops, how far from the lowest point, and how far a machine,
# a tolerance and another optimiser move it. Writes stop.json. About a minute.
import json, os, subprocess, sys, warnings
if "machine" not in sys.argv: os.environ["OPENBLAS_NUM_THREADS"] = "1"       # the fits below run four at a time
import numpy as np
from fits import EPS, cases, centred, halving, lbfgs, learn, loss_gradient, lowest

warnings.filterwarnings("ignore")


def scipys(f, x, gtol, ftol, m=10, maxiter=3000, maxls=50):
    from scipy.optimize import minimize
    path = []
    r = minimize(f, x, method="L-BFGS-B", jac=True, callback=lambda xk: path.append(xk.copy()),
                 options=dict(gtol=gtol, ftol=ftol, maxiter=maxiter, maxls=maxls, maxcor=m, maxfun=10 ** 7))
    why = "slope" if "GRAD" in r.message or "PGTOL" in r.message.upper() else "loss" if "REDUCTION" in r.message.upper() else r.message
    return r.x, r.fun, r.jac, r.nit, r.nfev, why, path


def apart(a, b): return float(np.max(np.abs(np.asarray(a, np.longdouble) - b)))


if len(sys.argv) > 1 and sys.argv[1] == "machine":      # one machine: the fits, as hexadecimal
    out = {}
    for id, _, X, y, C in cases():
        for tol in (1e-4, 1e-8):
            w, k = learn(X, y, C, tol, 100 if tol == 1e-4 else 3000)
            out[f"{id}|{tol}"] = [k, [float(v).hex() for v in w]]
    print(json.dumps(out)); sys.exit()

machines = {
    "as it is": {},
    "AVX2": dict(OPENBLAS_CORETYPE="Haswell", NPY_DISABLE_CPU_FEATURES="AVX512F AVX512CD AVX512_SKX AVX512_CLX AVX512_CNL AVX512_ICL AVX512_SPR"),
    "SSE": dict(OPENBLAS_CORETYPE="Nehalem", NPY_DISABLE_CPU_FEATURES="AVX2 FMA3 AVX512F AVX512CD AVX512_SKX AVX512_CLX AVX512_CNL AVX512_ICL AVX512_SPR"),
    "one thread": dict(OPENBLAS_NUM_THREADS="1", OMP_NUM_THREADS="1"),
}
running = {k: subprocess.Popen([sys.executable, __file__, "machine"], env={**{k: x for k, x in os.environ.items() if k != "OPENBLAS_NUM_THREADS"}, **v}, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
           for k, v in machines.items()}
answers = {}
for k, p in running.items():
    o, e = p.communicate()
    assert p.returncode == 0, e
    answers[k] = json.loads(o)

def measure(which):
    id, about, X, y, C = cases()[which]
    f, size = loss_gradient(X, y, C)
    best, bestLoss, reach = lowest(X, y, C)
    big = float(np.max(np.abs(best)))
    row = dict(id=id, about=about, rows=X.shape[0], coefficients=size, C=C, largest=big, reach=reach, lowest_loss=bestLoss)
    w, k = learn(X, y, C)
    v, g = f(w)
    row["sklearn"] = dict(steps=k, slope=float(np.max(np.abs(g))), above=float(v - bestLoss), off=apart(w, best))
    def right(w):
        K = size // (X.shape[1] + 1)
        if K == 1: return (X @ w[:-1] + w[-1] > 0).astype(float)
        W = np.asarray(w, float).reshape((K, -1), order="F")
        return np.argmax(X @ W[:, :-1].T + W[:, -1], axis=1).astype(float)
    row["sklearn"]["other_predictions"] = int(np.sum(right(w) != right(best.astype(float))))
    row["machines"] = {str(tol): dict(
        steps=[answers[m][f"{id}|{tol}"][0] for m in machines],
        apart=max(apart([float.fromhex(h) for h in answers[a][f"{id}|{tol}"][1]], [float.fromhex(h) for h in answers[b][f"{id}|{tol}"][1]]) for a in machines for b in machines))
        for tol in (1e-4, 1e-8)}
    row["tols"] = []
    for tol in (1e-2, 1e-4, 1e-6, 1e-8, 1e-10, 0.0):
        for rule, ftol in (("as scikit-learn", 64 * EPS), ("slope only", 0.0)):
            if tol == 0.0 and rule == "slope only": continue
            x0 = np.zeros(size)
            a = scipys(f, x0, tol, ftol)
            t = lbfgs(f, x0, gtol=tol, ftol=ftol if ftol else -1.0, maxiter=3000, path=(p := []))
            h = lbfgs(f, x0, search=halving, gtol=tol, ftol=ftol if ftol else -1.0, maxiter=3000)
            both = min(len(a[6]), len(p))
            row["tols"].append(dict(tol=tol, rule=rule,
                scipy=dict(steps=a[3], calls=a[4], why=a[5], slope=float(np.max(np.abs(a[2]))), above=float(f(a[0])[0] - bestLoss), off=apart(centred(a[0], y), best)),
                loops=dict(steps=t[3], calls=t[4], why=t[5], off=apart(centred(t[0], y), best), from_scipy=apart(centred(t[0], y), centred(a[0], y)),
                           worst_on_path=max(apart(a[6][i], p[i]) for i in range(both)) if both else 0.0),
                halving=dict(steps=h[3], calls=h[4], why=h[5], off=apart(centred(h[0], y), best), from_scipy=apart(centred(h[0], y), centred(a[0], y)))))
    s = row["sklearn"]
    lines = [f"{id}: largest {big:.3g} reach {reach:.3g} | sklearn {s} \n  machines {row['machines']}"]
    for t in row["tols"]:
        lines.append("  %-7g %-15s scipy %4d %-6s off %.1e | loops %4d %-6s off %.1e from scipy %.1e (on the path %.0e) | halving %4d %-6s off %.1e" % (
            t["tol"], t["rule"], t["scipy"]["steps"], t["scipy"]["why"][:6], t["scipy"]["off"], t["loops"]["steps"], t["loops"]["why"], t["loops"]["off"], t["loops"]["from_scipy"], t["loops"]["worst_on_path"], t["halving"]["steps"], t["halving"]["why"], t["halving"]["off"]))
    return row, "\n".join(lines)

import multiprocessing
with multiprocessing.get_context("fork").Pool(4) as pool:          # the biggest first
    done = dict(zip(order := [7, 8, 5, 6, 3, 2, 1, 4, 0], pool.imap(measure, order)))
for i in range(9): print("\n" + done[i][1])
rows = [done[i][0] for i in range(9)]
json.dump(dict(about="Written by stop.py: where L-BFGS stops on nine logistic regressions.", rows=rows), open("stop.json", "w"), indent=1)
