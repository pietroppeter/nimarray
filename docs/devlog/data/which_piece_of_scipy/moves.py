# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1"]
# ///
"""How far do SciPy's own answers move from one processor to another? The matrix products under solve_ivp
come from OpenBLAS, which picks its loops by processor: this asks for the loops of others and compares.

    uv run docs/devlog/data/which_piece_of_scipy/moves.py > docs/devlog/data/which_piece_of_scipy/moves.json
"""
import json
import os
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
KINDS = ["Prescott", "Nehalem", "Sandybridge", "Haswell", "Zen", "SkylakeX"]


def read(path):
    cases, name = {}, None
    for line in open(path):
        if line.startswith("case "):
            name = line[5:].strip()
        elif line.startswith("out "):
            cases[name] = line.strip()
    return cases


def numbers(line):
    kind, shape, _, *items = line[4:].split(" ")
    if kind == "bool":
        return np.array([i in ("1", "true") for i in items], float)
    if kind.startswith("int"):
        return np.array(items, float)
    bits = np.array([int(i, 16) for i in items], np.uint64)
    return bits.view(np.float64)


answers = {}
for kind in KINDS:
    out = f"/tmp/pieces_{kind}.nim"
    env = dict(os.environ, OPENBLAS_CORETYPE=kind)
    subprocess.run([sys.executable, f"{HERE}/oracle.py", out], env=env, check=True, stdout=subprocess.DEVNULL)
    answers[kind] = read(out)
moved = {}
for name in answers[KINDS[0]]:
    lines = [answers[k][name] for k in KINDS]
    if len({l.split(" : ")[0] for l in lines}) > 1:
        moved[name] = {"texts": len(set(lines)), "farthest": "other shapes"}
        continue
    values = np.array([numbers(l) for l in lines])
    moved[name] = {"texts": len(set(lines)), "farthest": float(np.nanmax(values.max(axis=0) - values.min(axis=0)))}
print(json.dumps({"about": "SciPy's answers with OpenBLAS's loops for other processors: written by moves.py. `texts` is how many different answers there are, `farthest` the largest difference between two of them.",
                  "processors": KINDS, "cases": moved}, indent=1))
