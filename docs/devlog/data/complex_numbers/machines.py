# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""How far NumPy moves from itself on complex numbers: the measurement that decision 0009 asks
for before a function gets a tolerance. Writes machines.json beside this file.

    uv run docs/devlog/data/complex_numbers/machines.py

One NumPy is asked the same questions four times: as it is, without AVX-512, without AVX2 (and
so without the fused multiply-add), and built for musl, another C library (package `musl` of
Debian and Ubuntu). For each function: how many answers changed, the largest distance of one part
in units in the last place, and the largest distance of the whole number, in units of the
machine epsilon times its modulus. It needs a processor with AVX-512."""
import json
import os
import pathlib
import subprocess
import sys
import tempfile
import numpy as np

HERE = pathlib.Path(__file__).resolve().parent
AVX512 = ["X86_V4", "AVX512_ICL", "AVX512_SPR"]
MUSL = ["uv", "run", "-q", "--no-project", "--python", "cpython-3.13-linux-x86_64-musl", "--with", "numpy==2.5.5", "python"]
MACHINES = [("as it is", [], [sys.executable]), ("no AVX-512", AVX512, [sys.executable]),
            ("no AVX2", AVX512 + ["X86_V3"], [sys.executable]), ("musl", [], MUSL)]
N = 4096


def questions():
    out = {}
    for dt, real in (("complex64", np.float32), ("complex128", np.float64)):
        r = np.random.RandomState(1)
        part = lambda: (r.uniform(-1, 1, N) * 10.0 ** r.randint(-3, 4, N)).astype(real)
        x, y = np.empty(N, dt), np.empty(N, dt)
        x.real, x.imag, y.real, y.imag = part(), part(), part(), part()
        small = np.empty(N, dt)
        small.real, small.imag = r.uniform(-9, 9, N), r.uniform(-9, 9, N)
        for f in ("add", "subtract", "multiply", "divide"):
            out[f, dt] = getattr(np, f)(x, y)
        out["pow", dt] = np.power(x, (small / 9).astype(dt))
        for f in ("square", "reciprocal", "abs", "sign", "conj", "sqrt", "exp", "expm1", "log", "log1p", "log2", "log10",
                  "sin", "cos", "tan", "sinh", "cosh", "tanh", "asin", "acos", "atan", "asinh", "acosh", "atanh"):
            plain = f in ("square", "reciprocal", "abs", "sign", "conj", "sqrt", "log", "log1p", "log2", "log10")
            out[f, dt] = getattr(np, f)(x if plain else small)
        out["sum", dt] = x.reshape(4, -1).sum(axis=1)
        out["matmul", dt] = x.reshape(64, 64) @ y.reshape(64, 64)
        out["textbook product", dt] = np.empty(N, dt)
        out["textbook product", dt].real = x.real * y.real - x.imag * y.imag
        out["textbook product", dt].imag = x.real * y.imag + x.imag * y.real
    return out


def distance(a, b, dt):
    """Answers that changed, the farthest part (ulp), the farthest number (eps times modulus)."""
    eps = np.finfo(dt).eps
    parts = [(a.real, b.real), (a.imag, b.imag)] if np.iscomplexobj(a) else [(a, b)]
    changed, ulp = np.zeros(a.shape, bool), 0.0
    for p, q in parts:
        moved = ~((p == q) | (np.isnan(p) & np.isnan(q)))
        changed |= moved
        if moved.any():
            gap = np.abs(p[moved].astype(float) - q[moved].astype(float)) / np.spacing(np.abs(q[moved])).astype(float)
            ulp = max(ulp, float(gap.max()))
    whole = 0.0
    if changed.any():
        wide = np.complex128
        whole = float((np.abs(a[changed].astype(wide) - b[changed].astype(wide)) / np.abs(b[changed].astype(wide)) / eps).max())
    return int(changed.sum()), ulp, whole


def main():
    if len(sys.argv) > 1:
        np.savez(sys.argv[1], **{"|".join(k): v for k, v in questions().items()})
        return 0
    if not np._core._multiarray_umath.__cpu_features__.get("X86_V4"):
        print("ERROR this processor has no AVX-512: the comparison needs one")
        return 1
    answers = {}
    with tempfile.TemporaryDirectory() as d:
        for name, disabled, python in MACHINES:
            path = pathlib.Path(d) / (name.replace(" ", "_") + ".npz")
            env = dict(os.environ, NPY_DISABLE_CPU_FEATURES=" ".join(disabled))
            subprocess.run(python + ["-W", "ignore", __file__, str(path)], env=env, check=True)
            answers[name] = dict(np.load(path))
    rows = []
    base = answers["as it is"]
    for key in base:
        function, dt = key.split("|")
        for name in [m[0] for m in MACHINES[1:]]:
            changed, ulp, whole = distance(base[key], answers[name][key], dt)
            rows.append({"function": function, "dtype": dt, "machine": name, "values": int(base[key].size),
                         "changed": changed, "part_ulp": round(ulp, 1), "number_eps": round(whole, 2)})
    textbook = {f"{name}|{dt}": distance(answers[name][f"multiply|{dt}"], answers[name][f"textbook product|{dt}"], dt)[0]
                for name in answers for dt in ("complex64", "complex128")}
    result = {"about": "One NumPy asked the same complex questions on four machines; each row compares with the first. "
                       "`textbook` counts, for each machine, the products that are not the textbook formula's bits. "
                       "Written by machines.py.",
              "numpy": np.__version__, "machines": [m[0] for m in MACHINES], "textbook": textbook, "rows": rows}
    (HERE / "machines.json").write_text(json.dumps(result, indent=1) + "\n")
    for r in rows:
        if r["changed"]:
            print(r["function"], r["dtype"], r["machine"], r["changed"], r["part_ulp"], r["number_eps"])
    print(textbook)
    return 0


sys.exit(main())
