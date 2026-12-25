# Counts, from the libraries installed and from a checkout of cuML's documentation: which of SciPy's public functions say
# they take the arrays of each library, and what NVIDIA's own table of cuml.accel says about every operation it timed.
#   python count.py CUML_CHECKOUT OUT.json
import collections, importlib, json, os, pkgutil, re, statistics, subprocess, sys
os.environ["SCIPY_ARRAY_API"] = "1"
import scipy

for m in pkgutil.walk_packages(scipy.__path__, "scipy."):
    if not any(part.startswith("_") or part in ("tests", "conftest") for part in m.name.split(".")):
        try: importlib.import_module(m.name)
        except ImportError: pass
from scipy._lib._array_api import xp_capabilities_table as table

public = {}
for name in ("cluster", "constants", "datasets", "differentiate", "fft", "integrate", "interpolate", "io", "linalg", "ndimage", "odr",
             "optimize", "signal", "sparse", "spatial", "special", "stats"):
    try: module = importlib.import_module("scipy." + name)
    except ImportError: continue
    for n in getattr(module, "__all__", []):
        f = getattr(module, n, None)
        if callable(f) and not isinstance(f, type): public[f"{name}.{n}"] = f
counts = collections.Counter(functions=len(public))
kinds = collections.Counter()
for n, f in public.items():
    c = table.get(f)
    if c is None: counts["say nothing"] += 1; continue
    kinds[tuple(sorted(c))] += 1
    if c.get("out_of_scope"): counts["out of scope"] += 1; continue
    counts["in scope"] += 1
    if c.get("np_only"):
        counts["NumPy only"] += 1
        continue
    skipped = " ".join(str(s[0]) for s in c.get("skip_backends") or [])
    on_gpu = not c.get("cpu_only") or "torch" in str(c.get("exceptions"))
    counts["torch on a GPU"] += "torch" not in skipped and on_gpu
    for lib in ("cupy", "torch", "jax.numpy", "dask.array"): counts[lib] += lib not in skipped
print(dict(counts)); print(kinds.most_common(4))

checkout = sys.argv[1]
text = open(checkout + "/docs/source/cuml-accel/benchmarks.rst").read()
detail = text[text.index("Results by estimator"):]
rows = []
estimator = None
for block in re.split(r"\n\s*\* - ", detail):
    cells = [c.strip().strip("`") for c in re.split(r"\n\s*- ", block)]
    m = re.search(r"\.\. dropdown:: (\w+)", block)
    if len(cells) >= 8 and (x := re.match(r"(≥)?\s*([\d.,]+)×", cells[7])):
        rows.append({"estimator": estimator, "operation": cells[0], "workload": cells[1], "times": float(x[2].replace(",", "")), "at_least": bool(x[1])})
    if m: estimator = m[1]
fits = [r for r in rows if r["operation"].startswith("fit")]
print(len(rows), len(fits), collections.Counter(r["operation"] for r in rows))
def summary(rs):
    t = [r["times"] for r in rs]
    return {"timed": len(t), "median": statistics.median(t), "slower": sum(x < 1 for x in t), "over_10": sum(x >= 10 for x in t), "largest": max(t), "smallest": min(t)}
json.dump({"scipy_version": scipy.__version__, "scipy": counts,
           "cuml": {"commit": subprocess.run(["git", "-C", checkout, "log", "-1", "--format=%H %cs"], capture_output=True, text=True).stdout.strip(),
                    "all": summary(rows), "fits": summary(fits),
                    "small_fits": summary([r for r in fits if r["workload"].startswith("small")]),
                    "large_fits": summary([r for r in fits if r["workload"].startswith("large")])}}, open(sys.argv[2], "w"), indent=1)
