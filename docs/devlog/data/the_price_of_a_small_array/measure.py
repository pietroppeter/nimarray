# Takes every measurement of the post *The price of a small array* and writes measured.json.
#
#   SMALL_ENV=/path/to/env python3 docs/devlog/data/the_price_of_a_small_array/measure.py
#
# It builds, four at a time, then times one program after the other, each three times, and keeps
# the smallest number: bench.nim on C and in a headless Chromium, versions.nim with several
# versions of the library (taken with `git archive`, one with cheaper.patch), and the other
# libraries. versions.nim is short, and a shared machine has slow spells that outlast it, so its
# programs take twelve turns, every turn is kept, and the page reads the median. `measure.py versions` takes that section alone and keeps the rest
# of measured.json. About five minutes, one with `versions`. Run it by hand on a quiet machine: the page reads the file.
# It needs git, patch, uv, Node with Playwright, valgrind, Nimony, and an environment with
# Julia, Eigen and xtensor:
#   micromamba create -p "$SMALL_ENV" -c conda-forge julia=1.13.4 eigen=5.0.1 xtensor=0.28.0
import json
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path

here = Path(__file__).resolve().parent
root = here.parents[3]
work = Path("/tmp/small_arrays")
env = Path(os.environ["SMALL_ENV"])
nimony = Path(os.environ.get("NIMONY_HOME", Path.home() / ".local/nimony")) / "bin/nimony"
NOW, BEFORE_ORDER = "6ebfa41", "a903a0e"   # the library measured; the one before pull request 101
ROUNDS = {"versions": 12}   # the others: 3
ONLY = sys.argv[1:]


def run(*args, cwd=here, **more):
    done = subprocess.run([str(a) for a in args], cwd=cwd, capture_output=True, text=True, **more)
    if done.returncode != 0:
        raise SystemExit(f"{args}\n{done.stdout}\n{done.stderr}")
    return done.stdout


def source(name, commit, patch=False):
    """The library of a commit, in a folder of its own."""
    tree = work / name
    tree.mkdir(parents=True)
    tar = subprocess.run(["git", "archive", commit, "src"], cwd=root, capture_output=True, check=True)
    subprocess.run(["tar", "x", "-C", str(tree)], input=tar.stdout, check=True)
    if patch:
        run("patch", "-p1", "-i", here / "cheaper.patch", cwd=tree)
    return tree / "src"


def nim(backend, out, program, src, *options):
    run("nim", backend, "--skipParentCfg", "--hints:off", "--warnings:off", f"--path:{src}", "-d:danger",
        *options, f"--nimcache:{work}/cache_{out}", f"-o:{work}/{out}", here / program)


def nimony_build(out, src):
    # Nimony writes its cache beside the source: compile a copy
    folder = work / f"nimony_{out}"
    folder.mkdir()
    shutil.copy(here / "versions.nim", folder)
    run(nimony, "c", "-d:danger", f"--path:{src}", f"-o:{out}", "versions.nim", cwd=folder)
    shutil.copy(folder / out, work / out)


modules = run("npm", "root", "-g").strip()
browser_js = here.parent / "what_does_a_plus_b_times_c_cost" / "browser.cjs"


def browser(script=None):
    out = run("node", browser_js, *([work / script] if script else []), env=os.environ | {"NODE_PATH": modules})
    return out.splitlines()[1 if script else 0]


def smallest(a, b):
    """Two results of one program, number by number. A list keeps every turn, in order."""
    if isinstance(a, list):
        return sorted(a + b)
    if isinstance(a, dict):
        return {k: smallest(a[k], b[k]) for k in a}
    return a if isinstance(a, str) else min(a, b)


shutil.rmtree(work, ignore_errors=True)
work.mkdir()
now, order, cheaper = source("now", NOW), source("before", BEFORE_ORDER), source("cheaper", NOW, patch=True)
versions = {   # name: (target, how it is built)
    "before the memory order": ("C", order, []), "today": ("C", now, []), "cheaper": ("C", cheaper, []),
    "today, lto": ("C", now, ["-d:lto"]), "cheaper, lto": ("C", cheaper, ["-d:lto"]),
    "today, malloc": ("C", now, ["-d:useMalloc"]), "today, clang": ("C", now, ["--cc:clang"]),
}
with ThreadPoolExecutor(4) as pool:
    jobs = [
        pool.submit(nim, "c", "bench", "bench.nim", now),
        pool.submit(nim, "js", "bench.js", "bench.nim", now),
        pool.submit(nim, "c", "pieces", "bench.nim", now, "-d:pieces", "-d:nimAllocStats"),
        pool.submit(nim, "c", "pieces_cheaper", "bench.nim", cheaper, "-d:pieces", "-d:nimAllocStats"),
        pool.submit(nim, "js", "today.js", "versions.nim", now),
        pool.submit(nim, "js", "cheaper.js", "versions.nim", cheaper),
        pool.submit(nimony_build, "today_nimony", now),
        pool.submit(nimony_build, "cheaper_nimony", cheaper),
        pool.submit(run, "g++", "-std=c++20", "-O3", "-DNDEBUG", f"-I{env}/include", f"-I{env}/include/eigen3",
                    "-o", work / "cpp", here / "small_cpp.cpp"),
    ]
    jobs += [pool.submit(nim, "c", f"v{k}", "versions.nim", src, *options)
             for k, (_, src, options) in enumerate(versions.values())]
    for job in jobs:
        job.result()

programs = {
    "c": lambda: json.loads(run(work / "bench")),
    "browser": lambda: json.loads(browser("bench.js")),
    "numpy": lambda: json.loads(run("uv", "run", "--quiet", "small_numpy.py")),
    "julia": lambda: json.loads(run(env / "bin/julia", "--startup-file=no", "small_julia.jl")),
    "cpp": lambda: json.loads(run(work / "cpp")),
    "versions": lambda: {
        "C": {name: [int(run(work / f"v{k}")) / 100] for k, name in enumerate(versions)},
        "Nimony": {name: [int(run(work / f"{name}_nimony")) / 100] for name in ("today", "cheaper")},
        "browser": {name: [int(browser(f"{name}.js")) / 100] for name in ("today", "cheaper")},
    },
}
results = {}
for turn in range(12):
    for name, program in programs.items():
        if (ONLY and name not in ONLY) or turn >= ROUNDS.get(name, 3):
            continue
        got = program()
        results[name] = smallest(results[name], got) if name in results else got


def instructions(program):
    """Instructions of the processor for one addition: a count, which no neighbour disturbs."""
    out = subprocess.run(["valgrind", "--tool=callgrind", f"--callgrind-out-file={work}/{program}.cg",
                          str(work / program)], capture_output=True, text=True, check=True)
    return round(int(re.search(r"refs:\s+([\d,]+)", out.stderr)[1].replace(",", "")) / (50 * 20_000))


with ThreadPoolExecutor(4) as pool:
    counted = list(pool.map(lambda k: instructions(f"v{k}"), range(len(versions))))

cpu = next(l.split(":")[1].strip() for l in open("/proc/cpuinfo") if l.startswith("model name"))
kept = json.loads((here / "measured.json").read_text()) if ONLY else {}
answer = kept | {
    "about": "Measured once by measure.py on the machine named in `machine`. Nanoseconds for one whole "
             "operation, not for an item: the smallest of three runs, each the fastest of eleven rounds; in `versions` "
             "every one of twelve runs. `pieces` counts the pieces of memory an operation asks for, `bytes` the memory of one array.",
    "machine": f"{os.cpu_count()} cores of a virtual machine, {cpu}, {os.uname().sysname} {os.uname().machine}, "
               + datetime.now(timezone.utc).strftime("%d %B %Y"),
    "tools": "Nim " + run("nim", "--version").split()[3] + " with gcc " + run("gcc", "-dumpfullversion").strip()
             + ", Nimony 26f2211, " + json.loads(browser())["browser"] + ", Eigen 5.0.1, xtensor 0.28.0",
    "commits": {"now": NOW, "before": BEFORE_ORDER},
    **results,
    "pieces": json.loads(run(work / "pieces")),
    "pieces_cheaper": json.loads(run(work / "pieces_cheaper")),
    "instructions": dict(zip(versions, counted)),
}
(here / "measured.json").write_text(json.dumps(answer, indent=1) + "\n")
shutil.rmtree(work)
print("written", here / "measured.json")
