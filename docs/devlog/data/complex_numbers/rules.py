# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""NumPy's rules for complex arrays that the build step has to copy or refuse, each as one
expression and what it printed. Writes rules.json beside this file.

    uv run docs/devlog/data/complex_numbers/rules.py"""
import json
import pathlib
import warnings
import numpy as np

np.seterr(all="ignore")
warnings.simplefilter("ignore")
inf, nan = np.inf, np.nan
r = np.random.RandomState(1)
long = r.uniform(-1, 1, 1000) + 1j * r.uniform(-1, 1, 1000)
NAMES = {"np": np, "inf": inf, "nan": nan, "z": np.array([1 + 2j, 3 - 4j]), "x": np.array([1.0, inf]),
         "y": np.array([inf, 0.0]), "f32": np.array([1.0], np.float32), "whole": np.array([1], np.int8), "long": long}
RULES = [
    ("views", "z.real.strides, z.real.base is z", "The real part is a view: every other float of the same memory (16 bytes from one to the next)."),
    ("views", "z.view(np.float64)", "The same memory, read as floats: real, imaginary, real, imaginary."),
    ("typing", "x + 1j * y", "Building an array from two parts with `1j`: `1j * inf` has a real part `0 * inf`, which is nan."),
    ("typing", "f32 + 1j, (f32 + 1j).dtype", "A Python complex number keeps the width of a float32 array."),
    ("typing", "(whole + 1j).dtype", "Beside integers it gives the widest."),
    ("real number", "np.array([0 + 1j]) * inf", "A real number beside a complex array becomes complex first, `inf + 0j`, so the nan comes back."),
    ("real number", "np.sqrt(np.array([-1.0]))", "A real array stays real: ask for a complex dtype first."),
    ("order", "z < 1", "NumPy compares the real parts, then the imaginary ones. The standard defines no order."),
    ("order", "np.max(z)", "The same order: not the number with the largest modulus by rule, only by chance here."),
    ("order", "np.max(np.array([1 + 0j, 0 + 100j]))", "Here it is not."),
    ("casts", "z.astype(np.float64)", "NumPy drops the imaginary part and warns. The standard forbids the cast."),
    ("tests", "np.isinf(np.array([complex(inf, nan)])), np.isnan(np.array([complex(inf, nan)]))", "One number can be both infinite and not a number."),
    ("sum", "np.sum(long[:3]).real == np.sum(long[:3].real)", "Three numbers: the same sum."),
    ("sum", "np.sum(long).real == np.sum(long.real.copy())", "A thousand: not the same last bits. A complex sum keeps 4 running totals where a real one keeps 8."),
]
out = []
for group, code, why in RULES:
    out.append({"group": group, "code": code, "printed": str(eval(code, NAMES)), "why": why})
    print(code, "->", out[-1]["printed"])
result = {"about": "NumPy's rules for complex arrays, asked by rules.py. `x` is [1, inf], `y` is [inf, 0], `z` is [1+2j, 3-4j], "
                   "`f32` and `whole` are 1 as float32 and int8, `long` a thousand random numbers.",
          "numpy": np.__version__, "rules": out}
pathlib.Path(__file__).with_name("rules.json").write_text(json.dumps(result, indent=1, ensure_ascii=False) + "\n")
