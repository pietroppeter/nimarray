# A large system of equations from a photograph: smooth it but keep its edges (each point stays near its value, and near its four neighbours unless there is an edge between).
# One unknown for each point. Solved full, sparse, and with conjugate gradients, where the table is only a product: a sparse one, or four slices. Writes system.json, and the
# numbers system.nim reads into the folder given as an argument. One thread.
import json, os, sys, time
os.environ["OPENBLAS_NUM_THREADS"] = "1"; os.environ["OMP_NUM_THREADS"] = "1"
import numpy as np, scipy.linalg, scipy.sparse as sp
from scipy.sparse.linalg import splu, cg, LinearOperator
from sklearn.datasets import load_sample_image
HERE = os.path.dirname(os.path.abspath(__file__)); TO = sys.argv[1] if len(sys.argv) > 1 else None
whole = load_sample_image("china.jpg").mean(axis=2) / 255.0
STRENGTH = 5.0
def weights(p): return tuple(STRENGTH / (1 + (np.diff(p, axis=a) / 0.05) ** 2) for a in (0, 1))
def table(p):
    h, w = p.shape; at = np.arange(h * w).reshape(h, w); down, right = weights(p)
    i = np.concatenate([at[:-1].ravel(), at[:, :-1].ravel()]); j = np.concatenate([at[1:].ravel(), at[:, 1:].ravel()]); v = np.concatenate([down.ravel(), right.ravel()])
    W = sp.coo_array((v, (i, j)), shape=(h * w, h * w)); W = W + W.T
    return sp.csr_array(sp.diags_array(1 + np.asarray(W.sum(axis=1)).ravel()) - W)
def sliced(p):
    down, right = weights(p); shape = p.shape
    def times(x):
        x = x.reshape(shape); y = x.copy()
        d = down * (x[1:] - x[:-1]); y[1:] += d; y[:-1] -= d
        d = right * (x[:, 1:] - x[:, :-1]); y[:, 1:] += d; y[:, :-1] -= d
        return y.ravel()
    return LinearOperator((p.size, p.size), matvec=times, dtype=float)
def clock(f):
    best = 1e9
    for _ in range(3):
        t = time.perf_counter(); r = f(); t = time.perf_counter() - t; best = min(best, t)
        if t > 3: break
    return best, r
def run():
    out = {"about": "A photograph smoothed by solving a system with one unknown for each point; written by system.py", "sizes": []}
    for side in [(10, 10), (20, 20), (40, 40), (60, 60), (100, 100), whole.shape]:
        top = (whole.shape[0] - side[0]) // 2; left = (whole.shape[1] - side[1]) // 2
        p = whole[top:top + side[0], left:left + side[1]].copy(); A = table(p); b = p.ravel(); n = p.size
        row = {"height": side[0], "width": side[1], "n": n, "filled": A.nnz / n**2, "full_bytes": 8 * n * n, "sparse_bytes": A.data.nbytes + A.indices.nbytes + A.indptr.nbytes}
        row["splu_s"], x = clock(lambda: splu(A.tocsc(), permc_spec="MMD_AT_PLUS_A", options={"SymmetricMode": True}).solve(b))
        steps = [0]
        def count(_): steps[0] += 1
        row["cg_sparse_s"], (z, _) = clock(lambda: cg(A, b, rtol=1e-8)); assert abs(z - x).max() < 1e-6
        row["cg_slices_s"], (z, _) = clock(lambda: cg(sliced(p), b, rtol=1e-8)); assert abs(z - x).max() < 1e-6
        cg(A, b, rtol=1e-8, callback=count); row["steps"] = steps[0]
        if row["full_bytes"] < 1e9:
            F = A.toarray(); row["full_s"], z = clock(lambda: scipy.linalg.solve(F, b, assume_a="pos")); assert abs(z - x).max() < 1e-9
        out["sizes"].append(row); print(row, flush=True)
    whole.tofile(os.path.join(TO, "photo.bin")); x.tofile(os.path.join(TO, "smooth.bin"))
    json.dump(out, open(os.path.join(HERE, "system.json"), "w"), indent=1)

if __name__ == "__main__": run()
