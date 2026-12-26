# A graph of neighbours: 5,620 handwritten digits, each joined to the 10 most like it. The graph full, sparse, and as the two lists of 10 for each digit;
# then its lowest vibrations (what spectral clustering and Laplacian eigenmaps ask for) found on the full table and on the sparse one. Run as neighbours.py <a folder with optdigits.tra and
# optdigits.tes, of the UCI repository>. Writes neighbours.json. One thread.
import json, os, sys, time
os.environ["OPENBLAS_NUM_THREADS"] = "1"; os.environ["OMP_NUM_THREADS"] = "1"
import numpy as np, scipy.linalg, scipy.sparse as sp
from scipy.sparse.csgraph import laplacian, connected_components
from scipy.sparse.linalg import eigsh
from sklearn.neighbors import NearestNeighbors
HERE = os.path.dirname(os.path.abspath(__file__))
X = np.vstack([np.loadtxt(os.path.join(sys.argv[1], f), delimiter=",") for f in ("optdigits.tra", "optdigits.tes")])[:, :64]
out = {"about": "A graph of neighbours, full and sparse; written by neighbours.py", "digits_filled": float((X != 0).mean()), "sizes": []}
for n in [500, 1500, len(X)]:
    t = time.perf_counter(); far, near = NearestNeighbors(n_neighbors=10).fit(X[:n]).kneighbors(); find = time.perf_counter() - t
    G = sp.csr_array((np.ones(10 * n), near.ravel(), np.arange(0, 10 * n + 1, 10)), shape=(n, n)); G = (G + G.T) / 2
    L = laplacian(G, normed=True); L = sp.csr_array(L)
    t = time.perf_counter(); a = np.sort(eigsh(2 * sp.eye_array(n) - L, k=8, which="LA", tol=1e-8, v0=np.ones(n))[0])[::-1]; sparse = time.perf_counter() - t
    row = {"n": n, "joined": int(G.nnz), "filled": G.nnz / n**2, "full_bytes": 8 * n * n, "sparse_bytes": G.data.nbytes + G.indices.nbytes + G.indptr.nbytes,
           "lists_bytes": 10 * n * 4, "pieces": int(connected_components(G)[0]), "find_s": find, "sparse_s": sparse}
    F = L.toarray(); t = time.perf_counter(); b = scipy.linalg.eigh(F, subset_by_index=[0, 7], eigvals_only=True); row["full_s"] = time.perf_counter() - t
    assert np.allclose(2 - a, b, atol=1e-6), (2 - a, b)
    out["sizes"].append(row); print(row, flush=True)
json.dump(out, open(os.path.join(HERE, "neighbours.json"), "w"), indent=1)
