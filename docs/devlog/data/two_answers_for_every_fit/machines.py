# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1", "scikit-learn==1.10.0", "mpmath==1.4.1"]
# ///
"""How far scikit-learn's and SciPy's answers move when the processor does. Runs tools/fits.py under other
settings, compares each answer with the committed files, and writes machines.json beside this file.

    uv run docs/devlog/data/two_answers_for_every_fit/machines.py

`far` is the largest difference between two answers over the largest number of the committed one. For each
fit it also measures how far scikit-learn's coefficients are from the lowest point. It needs a processor with AVX-512."""
import json
import os
import pathlib
import struct
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[3]
AVX512 = "X86_V4 AVX512_ICL AVX512_SPR"
FITS, OPT = "reference/scikit_learn/logistic_regression.nim", "reference/scipy/optimize.nim"
MACHINES = [("the settings of the script again", {"OPENBLAS_CORETYPE": "Haswell", "OPENBLAS_NUM_THREADS": "1", "NPY_DISABLE_CPU_FEATURES": AVX512}),
            ("as this machine is", {}),
            ("a matrix library for 2008", {"OPENBLAS_CORETYPE": "Nehalem"}),
            ("NumPy without AVX2", {"NPY_DISABLE_CPU_FEATURES": AVX512 + " X86_V3"}),
            ("no fused product and sum in the C library", {"GLIBC_TUNABLES": "glibc.cpu.hwcaps=-FMA,-FMA4,-AVX2,-AVX512F"}),
            ("the last three at once", {"OPENBLAS_CORETYPE": "Nehalem", "NPY_DISABLE_CPU_FEATURES": AVX512 + " X86_V3",
                                       "GLIBC_TUNABLES": "glibc.cpu.hwcaps=-FMA,-FMA4,-AVX2,-AVX512F"})]


def ask(env):
    """The files, as tools/fits.py makes them with these settings."""
    done = subprocess.run([sys.executable, str(ROOT / "tools" / "fits.py"), "--as-it-is", "--print"],
                          env=os.environ | env, stdout=subprocess.PIPE, text=True, check=True)
    return json.loads(done.stdout)


def answers(text):
    """(case, answer) -> its numbers"""
    out, case = {}, ""
    for line in text.splitlines():
        words = line.split()
        if len(words) == 4 and words[2] == "str":
            out[case, words[1]] = words[3]
        elif line.startswith("case "):
            case = words[1]
        elif line.startswith("answer "):
            values = words[5:]
            out[case, words[1]] = [struct.unpack(">d", bytes.fromhex(v))[0] for v in values] if words[2] == "float64" else [int(v) for v in values]
    return out


def far(got, want):
    top = max(abs(v) for v in want) or 1.0
    return max(abs(a - b) for a, b in zip(got, want)) / top


def main():
    kept = {name: (ROOT / name).read_text() for name in (FITS, OPT, "reference/scipy/special.nim")}
    base = {name: answers(kept[name]) for name in (FITS, OPT)}
    lines = []
    for title, env in MACHINES:
        files = ask(env)
        here = {name: answers(files[name]) for name in (FITS, OPT)}
        row = {"machine": title, "same files": sum(files[n] == kept[n] for n in kept), "files": len(kept)}
        for title2, name, wanted in [("fits", FITS, ["coef", "intercept"]), ("close fits", FITS, ["closeCoef", "closeIntercept"]), ("lowest points", FITS, ["lowestCoef", "lowestIntercept", "lowestLoss", "reach"]),
                                     ("probabilities", FITS, ["probabilities"]), ("descents", OPT, ["x"])]:
            row[title2] = max(far(here[name][k], v) for k, v in base[name].items() if k[1] in wanted)
        row["steps that changed"] = sum(here[n][k] != v for n in base for k, v in base[n].items() if k[1] in ("steps", "closeSteps", "evaluations", "stop"))
        lines.append(row)
        print(row, flush=True)
    fits = []
    for case in dict.fromkeys(k[0] for k in base[FITS]):
        a = {k[1]: v for k, v in base[FITS].items() if k[0] == case}
        fits.append({"case": case, "steps": a["steps"][0], "stop": a["stop"], "slope left": a["slopeLeft"][0], "reach": a["reach"][0],
                     "close steps": a["closeSteps"][0], "close far": far(a["closeCoef"] + a["closeIntercept"], a["lowestCoef"] + a["lowestIntercept"]), "far": far(a["coef"] + a["intercept"], a["lowestCoef"] + a["lowestIntercept"]),
                     "loss above": a["loss"][0] - a["lowestLoss"][0]})
        print(fits[-1])
    (HERE / "machines.json").write_text(json.dumps({"about": "How far the answers move with the machine, and how far scikit-learn stops from the lowest point: written by machines.py.",
                                                    "machines": lines, "fits": fits}, indent=1) + "\n")


main()
