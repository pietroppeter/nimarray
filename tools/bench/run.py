"""Takes the timings of the page Benchmark and writes docs/data/bench/<label>.json, a file for each machine.

    python3 tools/bench/run.py --check              # a minute: does all of it build, run and answer as NumPy does here?
    python3 tools/bench/run.py --label mac          # the whole run, about half an hour: docs/data/bench/mac.json
    ... [--passes 5] [--rounds 3] [--sizes 10,1000,1000000] [--groups a,b] [--without nimony] [--out FILE] [--no-build]

It builds tools/bench/bench.nim with Nim 2, with Nimony and for JavaScript, makes a Python with the pinned NumPy, and
runs them one after the other, never two at once: for each size and group every program takes its turn, and the whole
is repeated `--passes` times, so that a slow minute of the machine is nobody's. The fastest round of all counts. It
stops when nimarray and NumPy give different answers. Run it by hand on a quiet machine, a laptop on its charger.
`--with arraymancer` adds the Arraymancer backend: the same bench.nim, where an array that names no backend is
Arraymancer's (tools/arraymancer.sh fetches it). The page shows it when the file has it.
Linux or macOS; needs Nim, Nimony, Node and uv. Not run in CI."""
import argparse
import datetime
import json
import os
import pathlib
import platform
import shutil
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
options.add_argument("--label", default="", help="the name of the machine: cloud, mac")
options.add_argument("--out", default="")
options.add_argument("--without", default="", help="programs to leave out: nimony, js")
options.add_argument("--with", dest="also", default="", choices=["", "arraymancer"],
                     help="arraymancer: the same cases on the Arraymancer backend, on one thread and, where the C compiler has OpenMP, on every core")
options.add_argument("--check", action="store_true", help="one short pass at the small sizes, nothing written")
options.add_argument("--no-build", action="store_true")
asked = options.parse_args()
if asked.check:
    asked.passes, asked.rounds, asked.sizes = 1, 1, "10,1000"
elif not asked.label and not asked.out:
    options.error("name the machine with --label (cloud, mac), or try it first with --check")
out = pathlib.Path(asked.out) if asked.out else root / "docs" / "data" / "bench" / f"{asked.label}.json"
left_out = [name for name in asked.without.split(",") if name]
if set(left_out) - {"nimony", "js"}:
    options.error("--without takes nimony and js: the page needs Nim 2 and NumPy")
mac = platform.system() == "Darwin"
intel = platform.machine() in ("x86_64", "AMD64")

pin = dict(line.strip().split("=", 1) for line in open(root / "reference" / "PIN") if "=" in line and line[0] != "#")
groups = ["elementwise", "comparisons", "reductions", "picking", "sorting", "making", "dtypes", "views", "formulas"]
turns = [(int(n), group) for n in asked.sizes.split(",") for group in groups]
turns += [(side, "product") for side in (10, 100, 400)] + [(side, "decompositions") for side in (10, 50, 200)] + [(n, "transforms") for n in (10, 1000, 1_000_000)] + [(1, "calls")]
turns += [(n, "curves") for n in (10, 1000, 10_000, 1_000_000, 10_000_000)]
if asked.check:
    turns = [turn for turn in turns if turn[0] <= 1000 and turn != (400, "product")]
if asked.groups:
    turns = [turn for turn in turns if turn[1] in asked.groups.split(",")]


def text(*command):
    return subprocess.run(command, check=True, capture_output=True, text=True, cwd=root).stdout.strip()


def has_openmp():
    """Whether the C compiler Nim calls has OpenMP, the threads of Arraymancer: Apple's clang comes without it."""
    tried = subprocess.run(["clang" if mac else "gcc", "-fopenmp", "-x", "c", "-", "-o", str(work / "openmp")],
                           input="#include <omp.h>\nint main(void) { return omp_get_max_threads() < 1; }\n",
                           capture_output=True, text=True)
    return tried.returncode == 0


work.mkdir(parents=True, exist_ok=True)
nimony_home = os.environ.get("NIMONY_HOME", os.path.expanduser("~/.local/nimony"))
os.environ["PATH"] = ":".join([nimony_home + "/bin", os.environ["PATH"], os.path.expanduser("~/.local/nim/bin")])
missing = [tool for tool in ("nim", "nimony", "node", "uv") if not shutil.which(tool) and tool.replace("node", "js") not in left_out]
if missing:
    sys.exit(f"not found: {', '.join(missing)}. `sh tools/setup.sh` installs Nim and Nimony; Node and uv are yours to install")
if mac:
    subprocess.Popen(["caffeinate", "-i", "-w", str(os.getpid())])  # a Mac left alone goes to sleep
    if "Battery Power" in text("pmset", "-g", "batt"):
        print("on battery, where a Mac may run slower: plug it in for a run to keep", file=sys.stderr)
threads = bool(asked.also) and has_openmp()
if asked.also and not threads:
    print("this C compiler has no OpenMP: Arraymancer runs on one thread only", file=sys.stderr)
if not asked.no_build:
    plain = ["--hints:off", "--warnings:off", "-d:release"]
    source = "tools/bench/bench.nim"
    builds = [["nim", "c", *plain, f"--nimcache:{work}/c", f"-o:{work}/nim", source],
              ["nim", "js", *plain, "-d:nodejs", f"--nimcache:{work}/js", f"-o:{work}/bench.js", source],
              ["nimony", "c", "-d:release", "--path:src", f"-o:{work}/nimony", source],
              ["uv", "venv", "--quiet", "--clear", "--python", "3.13", str(work / "python")]]
    if asked.also:
        # a copy of the library whose default backend is Arraymancer: bench.nim itself stays as it is. nim.cfg would put
        # src/ before the copy, so it is skipped
        shutil.rmtree(work / "src", ignore_errors=True)
        shutil.copytree(root / "src", work / "src")
        default = work / "src" / "nimarray" / "backend.nim"
        line = "const defaultBackend* = bkCpu"
        if line not in default.read_text():
            sys.exit(f"{default} no longer says: {line}")
        default.write_text(default.read_text().replace(line, "const defaultBackend* = bkArraymancer"))
        for name, extra in [("arraymancer", [])] + [("arraymancer_threads", ["-d:openmp"])] * threads:
            builds.append(["sh", "tools/arraymancer.sh", "c", "--skipParentCfg:on", "--hints:off", "--warnings:off", "-d:danger", *extra,
                           f"--path:{work}/src", f"--nimcache:{work}/{name}_c", f"-o:{work}/{name}", source])
    builds = [b for b in builds if not (b[0] == "nimony" and "nimony" in left_out or b[1] == "js" and "js" in left_out)]
    for one in [subprocess.Popen(b, cwd=root, stdout=subprocess.DEVNULL) for b in builds]:
        if one.wait() != 0:
            sys.exit("a build failed: " + " ".join(one.args))
    text("uv", "pip", "install", "--quiet", "--python", str(work / "python"), "numpy==" + pin["NUMPY"])
python = [str(work / "python" / "bin" / "python"), "tools/bench/bench.py"]
# pip's NumPy multiplies with OpenBLAS, and on a recent macOS with Apple's Accelerate: each has its own word for one thread
one = {"OPENBLAS_NUM_THREADS": "1", "VECLIB_MAXIMUM_THREADS": "1"}
# NumPy looks at the processor when it starts, and has a loop for each family of vector instructions. Two of its
# programs are told to leave the newer ones out: `numpy avx2` those with 512 bits, `numpy sse` every one a
# processor of 2009 lacks, which is about what a C compiler uses for nimarray when it is told nothing. These are names
# of Intel's and AMD's processors: elsewhere, as on Apple's, the two are not run.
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
if asked.also:
    programs["arraymancer"] = ([str(work / "arraymancer")], {})
if threads:
    programs["arraymancer threads"] = ([str(work / "arraymancer_threads")], {})
if not intel:
    del programs["numpy avx2"], programs["numpy sse"]
for name in left_out:
    del programs[name]


for name, (command, extra) in programs.items():
    if not name.startswith("numpy"):
        wanted = "arraymancer" if name.startswith("arraymancer") else "cpu"
        answer = text(*command, "1", "backend")
        if answer != wanted:
            sys.exit(f"the program {name} times the backend {answer}, not {wanted}")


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
            if ({"nim", "nimony", "js", "numpy"} & programs.keys()) - given.keys():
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

if asked.check:
    print(f"all of it runs here, and every answer is NumPy's: {', '.join(programs)}")
    sys.exit()

spread = {}
for name, its in times.items():
    ratios = sorted(max(p) / min(p) for cases in its.values() for sizes in cases.values() for p in sizes.values())
    if ratios:
        spread[name] = [round(statistics.median(ratios), 3), round(ratios[int(len(ratios) * 0.9)], 3)]


def sysctl(name):
    """What macOS says of itself; empty when it has no such name (the caches of an Intel Mac have others)."""
    return subprocess.run(["sysctl", "-n", name], capture_output=True, text=True).stdout.strip()


def cache(level, kind=("Data", "Unified")):
    if mac:  # the fast cores of an Apple processor are its perflevel0; their second cache is shared by a few of them
        name = {1: "l1dcachesize", 2: "l2cachesize", 3: "l3cachesize"}[level]
        size = sysctl("hw.perflevel0." + name) or sysctl("hw." + name)
        return f"{int(size) // 1024}K" if size and size != "0" else ""
    for index in pathlib.Path("/sys/devices/system/cpu/cpu0/cache").glob("index*"):
        if (index / "level").read_text().strip() == str(level) and (index / "type").read_text().strip() in kind:
            return (index / "size").read_text().strip()
    return ""


def processor():
    if mac:
        return sysctl("machdep.cpu.brand_string")
    return next((line.split(":")[1].strip() for line in open("/proc/cpuinfo") if line.startswith("model name")), "")


def compiler():
    """The C compiler Nim calls: gcc on Linux, Apple's clang on a Mac."""
    if mac:
        return text("clang", "--version").splitlines()[0].split(" (")[0].replace("Apple clang version", "Apple clang")
    return "gcc " + text("gcc", "-dumpfullversion")


def digits(x):
    return float(f"{x:.4g}")


blas = "import numpy; print(numpy.show_config(mode='dicts')['Build Dependencies']['blas']['name'])"
found = {
    "about": "Written by tools/bench/run.py, shown by the page Benchmark. times: program, group, case, size, and the "
    "nanoseconds an item of the fastest round. In the group product the size is a side and an item one "
    "multiplication and one addition; in decompositions it is a side too, and an item a cube of it; in calls an item is a call. spread: how far apart the passes are, the slowest "
    "over the fastest, for the median case and for the one at nine tenths.",
    "label": asked.label, "date": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d"),
    "commit": text("git", "log", "-1", "--format=%h", "--", "src"),
    "cpu": processor(), "cores": os.cpu_count(), "system": f"{platform.system()} {platform.machine()}",
    "caches": [cache(1), cache(2), cache(3)],
    "nim": text("nim", "--version").split()[3],
    "nimony": "" if "nimony" in left_out else text("git", "-C", nimony_home, "rev-parse", "HEAD")[:7],
    "cc": compiler(), "numpy": pin["NUMPY"], "blas": text(python[0], "-c", blas),
    "node": "" if "js" in left_out else text("node", "--version")[1:], "python": text(python[0], "--version").split()[1],
    "passes": asked.passes, "rounds": asked.rounds, "spread": spread,
    "times": {name: {group: {case: {n: digits(min(p)) for n, p in sizes.items()} for case, sizes in cases.items()}
                     for group, cases in its.items()} for name, its in times.items()},
}
out.parent.mkdir(parents=True, exist_ok=True)
with open(out, "w") as file:
    lines = [f" {json.dumps(k)}: {json.dumps(v, separators=(',', ':'))}" for k, v in found.items() if k != "times"]
    lines.append(' "times": {\n' + ",\n".join(
        f"  {json.dumps(name)}: {{\n" + ",\n".join(
            f"   {json.dumps(group)}: {json.dumps(cases, separators=(',', ':'))}" for group, cases in its.items()) + "}"
        for name, its in found["times"].items()) + "}")
    file.write("{\n" + ",\n".join(lines) + "\n}\n")
print(f"{out}: {sum(len(c) for c in times['nim'].values())} cases")
