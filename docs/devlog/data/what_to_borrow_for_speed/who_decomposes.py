# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1", "scikit-learn==1.10.0", "matplotlib", "pandas", "pyarrow", "polars", "scikit-image", "seaborn", "plotly", "rich", "pooch", "jinja2", "pytest"]
# ///
"""Runs one example of scikit-learn's gallery, with NumPy's and SciPy's linear algebra replaced by the same functions that also
write down the shape they were given and the time they took. Adds a line of JSON to the file $TELL. Run by gallery.py, with the
example's path."""
import functools, json, os, sys, time, runpy, atexit, warnings
warnings.filterwarnings("ignore")
import matplotlib; matplotlib.use("Agg")
import numpy as np, scipy.linalg, scipy.fft
NAMES = {np.linalg: "svd svdvals eigh eigvalsh eig eigvals qr cholesky solve inv pinv lstsq det slogdet matrix_rank".split(),
         scipy.linalg: "svd svdvals eigh eigvalsh eig eigvals qr cholesky cho_factor cho_solve solve solve_triangular inv pinv pinvh lstsq det lu lu_factor sqrtm expm qr_insert".split()}
seen, depth = {}, 0
def watch(f, name):
    @functools.wraps(f)
    def g(a, *rest, **named):
        global depth
        depth += 1; start = time.perf_counter()
        try: return f(a, *rest, **named)
        finally:
            took = time.perf_counter() - start; depth -= 1
            if depth == 0:
                x = a[0] if isinstance(a, tuple) else a
                key = (name, tuple(int(n) for n in np.shape(x)))
                old = seen.get(key, [0, 0.0]); seen[key] = [old[0] + 1, old[1] + took]
    return g
for module, names in NAMES.items():
    for name in names:
        if hasattr(module, name): setattr(module, name, watch(getattr(module, name), name))
# OpenML gives the address of a table without its www, and both names serve the same file: ask the one with
import urllib.request, sklearn.datasets._openml as openml
plain_open = urllib.request.urlopen
def with_www(request, *rest, **named):
    if not isinstance(request, str) and request.full_url.startswith("https://openml.org/"):
        request.full_url = request.full_url.replace("//openml.org/", "//www.openml.org/")
    return plain_open(request, *rest, **named)
openml.urlopen = with_www
path = sys.argv[1]; start = time.perf_counter(); error = ""
def tell():
    open(os.environ["TELL"], "a").write(json.dumps({"example": path.split("examples/")[1], "seconds": time.perf_counter() - start, "error": error,
          "calls": [[n, list(s), c, t] for (n, s), (c, t) in seen.items()]}) + "\n")
import signal
def late(*_): raise SystemExit("too long")
signal.signal(signal.SIGALRM, late); signal.alarm(int(os.environ.get("LIMIT", "90")))
os.chdir(os.path.dirname(path)); sys.path.insert(0, os.path.dirname(path)); sys.argv = [path]
try: runpy.run_path(path, run_name="__main__")
except BaseException as e: error = f"{type(e).__name__}: {e}"[:200]
signal.alarm(0); tell(); os._exit(0)
