# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""The hard cases asked of NumPy, put beside the answers of cases.nim and cases.c, which
cases.sh runs and gives here as files: `cases.py c=FILE nim=FILE js=FILE nimony=FILE`.
Writes cases.json. A number is kept as Python writes it, so the sign of a zero is seen."""
import json
import pathlib
import sys
import numpy as np

np.seterr(all="ignore")
inf, nan = np.inf, np.nan
c = complex
CASES = [  # name, what a reader sees, the function, its arguments
    ("mul cancel", "(1 + ε + 1i) · (1 - ε/2 + 1i)", np.multiply, c(1 + 2.220446049250313e-16, 1), c(1 - 1.1102230246251565e-16, 1)),
    ("mul inf", "(inf + 0i) · (1 + 0i)", np.multiply, c(inf, 0), c(1, 0)),
    ("mul inf inf", "(inf + inf i) · (1 + 1i)", np.multiply, c(inf, inf), c(1, 1)),
    ("mul inf nan", "(inf + nan i) · (1 + 1i)", np.multiply, c(inf, nan), c(1, 1)),
    ("div big", "1 / (1e200 + 1e200i)", np.divide, c(1, 0), c(1e200, 1e200)),
    ("div small", "(1e-200 + 1e-200i) / itself", np.divide, c(1e-200, 1e-200), c(1e-200, 1e-200)),
    ("div huge", "(1e308 + 1e308i) / itself", np.divide, c(1e308, 1e308), c(1e308, 1e308)),
    ("div zero", "(1 + 1i) / 0", np.divide, c(1, 1), c(0, 0)),
    ("div inf", "(1 + 1i) / (inf + inf i)", np.divide, c(1, 1), c(inf, inf)),
    ("abs big", "abs(3e200 + 4e200i)", np.abs, c(3e200, 4e200)),
    ("abs inf nan", "abs(inf + nan i)", np.abs, c(inf, nan)),
    ("sqrt above", "sqrt(-4 + 0i)", np.sqrt, c(-4, 0.0)),
    ("sqrt below", "sqrt(-4 - 0i)", np.sqrt, c(-4, -0.0)),
    ("sqrt big", "sqrt(1e308 + 1e308i)", np.sqrt, c(1e308, 1e308)),
    ("sqrt thin", "sqrt(-1 + 1e-10i)", np.sqrt, c(-1, 1e-10)),
    ("log above", "log(-1 + 0i)", np.log, c(-1, 0.0)),
    ("log below", "log(-1 - 0i)", np.log, c(-1, -0.0)),
    ("log zero", "log(0 + 0i)", np.log, c(0, 0)),
    ("exp big", "exp(710 + 1.5i)", np.exp, c(710, 1.5)),
    ("exp inf", "exp(-inf + inf i)", np.exp, c(-inf, inf)),
    ("pow square", "(1 + 2i) ^ 2", np.power, c(1, 2), c(2, 0)),
    ("pow zero", "0 ^ -1", np.power, c(0, 0), c(-1, 0)),
    ("tanh big", "tanh(800 + 1i)", np.tanh, c(800, 1)),
    ("asin above", "asin(2 + 0i)", np.arcsin, c(2, 0.0)),
    ("asin below", "asin(2 - 0i)", np.arcsin, c(2, -0.0)),
    ("atan small", "atan(1e-10 + 0i)", np.arctan, c(1e-10, 0)),
]


def pair(re, im):
    return [repr(float(re)), repr(float(im))]


def main():
    others = {}
    for arg in sys.argv[1:]:
        name, path = arg.split("=")
        rows = [line.split("|") for line in open(path) if line.count("|") == 2]
        others[name] = {r[0]: pair(r[1], r[2]) for r in rows}
    out = []
    for name, shown, f, *args in CASES:
        z = f(*[np.array([a], dtype=np.complex128) for a in args])[0]
        row = {"name": name, "shown": shown, "numpy": pair(z.real, z.imag)}
        for who, found in others.items():
            row[who] = found.get(name)
        out.append(row)
    result = {"about": "Hard cases of complex numbers, [real, imaginary] as text, asked of NumPy, of C (gcc and "
                       "its C library) and of the std/complex of Nim 2 (on C and on JavaScript) and of Nimony. "
                       "Written by cases.sh.", "numpy_version": np.__version__, "cases": out}
    pathlib.Path(__file__).with_name("cases.json").write_text(json.dumps(result, indent=1, ensure_ascii=False) + "\n")


main()
