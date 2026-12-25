# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5", "mpmath"]
# ///
"""The same NumPy on the same tables, with the instructions of other processors, and the values with fifty digits.

    uv run docs/devlog/data/when_two_decompositions_are_the_same/processors.py

OpenBLAS, which NumPy's package brings, has loops for each family of processors, and an environment variable
picks one. So one machine can answer as others would. Writes processors.json: how many vectors change, how many are
still others after scikit-learn's rule for the sign, and how far the values are from the true ones."""
import json
import os
import pathlib
import subprocess
import sys

import numpy as np

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[3] / "tools"))
import decompositions as tables  # noqa: E402

WAYS = {"SSE3 (2004)": "Prescott", "SSE4.2 (Nehalem, 2008)": "Nehalem", "AVX (Sandy Bridge, 2011)": "Sandybridge",
        "AVX-512 (Skylake, 2017)": "SkylakeX"}
BASE = "Haswell"


def plain(d):
    return {k: a for k, a in d.items() if a.ndim == 2 and a.size}


def answer(folder):
    got = {}
    for f in sorted(pathlib.Path(folder).glob("in-*.npy")):
        kind, a = f.name.split("-")[1], np.load(f)
        w, v = np.linalg.eigh(a) if kind == "eigh" else np.linalg.svd(a, False)[1::-1]
        got["w-" + f.stem], got["v-" + f.stem] = w, v
    np.savez(pathlib.Path(folder) / "out.npz", **got)


def svd_flip(v):
    """scikit-learn's rule: the largest number of each vector is positive."""
    top = v[np.argmax(np.abs(v), axis=0), np.arange(v.shape[1])]
    return v * (np.abs(top) / top)


def truth(kind, a):
    import mpmath
    mpmath.mp.dps = 50
    m = mpmath.matrix(a.tolist())
    if kind == "eigh":
        return sorted(mpmath.eigsy(m, eigvals_only=True))
    if a.shape[0] < a.shape[1]:
        m = m.T
    return sorted(mpmath.svd_r(m, compute_uv=False), reverse=True)


def main():
    import tempfile
    inputs = {("eigh", k): a for k, a in plain(tables.eigh_tables()).items()} | {("svd", k): a for k, a in plain(tables.rectangles()).items()}
    r = tables.symmetric("processors-large", 200)
    inputs[("eigh", "random with 200 rows")] = r
    answers = {}
    with tempfile.TemporaryDirectory() as folder:
        names = {}
        for k, ((kind, label), a) in enumerate(inputs.items()):
            np.save(f"{folder}/in-{kind}-{k:03d}.npy", a)
            names[f"in-{kind}-{k:03d}"] = (kind, label)
        for core in [BASE, *WAYS.values()]:
            env = os.environ | {"OPENBLAS_CORETYPE": core, "OPENBLAS_NUM_THREADS": "1"}
            subprocess.run([sys.executable, __file__, "--answer", folder], env=env, check=True)
            answers[core] = dict(np.load(f"{folder}/out.npz"))
    rows = []
    for name, core in WAYS.items():
        row = {"processor": name, "vectors": 0, "same": 0, "sign": 0, "direction": 0, "after_flip": 0, "tables": {}}
        for f, (kind, label) in names.items():
            v, w = answers[BASE]["v-" + f], answers[core]["v-" + f]
            fv, fw = svd_flip(v), svd_flip(w)
            for j in range(v.shape[1]):
                row["vectors"] += 1
                if np.abs(v[:, j] - w[:, j]).max() < 1e-6:
                    row["same"] += 1
                elif np.abs(v[:, j] + w[:, j]).max() < 1e-6:
                    row["sign"] += 1
                else:
                    row["direction"] += 1
                    row["tables"][f"{kind} {label}"] = row["tables"].get(f"{kind} {label}", 0) + 1
                row["after_flip"] += int(np.abs(fv[:, j] - fw[:, j]).max() >= 1e-6)
        rows.append(row)
    values = []
    for f, (kind, label) in names.items():
        a = inputs[(kind, label)]
        if a.dtype != np.float64 or len(a) > 30 or label == "only-the-lower-half":
            continue
        true, got = truth(kind, a), answers[BASE]["w-" + f]
        off = max(abs(t - float(g)) for t, g in zip(true, got))
        size = float(max(np.abs(a / np.abs(a).max()).sum(axis=0)) * np.abs(a).max()) if a.any() else 0.0
        k = int(np.argmin(np.abs(got)))
        values.append({"kind": kind, "table": label, "roundings": float(off / (size * max(a.shape) * tables.EPS)) if size else 0.0,
                       "smallest": float(got[k]), "true_smallest": float(true[k])})
    (HERE / "processors.json").write_text(json.dumps(
        {"about": "Written by processors.py: NumPy's vectors with the loops of other processors, beside those of Haswell, and its values beside the ones with fifty digits.",
         "base": "AVX2 (Haswell, 2013)", "numpy": np.__version__, "processors": rows, "values": values}, indent=1) + "\n")
    for row in rows:
        print({k: v for k, v in row.items()})
    for v in sorted(values, key=lambda v: -v["roundings"])[:4]:
        print(v)
    print([v for v in values if v["table"] in ("hilbert", "falling-to-eps", "graded")])


if __name__ == "__main__":
    answer(sys.argv[2]) if "--answer" in sys.argv else main()
