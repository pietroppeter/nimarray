"""Takes the timings of the page Benchmark and writes docs/data/bench.json.

    python3 tools/bench/run.py [--passes 5] [--rounds 3] [--sizes 10,1000,1000000] [--groups a,b] [--out FILE] [--no-build]

It builds tools/bench/bench.nim with Nim 2, with Nimony and for JavaScript, makes a Python with the pinned NumPy, and
runs them one after the other, never two at once: for each size and group every program takes its turn, and the whole
is repeated `--passes` times, so that a slow minute of the machine is nobody's. The fastest round of all counts. It
stops when nimarray and NumPy give different answers. Run it by hand on a quiet machine: about half an hour. Needs
Nim, Nimony, Node and uv. Not run in CI."""
import argparse
import datetime
import json
import os
import pathlib
import platform
import statistics
import subprocess
import sys

root = pathlib.Path(__file__).resolve().parents[2]
work = root / "build" / "bench"
options = argparse.ArgumentParser()
options.add_argument("--passes", type=int, default=5)
options.add_argument("--rounds", type=int, default=3)
options.add_argument("--sizes", default="10,1000,1000000")
options.add_argument("--groups", default="")
options.add_argument("--out", default=str(root / "docs" / "data" / "bench.json"))
options.add_argument("--no-build", action="store_true")
asked = options.parse_args()

pin = dict(line.strip().split("=", 1) for line in open(root / "reference" / "PIN") if "=" in line and line[0] != "#")
groups = ["elementwise", "comparisons", "reductions", "picking", "sorting", "making", "dtypes", "views", "formulas"]
turns = [(int(n), group) for n in asked.sizes.split(",") for group in groups]
turns += [(side, "product") for side in (10, 100, 400)] + [(1, "calls")]
turns += [(n, "curves") for n in (10, 1000, 10_000, 1_000_000, 10_000_000)]
if asked.groups:
    turns = [turn for turn in turns if turn[1] in asked.groups.split(",")]


def text(*command):
    return subprocess.run(command, check=True, capture_output=True, text=True, cwd=root).stdout.strip()


work.mkdir(parents=True, exist_ok=True)
os.environ["PATH"] = os.path.expanduser("~/.local/nimony/bin") + ":" + os.environ["PATH"]
if not asked.no_build:
    plain = ["--hints:off", "--warnings:off", "-d:release"]
    source = "tools/bench/bench.nim"
    builds = [["nim", "c", *plain, f"--nimcache:{work}/c", f"-o:{work}/nim", source],
              ["nim", "js", *plain, "-d:nodejs", f"--nimcache:{work}/js", f"-o:{work}/bench.js", source],
              ["nimony", "c", "-d:release", "--path:src", f"-o:{work}/nimony", source],
              ["uv", "venv", "--quiet", "--clear", str(work / "python")]]
    for one in [subprocess.Popen(b, cwd=root, stdout=subprocess.DEVNULL) for b in builds]:
        if one.wait() != 0:
            sys.exit("a build failed: " + " ".join(one.args))
    text("uv", "pip", "install", "--quiet", "--python", str(work / "python"), "numpy==" + pin["NUMPY"])
python = [str(work / "python" / "bin" / "python"), "tools/bench/bench.py"]
one = {"OPENBLAS_NUM_THREADS": "1"}
# NumPy looks at the processor when it starts, and has a loop for each family of vector instructions. Two of its
# programs are told to leave the newer ones out: `numpy avx2` those with 512 bits, `numpy sse` every one a
# processor of 2009 lacks, which is about what a C compiler uses for nimarray when it is told nothing.
new, newer = "X86_V4 AVX512_ICL AVX512_SPR", "X86_V3 X86_V4 AVX512_ICL AVX512_SPR"
programs = {
    "nim": ([str(work / "nim")], {}),
    "nimony": ([str(work / "nimony")], {}),
    "js": (["node", str(work / "bench.js")], {}),
    "numpy": (python, one),
    "numpy threads": (python, {}),
    "numpy avx2": (python, one | {"NPY_DISABLE_CPU_FEATURES": new, "OPENBLAS_CORETYPE": "Haswell"}),
    "numpy sse": (python, one | {"NPY_DISABLE_CPU_FEATURES": newer, "OPENBLAS_CORETYPE": "Nehalem"}),
}


def takes_part(program, n, group):
    if program == "numpy threads":  # only the matrix product has threads in NumPy
        return group == "product"
    if program in ("numpy avx2", "numpy sse"):  # on ten items the call hides the loop
        return n >= 100 and group != "calls"
    return True


times = {name: {} for name in programs}
wrong = []
for again in range(asked.passes):
    for n, group in turns:
        answers = {}
        for name, (command, extra) in programs.items():
            if not takes_part(name, n, group):
                continue
            rounds = 1 if n > 1_000_000 else asked.rounds
            ran = subprocess.run([*command, str(n), group, str(rounds)], cwd=root, env=os.environ | extra,
                                 capture_output=True, text=True)
            if ran.returncode != 0:
                sys.exit(f"{name} {n} {group} failed: {ran.stderr or ran.stdout}")
            for line in ran.stdout.splitlines():
                _, case, _, each, answer = line.split(" | ")
                times[name].setdefault(group, {}).setdefault(case, {}).setdefault(str(n), []).append(float(each))
                answers.setdefault(case, {})[name] = answer
        for case, given in answers.items():
            if len({"nim", "nimony", "js", "numpy"} - given.keys()) > 0:
                wrong.append(f"{group} {case}: not every program has it")
            right = given.get("numpy", "-")
            # a sum of a million answers, each right to its last bits; float32 has half the digits
            near = 1e-6 if "float32" in case else 1e-9
            for name, answer in given.items():
                if right != answer and not abs(float(answer) - float(right)) <= near * max(1.0, abs(float(right))):
                    wrong.append(f"{name} {n} {group} {case}: {answer}, NumPy {right}")
        if wrong:
            sys.exit("\n".join(wrong))
        print(f"pass {again + 1}: {n} {group}", file=sys.stderr, flush=True)

spread = {}
for name, its in times.items():
    ratios = sorted(max(p) / min(p) for cases in its.values() for sizes in cases.values() for p in sizes.values())
    if ratios:
        spread[name] = [round(statistics.median(ratios), 3), round(ratios[int(len(ratios) * 0.9)], 3)]


def cache(level, kind=("Data", "Unified")):
    for index in pathlib.Path("/sys/devices/system/cpu/cpu0/cache").glob("index*"):
        if (index / "level").read_text().strip() == str(level) and (index / "type").read_text().strip() in kind:
            return (index / "size").read_text().strip()
    return ""


def digits(x):
    return float(f"{x:.4g}")


cpu = next((line.split(":")[1].strip() for line in open("/proc/cpuinfo") if line.startswith("model name")), "")
found = {
    "about": "Written by tools/bench/run.py, shown by the page Benchmark. times: program, group, case, size, and the "
    "nanoseconds an item of the fastest round. In the group product the size is a side and an item one "
    "multiplication and one addition; in calls an item is a call. spread: how far apart the passes are, the slowest "
    "over the fastest, for the median case and for the one at nine tenths.",
    "date": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d"),
    "commit": text("git", "log", "-1", "--format=%h", "--", "src"),
    "cpu": cpu, "cores": os.cpu_count(), "system": f"{platform.system()} {platform.machine()}",
    "caches": [cache(1), cache(2), cache(3)],
    "nim": pin["NIM"], "nimony": text("git", "-C", os.path.expanduser("~/.local/nimony"), "rev-parse", "HEAD")[:7], "numpy": pin["NUMPY"], "gcc": text("gcc", "-dumpfullversion"),
    "node": text("node", "--version")[1:], "python": text(python[0], "--version").split()[1],
    "passes": asked.passes, "rounds": asked.rounds, "spread": spread,
    "times": {name: {group: {case: {n: digits(min(p)) for n, p in sizes.items()} for case, sizes in cases.items()}
                     for group, cases in its.items()} for name, its in times.items()},
}
with open(asked.out, "w") as out:
    lines = [f" {json.dumps(k)}: {json.dumps(v, separators=(',', ':'))}" for k, v in found.items() if k != "times"]
    lines.append(' "times": {\n' + ",\n".join(
        f"  {json.dumps(name)}: {{\n" + ",\n".join(
            f"   {json.dumps(group)}: {json.dumps(cases, separators=(',', ':'))}" for group, cases in its.items()) + "}"
        for name, its in found["times"].items()) + "}")
    out.write("{\n" + ",\n".join(lines) + "\n}\n")
print(f"{asked.out}: {sum(len(c) for c in times['nim'].values())} cases")
