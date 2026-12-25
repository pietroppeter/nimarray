# Times what a call into the library costs, and that splitting the file made no loop slower; writes bridge.json beside itself:
#
#   python3 bridge.py BEFORE NOW     two checkouts of nimarray: v0.1.2, and the one with the library
#
# The program is the benchmark's (tools/bench/bench.nim), built four ways. Nothing else should be running. About five minutes.
import json, shutil, subprocess, sys, tempfile
from pathlib import Path

here = Path(__file__).resolve().parent
before, now = (Path(p).resolve() for p in sys.argv[1:3])
work = Path(tempfile.mkdtemp())
GROUPS = "elementwise comparisons reductions picking sorting making dtypes views formulas".split()
PASSES = 4


def run(*command):
    done = subprocess.run([str(c) for c in command], capture_output=True, text=True)
    if done.returncode:
        sys.exit(f"ERROR {command}\n{done.stdout}{done.stderr}")
    return done.stdout


run("nim", "r", "--hints:off", now / "tools/library.nim", f"--out:{work}/library")
ways = {
    "before": (before, []),
    "source": (now, []),
    "malloc": (now, ["-d:useMalloc"]),  # the program from source, with C's own way to ask for memory
    "linked": (now, [f"-d:nimarrayLibrary={work}/library/libnimarray.a"]),
}
for name, (root, flags) in ways.items():
    run("nim", "c", "--hints:off", "--warnings:off", "--skipParentCfg:on", "--skipProjCfg:on", "-d:release", *flags, f"--path:{root}/src",
        f"--nimcache:{work}/cache-{name}", f"-o:{work}/{name}", now / "tools/bench/bench.nim")

times = {name: {} for name in ways}
for _ in range(PASSES):  # they take turns, so that a slow minute of the machine falls on all of them
    for group in GROUPS:
        for size, rounds in (("10", "1"), ("1000", "1"), ("1000000", "2")):
            for name in ways:
                for line in run(work / name, size, group, rounds).splitlines():
                    _, case, n, ns = (x.strip() for x in line.split("|")[:4])
                    case = f"{group}: {case}"
                    slot = times[name].setdefault(case, {})
                    slot[n] = min(slot.get(n, 1e30), float(f"{float(ns):.4g}"))
answer = {"about": "Written by bridge.py: nanoseconds an item, the fastest of the passes. before: v0.1.2. source: compiled with the program. "
                   "malloc: the same, asking C's malloc for memory. linked: with the library.", "passes": PASSES, "times": times}
text = json.dumps(answer, indent=1)
(here / "bridge.json").write_text(text + "\n")
shutil.rmtree(work)
