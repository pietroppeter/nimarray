# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""How far NumPy moves from itself, for the functions this step adds: the measurement that
decision 0009 asks for before a function gets a tolerance. Writes machines.json beside this file.

    uv run docs/devlog/data/the_rest_of_the_elementwise_functions/machines.py

It is the script of the post *The referee* (`the_referee/machines.py`, whose helpers it
imports) with one more thing changed. NumPy's own loops change with the processor, and what it
has no loop for it asks of the maths library of C, which changes with the system. So the last
machine is another system: the same NumPy built for musl, the C library of Alpine Linux, run
by the Python that uv installs for it (the loader is Debian's and Ubuntu's package `musl`). It
needs a processor with AVX-512.
"""
import importlib.util
import json
import os
import pathlib
import platform
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("machines", HERE.parent / "the_referee" / "machines.py")
referee = importlib.util.module_from_spec(spec)
spec.loader.exec_module(referee)

FUNCTIONS = ["tan", "asin", "acos", "atan", "sinh", "cosh", "tanh", "asinh", "acosh", "atanh", "expm1",
             "log1p", "log2", "log10", "atan2", "hypot", "logaddexp", "pow", "sign", "signbit", "isinf",
             "square", "reciprocal", "copysign", "nextafter", "floor_divide", "remainder", "divide"]
MUSL = ["uv", "run", "-q", "--no-project", "--python", "cpython-3.13-linux-x86_64-musl", "--with",
        "numpy==2.5.5", "python"]
MACHINES = [
    ("with AVX-512", [], [sys.executable]),
    ("no AVX-512", referee.AVX512, [sys.executable]),
    ("no AVX-512, no AVX2", referee.AVX512 + referee.AVX2, [sys.executable]),
    ("musl instead of glibc", [], MUSL),
]


def run(disabled, python):
    env = dict(os.environ)
    env["NPY_DISABLE_CPU_FEATURES"] = " ".join(disabled)
    out = subprocess.run(python + ["-W", "ignore", "-c", referee.CHILD, str(referee.ROOT / "tools")],
                         env=env, capture_output=True, text=True, check=True).stdout
    return json.loads(out.strip().splitlines()[-1])


def main():
    runs = [(name, run(disabled, python)) for name, disabled, python in MACHINES]
    base = runs[0][1]
    if not any(f.startswith("AVX512") for f in base["features"]):
        print("ERROR this processor has no AVX-512: the comparison needs one")
        return 1
    rows = []
    for function in FUNCTIONS:
        found = {}
        for name, other in runs[1:]:
            for (_, dtype, a), (_, _, b) in zip(referee.outs(base["cases"][function]), referee.outs(other["cases"][function])):
                if not dtype.startswith("float"):
                    continue
                total, changed, far = found.get((dtype, name), (0, 0, 0))
                for x, y in zip(a, b):
                    total += 1
                    if x != y and not (referee.is_nan(x) and referee.is_nan(y)):
                        changed += 1
                        far = max(far, abs(referee.ordinal(x) - referee.ordinal(y)))
                found[(dtype, name)] = (total, changed, far)
        for (dtype, name), (total, changed, far) in found.items():
            rows.append({"function": function, "dtype": dtype, "machine": name, "values": total,
                         "changed": changed, "max_ulp": far})
    import numpy as np
    result = {
        "about": "The referee's cases asked to one NumPy with fewer processor instructions, and on another C library; "
                 "each row compares with the first machine. Written by machines.py.",
        "numpy": np.__version__,
        "libc": " ".join(platform.libc_ver()),
        "machines": [name for name, _, _ in MACHINES],
        "rows": rows,
    }
    (HERE / "machines.json").write_text(json.dumps(result, indent=1) + "\n")
    for function in FUNCTIONS:
        far = {d: max((r["max_ulp"] for r in rows if r["function"] == function and r["dtype"] == d), default=0)
               for d in ("float64", "float32")}
        print(f"{function}: NumPy moves up to {far['float64']} ulp in float64, {far['float32']} in float32")
    return 0


if __name__ == "__main__":
    sys.exit(main())
