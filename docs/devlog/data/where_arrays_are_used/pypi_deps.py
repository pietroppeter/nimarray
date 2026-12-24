# Asks PyPI what the most downloaded packages declare as dependencies, and writes pypi_deps.json:
# for each library on the watch list (NumPy first), which of the top packages require it, and
# which only offer it as an extra.
"""
    python3 pypi_deps.py [N] [CACHE_DIR]

The list of packages is hugovk's top-pypi-packages (the 15,000 most downloaded of the last 30
days, from PyPI's own BigQuery data). For each of the first N (default 8000) the script reads
https://pypi.org/pypi/NAME/json and looks at `requires_dist` of the latest release.

What this measures: declared dependencies of the latest release. A requirement with no
`extra ==` marker is "required"; with one it is "extra" (pip installs it only when asked).
What it does not measure: a package that needs NumPy only through another package (seaborn
needs it through pandas too, and says so; many do not say), a package that vendors a copy
(SciPy and scikit-learn carry array-api-compat inside), and anything not on PyPI.
"""
import json, os, re, sys, urllib.request
from concurrent.futures import ThreadPoolExecutor

N = int(sys.argv[1]) if len(sys.argv) > 1 else 8000
CACHE = sys.argv[2] if len(sys.argv) > 2 else "cache"
HERE = os.path.dirname(os.path.abspath(__file__))
TOP = "https://raw.githubusercontent.com/hugovk/top-pypi-packages/main/top-pypi-packages.min.json"

WATCH = ["numpy", "scipy", "pandas", "scikit-learn", "matplotlib", "torch", "tensorflow", "jax",
         "cupy", "dask", "xarray", "zarr", "numba", "pyarrow", "pillow", "opencv-python",
         "h5py", "array-api-compat", "array-api-extra", "array-api-strict"]

def norm(name):
    return re.sub(r"[-_.]+", "-", name).lower()

def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "python-urllib (dependency survey)"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)

def deps_of(project):
    """{watched name: "required" | "extra"} for the latest release of a project."""
    path = os.path.join(CACHE, norm(project) + ".json")
    if os.path.exists(path):
        return json.load(open(path))
    try:
        info = get(f"https://pypi.org/pypi/{project}/json")["info"]
    except Exception as e:  # a project that was removed, or a network error
        return {"_error": str(e)[:80]}
    out = {"_version": info["version"]}
    for req in info.get("requires_dist") or []:
        m = re.match(r"\s*([A-Za-z0-9][A-Za-z0-9._-]*)", req)
        name = norm(m.group(1))
        if name.startswith("cupy-cuda"):
            name = "cupy"
        if name.startswith("opencv-"):
            name = "opencv-python"
        if name in ("tensorflow-cpu", "tensorflow-gpu"):
            name = "tensorflow"
        if name not in WATCH:
            continue
        kind = "extra" if re.search(r";.*extra\s*==", req) else "required"
        if out.get(name) != "required":
            out[name] = kind
    json.dump(out, open(path, "w"))
    return out

os.makedirs(CACHE, exist_ok=True)
top = get(TOP)
rows = top["rows"][:N]
with ThreadPoolExecutor(24) as pool:
    found = list(pool.map(lambda r: deps_of(r["project"]), rows))

errors = sum("_error" in f for f in found)
result = {
    "about": "Which of the most downloaded PyPI packages declare a dependency on each watched "
             "library, in the latest release. Written by pypi_deps.py.",
    "source": TOP, "list_updated": top["last_update"], "read_on": __import__("datetime").date.today().isoformat(),
    "packages": len(rows), "errors": errors, "watch": {},
}
for lib in WATCH:
    req = [(r["project"], r["download_count"]) for r, f in zip(rows, found) if f.get(lib) == "required"]
    ext = [(r["project"], r["download_count"]) for r, f in zip(rows, found) if f.get(lib) == "extra"]
    by_rank = {}
    for cut in (100, 500, 1000, 2000, 4000, 8000, 15000):
        if cut <= len(rows):
            by_rank[str(cut)] = {
                "required": sum(f.get(lib) == "required" for f in found[:cut]),
                "extra": sum(f.get(lib) == "extra" for f in found[:cut])}
    result["watch"][lib] = {
        "required": len(req), "extra": len(ext), "by_rank": by_rank,
        "rank": next((i + 1 for i, r in enumerate(top["rows"]) if norm(r["project"]) == lib), None),
        "downloads": next((r["download_count"] for r in top["rows"] if norm(r["project"]) == lib), None),
        "top_required": [n for n, _ in req[:60]],
        "top_extra": [n for n, _ in ext[:40]],
    }

# The libraries the post looks at one by one: what each declares about NumPy, word for word.
result["libraries"] = {}
for lib in json.load(open(os.path.join(HERE, "libraries.json")))["libraries"]:
    try:
        info = get(f"https://pypi.org/pypi/{lib['pypi']}/json")["info"]
    except Exception as e:
        result["libraries"][lib["name"]] = {"error": str(e)[:80]}
        continue
    reqs = [r for r in info.get("requires_dist") or [] if re.match(r"\s*numpy\b", r, re.I)]
    plain = [r for r in reqs if not re.search(r";.*extra\s*==", r)]
    result["libraries"][lib["name"]] = {
        "version": info["version"],
        "numpy": "required" if plain else ("extra" if reqs else "no"),
        "declares": (plain or reqs or [""])[0],
        "rank": next((i + 1 for i, r in enumerate(top["rows"]) if norm(r["project"]) == norm(lib["pypi"])), None),
    }
text = json.dumps(result, indent=1)
text = re.sub(r"\{\n\s+([^{}\[\]]*?)\n\s+\}", lambda m: "{" + re.sub(r"\n\s+", " ", m.group(1)) + "}", text)
text = re.sub(r"\[\n\s+([^{}\[\]]*?)\n\s+\]", lambda m: "[" + re.sub(r"\n\s+", " ", m.group(1)) + "]", text)
open(os.path.join(HERE, "pypi_deps.json"), "w").write(text)
print(f"{len(rows)} packages, {errors} errors;",
      ", ".join(f"{k}: {v['required']}+{v['extra']}" for k, v in result["watch"].items()))
