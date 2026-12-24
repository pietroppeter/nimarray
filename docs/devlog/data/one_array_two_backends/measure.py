"""The two measurements of decision 0016, made once (24 December 2026) for the post
*One array, two backends*. Writes measurements.json beside this file.

    python3 docs/devlog/data/one_array_two_backends/measure.py [--only:ladder|compile]

1. The ladder (ladder.nim.in): one addition of two float64 arrays, reached in five ways, on
   arrays of 4 and of 10000 elements, on Nim (C), Nim (JavaScript, run by Node) and Nimony.
   Each program is timed from outside, best of five runs, and the time of the same program
   with no iterations is taken away.
2. Compile time: a program of 300 small functions on arrays, written with one array type and
   the backend chosen at run time (decision 0015), and written generic over the backend
   (what decision 0002 first said), used with both backends. A clean build, and a rebuild
   after one function changed, on Nim and on Nimony, best of three.

It needs nim, nimony and node on the PATH. The numbers move from machine to machine: read
the ratios, not the values.
"""
from __future__ import annotations

import json
import os
import pathlib
import shutil
import subprocess
import sys
import tempfile
import time

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[3]
SRC = ROOT / "src"
VARIANTS = {
    1: "a typed loop, nothing chosen at run time",
    2: "the dtype chosen once per call",
    3: "and the backend, reached directly",
    4: "and the backend, through a table of functions",
    5: "the library today (toy backend)",
}
SIZES = {4: {"c": 3_000_000, "js": 2_000_000, "nimony": 3_000_000},
         10000: {"c": 3_000, "js": 3_000, "nimony": 3_000}}
FUNCTIONS = 300


def run(cmd: list[str], cwd: pathlib.Path) -> float:
    start = time.perf_counter()
    p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    elapsed = time.perf_counter() - start
    if p.returncode != 0:
        raise SystemExit(f"ERROR {' '.join(cmd)}\n{p.stdout[-2000:]}\n{p.stderr[-2000:]}")
    return elapsed


def build(target: str, source: pathlib.Path, release: bool = True) -> list[str]:
    """Compiles a program and returns the command that runs it."""
    d = source.parent
    stem = source.stem
    flags = ["-d:release"] if release else []
    if target == "c":
        run(["nim", "c", "--hints:off", *flags, f"-p:{SRC}", f"--nimcache:{d / 'cache'}", source.name], d)
        return [str(d / stem)]
    if target == "js":
        run(["nim", "js", "--hints:off", *flags, "-d:nodejs", f"-p:{SRC}", f"--nimcache:{d / 'cache'}", source.name], d)
        return ["node", str(d / f"{stem}.js")]
    run(["nimony", "c", *flags, f"--path:{SRC}", source.name], d)
    found = [p for p in d.rglob(stem) if p.is_file() and os.access(p, os.X_OK)]
    if not found:
        raise SystemExit(f"ERROR no executable for {source}")
    return [str(found[0])]


def best(cmd: list[str], cwd: pathlib.Path, runs: int) -> float:
    return min(run(cmd, cwd) for _ in range(runs))


def ladder() -> list[dict]:
    template = (HERE / "ladder.nim.in").read_text()
    rows = []
    for target in ["c", "js", "nimony"]:
        with tempfile.TemporaryDirectory() as tmp:
            tmp = pathlib.Path(tmp)

            def program(variant: int, n: int, iters: int) -> list[str]:
                d = tmp / f"v{variant}n{n}i{iters}"
                d.mkdir()
                source = d / "ladder.nim"
                source.write_text(template.replace("@VARIANT@", str(variant))
                                  .replace("@N@", str(n)).replace("@ITERS@", str(iters)))
                return build(target, source)

            for n, iters_by_target in SIZES.items():
                iters = iters_by_target[target]
                for variant in VARIANTS:
                    empty = best(program(variant, n, 0), tmp, 5)
                    full = best(program(variant, n, iters), tmp, 5)
                    ns = max(full - empty, 0.0) / iters * 1e9
                    rows.append({"target": target, "n": n, "variant": variant,
                                 "what": VARIANTS[variant], "iters": iters,
                                 "ns_per_call": round(ns, 1)})
                    print(f"ladder {target} n={n} {variant}: {ns:.1f} ns per call", flush=True)
    return rows


OPS_UNARY = ["uNegative", "uAbs", "uSqrt", "uFloor", "uExp", "uSin"]
OPS_BINARY = ["bAdd", "bSubtract", "bMultiply", "bDivide"]


def app(style: str, changed: bool) -> str:
    """A program of FUNCTIONS small functions on arrays, in one of the two styles."""
    out = ["import std/assertions", "import nimarray"]
    if style == "generic":
        out += ["import nimarray/concepts", "import nimarray/backends/[toy, tape]"]
    for k in range(FUNCTIONS):
        u = OPS_UNARY[k % len(OPS_UNARY)]
        b1 = OPS_BINARY[k % len(OPS_BINARY)]
        b2 = OPS_BINARY[(k // 4 + (1 if changed and k == 0 else 0)) % len(OPS_BINARY)]
        if style == "generic":
            out.append(f"proc f{k}[B: Elementwise](a, b: B): B =\n"
                       f"  result = unary({u}, binary({b2}, binary({b1}, a, b), a))")
        else:
            out.append(f"proc f{k}(a, b: Array): Array =\n"
                       f"  result = apply({u}, apply({b2}, apply({b1}, a, b), a))")
    out.append("let v = valuesOf(@[1.0, 2.0, 3.0, 4.0])")
    if style == "generic":
        out += ["var x1 = default(ToyArray)", "load(x1, v)", "var x2 = default(TapeArray)", "load(x2, v)",
                "var n = 0"]
        for k in range(FUNCTIONS):
            out.append(f"n = n + shape(f{k}(x1, x1))[0] + shape(f{k}(x2, x2))[0]")
    else:
        out += ["let x1 = asarray(v, bkToy)", "let x2 = asarray(v, bkTape)", "var n = 0"]
        for k in range(FUNCTIONS):
            out.append(f"n = n + shape(f{k}(x1, x1))[0] + shape(f{k}(x2, x2))[0]")
    out.append(f"assert n == {8 * FUNCTIONS}")
    return "\n".join(out) + "\n"


def compile_times() -> list[dict]:
    rows = []
    for compiler in ["nim", "nimony"]:
        for style in ["runtime", "generic"]:
            clean, rebuild = [], []
            for _ in range(3):
                with tempfile.TemporaryDirectory() as tmp:
                    tmp = pathlib.Path(tmp)
                    source = tmp / "app.nim"
                    source.write_text(app(style, False))
                    if compiler == "nim":
                        cmd = ["nim", "c", "--hints:off", f"-p:{SRC}", f"--nimcache:{tmp / 'cache'}", "app.nim"]
                    else:
                        cmd = ["nimony", "c", f"--path:{SRC}", "app.nim"]
                    clean.append(run(cmd, tmp))
                    source.write_text(app(style, True))
                    rebuild.append(run(cmd, tmp))
            row = {"compiler": compiler, "style": style, "functions": FUNCTIONS,
                   "clean_s": round(min(clean), 2), "rebuild_s": round(min(rebuild), 2)}
            rows.append(row)
            print(f"compile {compiler} {style}: clean {row['clean_s']} s, rebuild {row['rebuild_s']} s", flush=True)
    return rows


def version(cmd: list[str]) -> str:
    p = subprocess.run(cmd, capture_output=True, text=True)
    return (p.stdout or p.stderr).splitlines()[0].strip()


def main() -> int:
    only = [a.split(":", 1)[1] for a in sys.argv[1:] if a.startswith("--only:")]
    out = HERE / "measurements.json"
    data = json.loads(out.read_text()) if out.exists() else {}
    data["about"] = ("Written by measure.py, once, on 24 December 2026, in a cloud sandbox with "
                     f"{os.cpu_count()} cores. Read the ratios, not the values.")
    data["versions"] = {"nim": version(["nim", "-v"]), "nimony": version(["nimony", "--version"]),
                        "node": version(["node", "--version"])}
    if not only or "ladder" in only:
        data["ladder"] = ladder()
    if not only or "compile" in only:
        data["compile"] = compile_times()
    out.write_text(json.dumps(data, indent=1) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
