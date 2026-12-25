# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""Asks NumPy for the eigenvalues and vectors that eigen.nim finds, times it on one thread, and says how
far apart the two are. Writes eigen.json. Run:
nim c -d:danger -o:eigen eigen.nim && nim js -d:nodejs -d:danger -o:eigen.js eigen.nim && uv run eigen.py"""
import json, os, subprocess, time
for name in ("OPENBLAS_NUM_THREADS", "OMP_NUM_THREADS", "MKL_NUM_THREADS"): os.environ[name] = "1"
import numpy as np

here = os.path.dirname(os.path.abspath(__file__))
def sample(n):
    a, seed = np.zeros((n, n)), 42
    for i in range(n):
        for j in range(i + 1):
            seed = seed * 16807 % 2147483647
            a[i, j] = a[j, i] = seed / 2147483647 * 2 - 1
    return a

def ask(*command): return json.loads(subprocess.run(command, capture_output=True, text=True, check=True).stdout)
rows = ask(os.path.join(here, "eigen"))
js = {(r["n"], r["way"]): r for r in ask("node", os.path.join(here, "eigen.js"))}
out = []
for row in rows:
    n = row["n"]; a = sample(n); best = 1e9
    for _ in range(50 if n < 200 else 5):
        t = time.perf_counter(); values, vectors = np.linalg.eigh(a); best = min(best, time.perf_counter() - t)
    new = {"n": n, "way": row["way"], "ms": row["ms"], "js_ms": js[n, row["way"]]["ms"], "numpy_ms": best * 1e3,
           "values_apart": float(np.abs(np.array(row["values"]) - values).max())}
    if row["vectors"]:
        ours = np.array(row["vectors"]).reshape(n, n).T
        signs = np.sign((ours * vectors).sum(axis=0))
        new |= {"other_sign": int((signs < 0).sum()),
                "vectors_apart_after_signs": float(np.abs(ours * signs - vectors).max()),
                "gives_back_a": float(np.abs(ours * np.array(row["values"]) @ ours.T - a).max()),
                "numpy_gives_back_a": float(np.abs(vectors * values @ vectors.T - a).max())}
    out.append(new); print(new)
json.dump({"about": "The eigenvalues and vectors of symmetric tables: eigen.nim beside NumPy on one thread, best of several, in milliseconds. Written by eigen.py.",
           "numpy": np.__version__, "rows": out}, open(os.path.join(here, "eigen.json"), "w"), indent=1)
