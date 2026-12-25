"""Runs every example of scikit-learn's gallery (281 at 1.10.0) with who_decomposes.py, four at a time, and writes gallery.json. About half
an hour. An example that downloads its data needs www.openml.org, ndownloader.figshare.com and others, and is listed when it cannot.
    uv run --no-project python gallery.py [WORDS OF AN EXAMPLE'S PATH]
With words, only the examples that have one of them run, and the result is printed, not written."""
import glob, json, os, signal, subprocess, sys, tarfile, tempfile, urllib.request
from concurrent.futures import ThreadPoolExecutor

VERSION = "1.10.0"
here = os.path.dirname(os.path.abspath(__file__))
work = tempfile.mkdtemp()
archive = urllib.request.urlretrieve(f"https://codeload.github.com/scikit-learn/scikit-learn/tar.gz/refs/tags/{VERSION}")[0]
tarfile.open(archive).extractall(work, filter="data")
examples = f"{work}/scikit-learn-{VERSION}/examples/"
paths = sorted(glob.glob(examples + "**/plot_*.py", recursive=True))
if sys.argv[1:]: paths = [p for p in paths if any(word in p for word in sys.argv[1:])]
told = f"{work}/told.jsonl"
env = dict(os.environ, OMP_NUM_THREADS="1", OPENBLAS_NUM_THREADS="1", LOKY_MAX_CPU_COUNT="1", LIMIT="90", TELL=told)

def run(path):
    # in a session of its own: some examples leave workers behind
    p = subprocess.Popen(["uv", "run", "--quiet", "--no-project", "--script", f"{here}/who_decomposes.py", path], env=env,
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    try: p.wait(150)
    except subprocess.TimeoutExpired: pass
    try: os.killpg(p.pid, signal.SIGKILL)
    except ProcessLookupError: pass

with ThreadPoolExecutor(4) as four: list(four.map(run, paths))
rows = sorted((json.loads(line) for line in open(told)), key=lambda r: r["example"])
no_data = [r["example"] for r in rows if "URLError" in r["error"] or "403" in r["error"]]
out = {"about": "Written by gallery.py: every table that the examples of scikit-learn 1.10.0 (all the plot_*.py) gave to a function of numpy.linalg or scipy.linalg. "
                "calls: the example, the function, the shorter side of the table, the longer side, how many calls, their milliseconds in all, one thread. Only the call "
                "an example or scikit-learn makes is counted, not the ones inside it. A product (@) and what scikit-learn's compiled code asks of BLAS are "
                "not seen. no_data: examples that stopped because the data they download could not be reached from here.",
       "examples": len(rows), "no_data": no_data, "too_long": {r["example"]: r["error"] for r in rows if r["error"] and r["example"] not in no_data},
       "seconds": round(sum(r["seconds"] for r in rows)),
       "calls": [[r["example"], name, min(shape[-2:]), max(shape[-2:]), times, round(took * 1e3, 4)]
                 for r in rows for name, shape, times, took in r["calls"] if len(shape) >= 2]}
if sys.argv[1:]: print(json.dumps(out, indent=1))
else: json.dump(out, open(f"{here}/gallery.json", "w"), separators=(",", ":"))
