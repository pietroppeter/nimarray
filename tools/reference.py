# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""The referee's values: asks NumPy, at the version of reference/PIN, and writes its answers.

    uv run tools/reference.py            write reference/values/
    uv run tools/reference.py --check    fail if the committed files are not what NumPy says now

Each function of the standard gets one file, reference/values/<function>_values.nim: a Nim
module that holds the cases as text, so the three targets (Nim, Nimony, JavaScript) read them
without opening a file. tools/referee.nim reads the text; the page *The referee* explains it.

A case is a call: the arguments, and what NumPy returned. Numbers are written so that no bit is
lost: a float as the hexadecimal of its bits, an integer in decimal.

CI never runs this script (decision 0004): the files are committed. Rerun it when the pin
moves, or when a function gets new cases, and commit what changed.
"""
from __future__ import annotations

import itertools
import json
import math
import os
import pathlib
import subprocess
import sys
import warnings

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "reference" / "values"
FORMAT = 1


def pinned_numpy() -> str:
    for line in (ROOT / "reference" / "PIN").read_text().splitlines():
        if line.startswith("NUMPY="):
            return line.split("=", 1)[1].strip()
    raise SystemExit("ERROR reference/PIN has no NUMPY line")


# ---------------------------------------------------------------------------------------------
# writing a value

def tokens(a: np.ndarray) -> list[str]:
    """The elements of an array, in C order, each written without losing a bit."""
    flat = np.ascontiguousarray(a).reshape(-1)
    kind = a.dtype.kind
    if kind == "f":
        width = a.dtype.itemsize * 2
        bits = flat.view(f"u{a.dtype.itemsize}")
        return [format(int(b), f"0{width}x") for b in bits]
    if kind == "c":
        half = a.dtype.itemsize // 2
        bits = flat.view(f"u{half}")
        return [format(int(b), f"0{half * 2}x") for b in bits]
    if kind == "b":
        return ["1" if b else "0" for b in flat]
    if kind in "iu":
        return [str(int(v)) for v in flat]
    raise SystemExit(f"ERROR no way to write dtype {a.dtype}")


def shape_text(shape: tuple[int, ...]) -> str:
    return ",".join(str(n) for n in shape) if shape else "-"


def array_text(a) -> str:
    a = np.asarray(a)
    return f"{a.dtype.name} {shape_text(a.shape)} : {' '.join(tokens(a))}".rstrip()


def argument_text(name: str, value) -> str:
    """A line for one argument: an array (`in`), or a plain Python value (`arg`)."""
    if isinstance(value, (np.ndarray, np.generic)):
        return f"in {name} {array_text(value)}"
    if value is None:
        return f"arg {name} none"
    if isinstance(value, bool):
        return f"arg {name} bool {int(value)}"
    if isinstance(value, int):
        return f"arg {name} int {value}"
    if isinstance(value, float):
        return f"arg {name} float {tokens(np.float64(value))[0]}"
    if isinstance(value, complex):
        return f"arg {name} complex {' '.join(tokens(np.complex128(value)))}"
    if isinstance(value, tuple) and all(isinstance(v, int) for v in value):
        return f"arg {name} ints {shape_text(value)}"
    if isinstance(value, str):
        return f"arg {name} str {value}"
    raise SystemExit(f"ERROR no way to write argument {name}={value!r}")


# ---------------------------------------------------------------------------------------------
# the inputs

def rng(label: str) -> np.random.RandomState:
    """NumPy's legacy Mersenne Twister, seeded from the label: the same numbers on every run."""
    seed = 0
    for ch in label:
        seed = (seed * 131 + ord(ch)) % (2**32)
    return np.random.RandomState(seed)


def float_edges(dtype) -> np.ndarray:
    info = np.finfo(dtype)
    return np.array(
        [0.0, -0.0, 1.0, -1.0, 0.1, 0.5, 1.5, 2.5, -2.5, 3.0, 1 / 3, math.pi, math.e,
         float(info.max), float(-info.max), float(info.tiny), float(info.smallest_subnormal),
         float(info.eps), 1.0 + float(info.eps), 2.0**info.nmant, 2.0**info.nmant + 2.0,
         math.inf, -math.inf, math.nan],
        dtype=dtype)


def uniform(r: np.random.RandomState, n) -> np.ndarray:
    """Numbers between -2 and 2. Made only of operations that every machine rounds the same
    way (no logarithm, no power), so the inputs are the same wherever this script runs."""
    return r.random_sample(n) * 4.0 - 2.0


def float_randoms(label: str, dtype, n: int = 24) -> np.ndarray:
    r = rng(label)
    # half around one, half across many magnitudes
    near = uniform(r, n // 2)
    powers = np.array([float(f"1e{int(k)}") for k in r.randint(-12, 13, size=n - n // 2)])
    wide = uniform(r, n - n // 2) * powers
    return np.concatenate([near, wide]).astype(dtype)


def int_edges(dtype) -> np.ndarray:
    info = np.iinfo(dtype)
    values = [0, 1, 2, 3, 7, 10, info.max, info.max - 1, info.max // 2]
    if info.min < 0:
        values += [-1, -2, -3, -7, -10, info.min, info.min + 1]
    return np.array(values, dtype=dtype)


def int_randoms(label: str, dtype, n: int = 16) -> np.ndarray:
    info = np.iinfo(dtype)
    r = rng(label)
    small = r.randint(max(info.min, -100), min(info.max, 100) + 1, size=n // 2)
    wide = r.randint(0, 2**32, size=n - n // 2, dtype=np.uint64) * r.randint(0, 2**31, size=n - n // 2, dtype=np.uint64)
    return np.concatenate([small.astype(dtype), wide.astype(dtype)])


def pairs(a: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Every element with every element."""
    left, right = zip(*itertools.product(range(len(a)), repeat=2))
    return a[list(left)], a[list(right)]


FLOATS = ["float64", "float32"]
INTS = ["int8", "int32", "int64", "uint8", "uint64"]


# ---------------------------------------------------------------------------------------------
# the cases

class Cases:
    def __init__(self):
        self.by_function: dict[str, list[str]] = {}

    def add(self, function: str, label: str, args: dict, tol: int = 0, whole: int = 0):
        """Calls NumPy and records the call. `tol` is how many units in the last place an
        implementation may be away (0: the same bits; decision 0009), `whole` how many epsilons of
        its modulus a complex number may be (decision 0052)."""
        positional = [v for k, v in args.items() if not k.startswith("=")]
        keywords = {k[1:]: v for k, v in args.items() if k.startswith("=")}
        with np.errstate(all="ignore"):
            out = getattr(np, function)(*positional, **keywords)
        lines = [f"case {label}", f"tol {tol}"] + ([f"whole {whole}"] if whole else [])
        lines += [argument_text(k.lstrip("="), v) for k, v in args.items()]
        lines.append(f"out {array_text(out)}")
        self.by_function.setdefault(function, []).extend(lines)

    def add_call(self, function: str, label: str, args: dict, out, tol: int = 0, whole: int = 0, signal: int = 0):
        """Records a call that is not one NumPy function: `out` is what NumPy returned for it.
        For a slice, which Python writes with brackets, and a power, which it writes `**`. `signal` is
        how many epsilons of the largest number of the whole answer each number may be away: for a transform."""
        lines = [f"case {label}", f"tol {tol}"] + ([f"whole {whole}"] if whole else []) + ([f"signal {signal}"] if signal else [])
        lines += [argument_text(k, v) for k, v in args.items()]
        lines.append(f"out {array_text(out)}")
        self.by_function.setdefault(function, []).extend(lines)

    def add_result_type(self, a: str, b: str):
        """What NumPy says two dtypes become. The standard's `result_type` returns a dtype, not
        an array, so the case is written with empty arrays: only their dtypes are read."""
        out = np.result_type(np.dtype(a), np.dtype(b))
        lines = [f"case {a}+{b}", "tol 0",
                 f"in x1 {array_text(np.empty(0, dtype=a))}",
                 f"in x2 {array_text(np.empty(0, dtype=b))}",
                 f"out {array_text(np.empty(0, dtype=out))}"]
        self.by_function.setdefault("result_type", []).extend(lines)


    def add_result_types(self, dtypes: tuple[str, ...]):
        """What NumPy says three dtypes or more become, together. Not always what they become two at
        a time: int8 and uint16 make int32, which with a float32 makes float64, where the three
        together make float32."""
        out = np.result_type(*[np.dtype(d) for d in dtypes])
        lines = [f"case {'+'.join(dtypes)}", "tol 0"]
        lines += [f"in x{k} {array_text(np.empty(0, dtype=d))}" for k, d in enumerate(dtypes)]
        lines.append(f"out {array_text(np.empty(0, dtype=out))}")
        self.by_function.setdefault("result_type_many", []).extend(lines)


# Every dtype of the standard, and the pairs nimarray refuses where NumPy answers float64
# (decision 0012): uint64 with a signed integer. Those pairs have no case; the tests expect
# the refusal.
DTYPES = ["bool", "int8", "int16", "int32", "int64", "uint8", "uint16", "uint32", "uint64",
          "float32", "float64", "complex64", "complex128"]
SIGNED = ["int8", "int16", "int32", "int64"]


def refused(a: str, b: str) -> bool:
    return (a == "uint64" and b in SIGNED) or (b == "uint64" and a in SIGNED)


def mixed_values(label: str, dtype: str, n: int = 12) -> np.ndarray:
    """Small numbers of a dtype, for the cases that mix two dtypes."""
    r = rng(label)
    if dtype == "bool":
        return r.randint(0, 2, size=n).astype(bool)
    if dtype.startswith("float"):
        return uniform(r, n).astype(dtype)
    info = np.iinfo(dtype)
    values = r.randint(max(info.min, -100), min(info.max, 100) + 1, size=n).astype(dtype)
    values[0], values[1] = info.max, info.min
    return values


BROADCASTS = [((3, 1), (1, 4)), ((4,), (3, 4)), ((3, 4), (4,)), ((), (3, 4)), ((3, 4), ()),
              ((2, 1, 3), (4, 1)), ((1,), (5,)), ((2, 3), (2, 3)), ((0,), (1,)), ((2, 0), (1, 1)),
              ((), ()), ((1, 1), (1,))]
SLICES = [(None, None, None), (1, None, None), (None, 3, None), (2, 5, None), (None, None, 2),
          (1, None, 2), (None, None, -1), (None, None, -2), (5, 1, -1), (5, None, -2), (-3, None, None),
          (None, -2, None), (-5, -1, 2), (10, 20, None), (-20, 3, None), (3, 3, None), (4, 2, None),
          (2, 4, -1), (None, None, 3), (6, None, -3), (20, None, -1), (None, -20, -1), (0, 7, 7), (6, 0, -7)]


def shape_label(shape) -> str:
    return "x".join(str(n) for n in shape) if shape else "scalar"


def slice_label(start, stop, step) -> str:
    return ":".join("" if v is None else str(v) for v in (start, stop, step))


def shaped(label: str, dtype: str, shape: tuple[int, ...]) -> np.ndarray:
    """Small numbers of a dtype in a shape."""
    n = int(np.prod(shape, dtype=int))
    return mixed_values(label, dtype, max(n, 2))[:n].reshape(shape)


def build() -> Cases:
    c = Cases()

    # arithmetic that IEEE 754 defines exactly: the same bits everywhere
    for dt in FLOATS:
        e1, e2 = pairs(float_edges(dt))
        r1, r2 = float_randoms(f"{dt}/a", dt, 48), float_randoms(f"{dt}/b", dt, 48)
        for f in ["add", "subtract", "multiply", "divide"]:
            c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2})
            c.add(f, f"{dt}/random", {"x1": r1, "x2": r2})
        for f in ["equal", "less"]:
            c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2})
        x = np.concatenate([float_edges(dt), float_randoms(f"{dt}/u", dt, 40)])
        for f in ["negative", "abs", "sqrt", "floor", "ceil", "trunc"]:
            c.add(f, f"{dt}/edges-and-random", {"x": x})
        # the functions no standard defines to the last bit: NumPy's own answer depends on the
        # machine it runs on, so these are compared within a tolerance (decision 0009)
        for f in ["exp", "log", "sin", "cos"]:
            c.add(f, f"{dt}/edges-and-random", {"x": x}, tol=TOLERANCE[f])

    # integers: NumPy wraps around, and has its own answers for division
    for dt in INTS:
        e1, e2 = pairs(int_edges(dt))
        r1, r2 = int_randoms(f"{dt}/a", dt), int_randoms(f"{dt}/b", dt)
        for f in ["add", "subtract", "multiply", "floor_divide", "remainder", "equal", "less"]:
            c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2})
            if f not in ("equal", "less"):
                c.add(f, f"{dt}/random", {"x1": r1, "x2": r2})
        x = np.concatenate([int_edges(dt), int_randoms(f"{dt}/u", dt)])
        for f in ["negative", "abs"]:
            c.add(f, f"{dt}/edges-and-random", {"x": x})

    # booleans
    b1, b2 = pairs(np.array([False, True]))
    for f in ["logical_and", "logical_or", "logical_xor"]:
        c.add(f, "bool/all", {"x1": b1, "x2": b2})
    c.add("logical_not", "bool/all", {"x": np.array([False, True])})

    # promotion: what two dtypes become (the standard's table, and NumPy where it is silent;
    # decision 0012), then an addition of every two real dtypes, to see the values convert
    for a in DTYPES:
        for b in DTYPES:
            if not refused(a, b):
                c.add_result_type(a, b)
    real = [d for d in DTYPES if not d.startswith("complex")]
    for k, a in enumerate(real):
        for b in real[k + 1:]:
            if not refused(a, b):
                c.add("add", f"mixed/{a}+{b}",
                      {"x1": mixed_values(f"mixed/{a}+{b}/1", a), "x2": mixed_values(f"mixed/{a}+{b}/2", b)})

    # broadcasting: two shapes that become one. The shapes are the rule's cases: an axis of
    # length 1 stretched, an axis that is missing, an array with no axis, an empty array.
    for dt in ["float64", "float32", "int8", "uint64"]:
        for s1, s2 in BROADCASTS:
            x1 = shaped(f"broadcast/{dt}/1/{s1}{s2}", dt, s1)
            x2 = shaped(f"broadcast/{dt}/2/{s1}{s2}", dt, s2)
            label = f"broadcast/{dt}/{shape_label(s1)}+{shape_label(s2)}"
            for f in ["add", "subtract", "multiply", "equal", "less"]:
                c.add(f, label, {"x1": x1, "x2": x2})
            c.add("divide" if dt.startswith("float") else "floor_divide", label, {"x1": x1, "x2": x2})
    c.add("logical_and", "broadcast/bool/2x1+3", {"x1": np.array([[True], [False]]), "x2": np.array([True, False, True])})
    c.add("add", "broadcast/mixed/int8-3x1+float32-4",
          {"x1": shaped("broadcast/mixed/1", "int8", (3, 1)), "x2": shaped("broadcast/mixed/2", "float32", (4,))})

    # views: the same numbers read another way. What is compared is the values in reading
    # order; that nothing was copied is checked by the tests, against NumPy's strides
    # (reference/chains.nim, written by tools/chains.py).
    for dt in ["float64", "int16", "bool"]:
        x = shaped(f"views/{dt}", dt, (2, 3, 4))
        for shape in [(24,), (6, 4), (4, 6), (2, 12), (3, 2, 4), (2, 3, 2, 2), (1, 24, 1), (-1, 8), (3, -1)]:
            c.add("reshape", f"{dt}/2x3x4-to-{shape_label(shape)}", {"x": x, "shape": shape})
        for axes in [(0, 1, 2), (2, 1, 0), (1, 0, 2), (0, 2, 1), (2, 0, 1), (-1, 0, 1)]:
            c.add("permute_dims", f"{dt}/2x3x4-axes-{shape_label(axes)}", {"x": x, "axes": axes})
        c.add("matrix_transpose", f"{dt}/2x3x4", {"x": x})
        c.add("matrix_transpose", f"{dt}/3x4", {"x": x[0]})
        for axis in [None, 0, 1, 2, -1, (0, 2)]:
            c.add("flip", f"{dt}/2x3x4-axis-{shape_label(axis) if isinstance(axis, tuple) else axis}", {"x": x, "=axis": axis})
        c.add("reshape", f"{dt}/scalar-to-1x1", {"x": x[0, 0, :1].reshape(()), "shape": (1, 1)})
        c.add("reshape", f"{dt}/empty-0x3-to-3x0", {"x": x[:0, :, 0], "shape": (3, 0)})
        for s1, shape in [((4,), (3, 4)), ((3, 1), (3, 4)), ((1,), (2, 3)), ((), (2, 2)), ((1, 4), (2, 3, 4)), ((2, 1, 4), (2, 3, 4))]:
            c.add("broadcast_to", f"{dt}/{shape_label(s1)}-to-{shape_label(shape)}",
                  {"x": shaped(f"broadcast_to/{dt}/{s1}", dt, s1), "shape": shape})
        # a slice along one axis, with Python's rules: every start, stop and step worth trying
        row = shaped(f"slice/{dt}", dt, (7,))
        for start, stop, step in SLICES:
            c.add_call("slice", f"{dt}/7/{slice_label(start, stop, step)}",
                       {"x": row, "axis": 0, "start": start, "stop": stop, "step": step}, row[start:stop:step])
        for axis in [0, 1, 2, -1]:
            index = [slice(None)] * (axis % 3) + [slice(1, None, 2)]
            c.add_call("slice", f"{dt}/2x3x4/axis{axis}/1::2",
                       {"x": x, "axis": axis, "start": 1, "stop": None, "step": 2}, x[tuple(index)])

    # a reduction, to carry shapes and keyword arguments: NumPy does not add left to right
    for dt in FLOATS:
        r = rng(f"sum/{dt}")
        for n in [0, 1, 7, 8, 9, 100, 129, 1000]:
            c.add("sum", f"{dt}/n{n}", {"x": uniform(r, n).astype(dt)})
        m = uniform(r, (3, 4)).astype(dt)
        c.add("sum", f"{dt}/3x4", {"x": m})
        c.add("sum", f"{dt}/3x4-axis0", {"x": m, "=axis": 0})
        c.add("sum", f"{dt}/3x4-axis1-keepdims", {"x": m, "=axis": 1, "=keepdims": True})
        c.add("sum", f"{dt}/3x4-axes", {"x": m, "=axis": (0, 1)})
    build_thirty(c)
    build_operators(c)
    build_array_indices(c)
    build_blocks(c)
    build_elementwise(c)
    build_formula_gaps(c)
    build_shapes(c)
    build_products(c)
    build_fourier(c)
    build_random(c)
    build_casting(c)
    return c


def build_casting(c: Cases):
    """Casting, the limits of a dtype and inspection (the step casting-inspection)."""
    real = [d for d in DTYPES if not d.startswith("complex")]

    # every real dtype to every other: the edges and random numbers. A float is cast to an integer
    # only where the integer can hold it, its fraction cut off: outside, C leaves the answer
    # undefined, and NumPy's own moves (decision 0047)
    for a in real:
        for b in real:
            if a.startswith("float"):
                x = np.concatenate([float_edges(a), float_randoms(f"astype/{a}", a, 40)])
                if "int" in b:
                    info = np.iinfo(b)
                    inside = [float(v) for v in (info.min, info.min / 2, info.max // 2, info.max // 3)]
                    more = np.array(inside + [-0.9, 0.9, 1.9, -1.9, 126.5, 99.99, -99.99], dtype=a)
                    x = np.concatenate([x, more, float_randoms(f"astype/{a}/{b}", a, 40)])
                    # two to the bits, exact as a float, which int(info.max) is not
                    top = 2.0 ** (info.bits - (1 if info.min < 0 else 0))
                    x = x[np.isfinite(x)]
                    x = x[(np.trunc(x) < top) & (np.trunc(x) >= float(info.min))]
            elif a == "bool":
                x = np.array([True, False, True])
            else:
                x = np.concatenate([int_edges(a), int_randoms(f"astype/{a}", a)])
            c.add_call("astype", f"{a}-to-{b}", {"x": x, "dtype": b}, x.astype(b))
    for view in ["transposed", "every-second", "reversed"]:
        x = shaped(f"astype/{view}", "float64", (3, 4))
        c.add_call("astype", f"float64-to-int32/3x4-{view}", {"x": x, "view": view, "dtype": "int32"},
                   VIEWS[view](x).astype("int32"))

    for a in DTYPES:
        for b in DTYPES:
            c.add_call("can_cast", f"{a}-to-{b}", {"x": np.empty(0, dtype=a), "dtype": b},
                       np.can_cast(np.dtype(a), np.dtype(b)))
    for dt in ["float32", "float64", "complex64", "complex128"]:
        info = np.finfo(dt)
        for field in ["bits", "eps", "max", "min", "smallest_normal"]:
            value = getattr(info, field)
            c.add_call("finfo", f"{dt}/{field}", {"x": np.empty(0, dtype=dt), "field": field},
                       np.int64(value) if field == "bits" else np.dtype(info.dtype).type(value))
    for dt in DTYPES:
        if "int" in dt:
            info = np.iinfo(dt)
            for field in ["bits", "max", "min"]:
                c.add_call("iinfo", f"{dt}/{field}", {"x": np.empty(0, dtype=dt), "field": field},
                           np.int64(info.bits) if field == "bits" else np.dtype(dt).type(getattr(info, field)))

    # three dtypes together: their order does not matter to NumPy, checked here, so each three has
    # one case. The ones nimarray refuses (a uint64 with a signed integer and no float beside
    # them; decision 0012) have none
    for three in itertools.combinations_with_replacement(DTYPES, 3):
        assert len({np.result_type(*order) for order in itertools.permutations(three)}) == 1
        integers = not any(d[0] in "fc" for d in three)
        if not (integers and "uint64" in three and any(d in SIGNED for d in three)):
            c.add_result_types(three)
    # a dtype with a plain number, which has a kind and no dtype of its own
    for dt in DTYPES:
        for value in [True, 1, -1, 300, 1.5]:
            out = np.result_type(np.dtype(dt), value)
            c.add_call("result_type_number", f"{dt}+{value}", {"x": np.empty(0, dtype=dt), "number": value},
                       np.empty(0, dtype=out))
    # concat promotes all its arrays together: int8 and uint16 beside a float32 are float32
    c.add_call("concat", "mixed/int8+uint16+float32",
               {"x0": np.array([1, -2], "int8"), "x1": np.array([3], "uint16"), "x2": np.array([0.1], "float32"), "axis": 0},
               np.concatenate([np.array([1, -2], "int8"), np.array([3], "uint16"), np.array([0.1], "float32")]))

    # sum and prod with the dtype they add in: the numbers are cast first
    for f in ["sum", "prod"]:
        for a, b in [("float64", "float32"), ("float32", "float64"), ("int8", "int8"), ("int8", "float32"),
                     ("int64", "int16"), ("uint8", "uint8"), ("uint8", "int32"), ("bool", "bool"), ("bool", "uint8"),
                     ("int8", "uint64"), ("float64", "int64"), ("float32", "bool"), ("int32", "bool")]:
            x = shaped(f"{f}/dtype/{a}+{b}", a, (3, 4))
            for axis in [None, 0, 1, (0, 1)]:
                c.add(f, f"{a}-as-{b}/3x4-{axis_label(axis)}", {"x": x, "=axis": axis, "=dtype": b})
            c.add(f, f"{a}-as-{b}/3x4-axis1-keepdims", {"x": x, "=axis": 1, "=dtype": b, "=keepdims": True})
    # NumPy casts 8192 numbers at a time and adds each part on its own
    x = (rng("sum/dtype/long").randint(-2000, 2000, size=8400) / 1000.0)
    c.add("sum", "float64-as-float32/8400", {"x": x, "=dtype": "float32"})
    c.add("sum", "float64-as-float32/84x100", {"x": x.reshape(84, 100), "=dtype": "float32"})

    # an array of one integer as an index: Python's `__index__`
    for dt in ["int8", "uint64", "int64"]:
        table = shaped("index/table", "float32", (3, 4))
        at = np.array(2, dtype=dt)
        c.add_call("index_array", f"{dt}/3x4", {"x": table, "at": at}, table[at])

    # what the library says of itself
    about = np.__array_namespace_info__()
    for kind, dt in about.default_dtypes().items():
        c.add_call("default_dtypes", kind.replace(" ", "-"), {"kind": kind.replace(" ", "-")}, np.empty(0, dtype=dt))
    for kind in ["bool", "signed integer", "unsigned integer", "integral", "real floating", "complex floating", "numeric"]:
        # one bool per dtype, in the order of DTYPES
        names = about.dtypes(kind=kind)
        c.add_call("dtypes", kind.replace(" ", "-"), {"kind": kind.replace(" ", "-")}, np.array([d in names for d in DTYPES]))


# ---------------------------------------------------------------------------------------------
# the first thirty functions (the step The first thirty functions)

REAL = ["bool", "int8", "int16", "int32", "int64", "uint8", "uint16", "uint32", "uint64",
        "float32", "float64"]
SOME = ["bool", "int8", "int64", "uint8", "uint64", "float32", "float64"]

# A view of the input, made on both sides before the call: NumPy's answer for a float depends
# on the order it adds in, and the order depends on how the array lies in memory.
VIEWS = {
    "whole": lambda a: a,
    "reversed": lambda a: a[::-1],
    "every-second": lambda a: a[::2],
    "transposed": lambda a: a.T,
}


def axis_label(axis) -> str:
    if axis is None:
        return "all"
    if isinstance(axis, tuple):
        return "axes" + "+".join(str(a) for a in axis)
    return f"axis{axis}"


def special_values(dtype: str) -> np.ndarray:
    """A short array with the values that make a function choose: zeros of both signs, a NaN,
    infinities, repeats, the ends of an integer."""
    if dtype == "bool":
        return np.array([True, False, False, True, True, False])
    if dtype.startswith("float"):
        return np.array([2.5, -0.0, 0.0, math.nan, -1.5, math.inf, 2.5, -math.inf, 0.0, -0.0,
                         math.nan, 1e-3, -1.5, 7.0], dtype=dtype)
    info = np.iinfo(dtype)
    values = [3, 0, info.max, 1, 3, info.min, 0, 2, info.max, 1, 2, 3]
    return np.array(values, dtype=dtype)


def build_thirty(c: Cases):
    # ---- creation. `empty` promises a dtype and a shape and no values: nimarray's are zeros,
    # and the case holds zeros, so only the dtype and the shape are NumPy's.
    for dt in REAL:
        for shape in [(0,), (3,), (2, 3), (), (2, 0, 2)]:
            label = f"{dt}/{shape_label(shape)}"
            c.add("zeros", label, {"shape": shape, "=dtype": dt})
            c.add("ones", label, {"shape": shape, "=dtype": dt})
            c.add_call("empty", label, {"shape": shape, "dtype": dt}, np.zeros(shape, dtype=dt))
        x = shaped(f"like/{dt}", dt, (2, 3))
        c.add("zeros_like", f"{dt}/2x3", {"x": x})
        c.add("ones_like", f"{dt}/2x3", {"x": x})
        c.add_call("empty_like", f"{dt}/2x3", {"x": x}, np.zeros_like(x))
    for value in [0, 7, -3, 2.5, -0.0, math.inf, math.nan, True, False]:
        name = repr(value)
        c.add("full", f"default/{name}", {"shape": (2, 2), "fill_value": value})
        for dt in ["float32", "float64"] + (["int8", "int64", "uint8", "bool"] if isinstance(value, (bool, int)) and value >= 0 else []):
            c.add("full", f"{dt}/{name}", {"shape": (3,), "fill_value": value, "=dtype": dt})
            if not isinstance(value, bool):
                c.add("full_like", f"{dt}/{name}", {"x": np.zeros((2, 2), dtype=dt), "fill_value": value})
    for start, stop, step in [(0, 5, 1), (2, 11, 3), (5, 0, -1), (10, -10, -3), (0, 0, 1), (3, 1, 1),
                              (-4, 4, 2), (0, 100, 7)]:
        label = f"{start}:{stop}:{step}"
        c.add("arange", f"int64/{label}", {"start": start, "stop": stop, "step": step})
        for dt in ["int8", "uint8", "float32", "float64"]:
            if dt == "uint8" and min(start, stop) < 0:
                continue
            c.add("arange", f"{dt}/{label}", {"start": start, "stop": stop, "step": step, "=dtype": dt})
    for start, stop, step in [(0.0, 1.0, 0.1), (1.0, 2.0, 0.1), (0.0, 1.0, 0.25), (1.0, 0.0, -0.3),
                              (0.5, 10.0, 1.5), (-1.0, 1.0, 1 / 3), (0.0, 0.0, 0.5), (1e6, 1e6 + 1, 0.1),
                              (0.1, 0.7, 0.1), (3.0, 3.5, 1.0)]:
        label = f"{start}:{stop}:{step}"
        c.add("arange", f"float64/{label}", {"start": start, "stop": stop, "step": step})
        c.add("arange", f"float32/{label}", {"start": start, "stop": stop, "step": step, "=dtype": "float32"})
    for start, stop in [(0.0, 1.0), (1.0, 0.0), (-2.5, 7.25), (0.1, 0.7), (1e-3, 1e3), (5.0, 5.0), (0.0, 1 / 3)]:
        for num in [0, 1, 2, 3, 5, 10, 11, 50]:
            for endpoint in [True, False]:
                label = f"{start}:{stop}/n{num}{'' if endpoint else '-open'}"
                c.add("linspace", f"float64/{label}", {"start": start, "stop": stop, "num": num, "=endpoint": endpoint})
                c.add("linspace", f"float32/{label}", {"start": start, "stop": stop, "num": num, "=endpoint": endpoint, "=dtype": "float32"})
    for start, stop, num in [(0, 10, 5), (0, 10, 11), (-5, 5, 4), (0, 1, 3), (10, 0, 7)]:
        c.add("linspace", f"ints/{start}:{stop}/n{num}", {"start": start, "stop": stop, "num": num})
        c.add("linspace", f"int64/{start}:{stop}/n{num}", {"start": start, "stop": stop, "num": num, "=dtype": "int64"})

    # ---- reductions
    def reduce_cases(f: str, dtypes: list[str], floats_matter: bool):
        for dt in dtypes:
            isfloat = dt.startswith("float")
            sizes = [1, 2, 7, 8, 9, 16, 100, 129, 1000] if isfloat and floats_matter else [1, 2, 9]
            empty_ok = f not in ("max", "min")
            for n in ([0] if empty_ok else []) + sizes:
                c.add(f, f"{dt}/n{n}", {"x": mixed_values(f"{f}/{dt}/n{n}", dt, max(n, 2))[:n]})
            c.add(f, f"{dt}/special", {"x": special_values(dt)})
            if isfloat:
                finite = special_values(dt)
                finite = finite[np.isfinite(finite)]
                c.add(f, f"{dt}/zeros", {"x": finite})
                c.add(f, f"{dt}/minus-zeros", {"x": np.array([-0.0, -0.0], dtype=dt)})
                c.add(f, f"{dt}/zeros-both", {"x": np.array([0.0, -0.0, 0.0, -0.0, -0.0], dtype=dt)})
            for shape, axes in [((3, 4), [None, 0, 1, -1, -2, (0, 1), (1, 0)]),
                                ((2, 3, 4), [None, 0, 1, 2, (0, 2), (1, 2), (0, 1), (0, 1, 2), ()]),
                                ((3, 1), [None, 0, 1]), ((2, 0, 3), [0, 2] if not empty_ok else [None, 0, 1, 2]),
                                ((), [None])]:
                x = shaped(f"{f}/{dt}/{shape}", dt, shape)
                for axis in axes:
                    c.add(f, f"{dt}/{shape_label(shape)}-{axis_label(axis)}", {"x": x, "=axis": axis})
                if len(shape) == 3 and (empty_ok or 0 not in shape):
                    c.add(f, f"{dt}/{shape_label(shape)}-axis1-keepdims", {"x": x, "=axis": 1, "=keepdims": True})
                    c.add(f, f"{dt}/{shape_label(shape)}-all-keepdims", {"x": x, "=keepdims": True})
                    c.add(f, f"{dt}/{shape_label(shape)}-axes-keepdims", {"x": x, "=axis": (0, 2), "=keepdims": True})
            if isfloat and floats_matter:
                # long enough for the order of the additions to show, and read through views
                big = uniform(rng(f"{f}/{dt}/big"), (3, 9, 20)).astype(dt)
                for view, make in VIEWS.items():
                    if f != "sum" and view not in ("whole", "transposed"):
                        continue
                    for axis in ([None, 0, 1, 2, (0, 1), (1, 2), (0, 2)] if view == "whole" and f == "sum" else [None, 0, 2]):
                        c.add_call(f, f"{dt}/3x9x20-{view}-{axis_label(axis)}",
                                   {"x": big, "view": view, "axis": axis}, getattr(np, f)(make(big), axis=axis))
                row = uniform(rng(f"{f}/{dt}/row"), 300).astype(dt)
                for view in ["reversed", "every-second"]:
                    c.add_call(f, f"{dt}/300-{view}", {"x": row, "view": view, "axis": None},
                               getattr(np, f)(VIEWS[view](row)))

    reduce_cases("sum", REAL, True)
    # more items than NumPy gathers at a time (8192), read backwards: 4096 rows, then 4
    tall = uniform(rng("sum/tall"), (4100, 2)).astype("float32")
    c.add_call("sum", "float32/4100x2-reversed-all", {"x": tall, "view": "reversed", "axis": None}, np.sum(tall[::-1]))
    reduce_cases("prod", SOME, True)
    reduce_cases("mean", ["float32", "float64", "int8", "int64", "uint8", "bool"], True)
    reduce_cases("max", REAL, False)
    reduce_cases("min", REAL, False)
    reduce_cases("any", SOME, False)
    reduce_cases("all", SOME, False)
    for dt in ["float32", "float64"]:
        # the largest and the smallest of many, where a tie between zeros or a NaN can sit anywhere
        r = rng(f"extremes/{dt}")
        for n in [3, 8, 17, 64, 200]:
            x = uniform(r, n).astype(dt)
            x[r.randint(0, n, size=max(n // 4, 1))] = 0.0
            x[r.randint(0, n, size=max(n // 8, 1))] = -0.0
            for f in ["max", "min"]:
                c.add(f, f"{dt}/zeros-among-{n}", {"x": np.abs(x) if f == "min" else -np.abs(x)})
                y = x.copy()
                y[r.randint(0, n)] = math.nan
                c.add(f, f"{dt}/nan-among-{n}", {"x": y})

    # ---- elementwise
    for dt in REAL:
        isfloat = dt.startswith("float")
        if isfloat:
            x = np.concatenate([float_edges(dt), float_randoms(f"{dt}/thirty", dt, 24)])
            halves = np.array([0.5, 1.5, 2.5, 3.5, -0.5, -1.5, -2.5, 0.49999999999999994, -0.2, 0.2,
                               4503599627370496.5, 1e300, -1e300, 8388608.5, 8388607.5, 0.7, -0.7], dtype=dt)
            c.add("round", f"{dt}/halves", {"x": halves})
        elif dt == "bool":
            x = np.array([False, True])
        else:
            x = np.concatenate([int_edges(dt), int_randoms(f"{dt}/thirty", dt)])
        for f in ["isnan", "isfinite"]:
            c.add(f, f"{dt}/edges-and-random", {"x": x})
        if dt != "bool":
            c.add("round", f"{dt}/edges-and-random", {"x": x})
            e = float_edges(dt) if isfloat else int_edges(dt)
            e1, e2 = pairs(e)
            for f in ["maximum", "minimum"]:
                c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2})
                c.add(f, f"{dt}/broadcast", {"x1": shaped(f"{f}/{dt}/1", dt, (3, 1)), "x2": shaped(f"{f}/{dt}/2", dt, (4,))})
            lo, hi = (-0.5, 1.25) if isfloat else (2, 9)
            c.add_call("clip", f"{dt}/scalars", {"x": x, "min": lo, "max": hi}, np.clip(x, lo, hi))
            c.add_call("clip", f"{dt}/min-only", {"x": x, "min": lo, "max": None}, np.clip(x, lo, None))
            c.add_call("clip", f"{dt}/max-only", {"x": x, "min": None, "max": hi}, np.clip(x, None, hi))
            los = shaped(f"clip/{dt}/lo", dt, (4,))
            his = np.maximum(los, shaped(f"clip/{dt}/hi", dt, (4,)))
            m = shaped(f"clip/{dt}/x", dt, (3, 4))
            c.add_call("clip", f"{dt}/arrays", {"x": m, "min": los, "max": his}, np.clip(m, los, his))
        else:
            c.add("maximum", "bool/all", {"x1": np.array([False, False, True, True]), "x2": np.array([False, True, False, True])})
            c.add("minimum", "bool/all", {"x1": np.array([False, False, True, True]), "x2": np.array([False, True, False, True])})
    c.add_call("clip", "int8/float-bounds", {"x": np.array([1, 5, 9], dtype="int8"), "min": 2.5, "max": 7.5},
               np.clip(np.array([1, 5, 9], dtype="int8"), 2.5, 7.5))
    c.add("maximum", "mixed/int8+float32", {"x1": shaped("maximum/mixed/1", "int8", (4,)), "x2": shaped("maximum/mixed/2", "float32", (4,))})
    for dt in REAL:
        x1, x2 = shaped(f"where/{dt}/1", dt, (3, 4)), shaped(f"where/{dt}/2", dt, (3, 4))
        cond = rng(f"where/{dt}/c").randint(0, 2, size=(3, 4)).astype(bool)
        c.add("where", f"{dt}/3x4", {"condition": cond, "x1": x1, "x2": x2})
        c.add("where", f"{dt}/broadcast-values", {"condition": cond, "x1": x1[:, :1], "x2": x2[0]})
        c.add("where", f"{dt}/broadcast-condition", {"condition": cond[0], "x1": x1, "x2": x2[0, 0]})
        c.add("where", f"{dt}/all-broadcast", {"condition": cond[:, :1], "x1": x1[0], "x2": x2[:1, :1]})
        c.add("where", f"{dt}/transposed", {"condition": cond.T, "x1": x1.T, "x2": x2.T[::-1]})
    c.add("where", "mixed/int8+float32", {"condition": np.array([True, False, True]),
                                         "x1": shaped("where/mixed/1", "int8", (3,)), "x2": shaped("where/mixed/2", "float32", (3,))})
    c.add("where", "mixed/bool+uint8", {"condition": np.array([True, False, True]),
                                       "x1": np.array([True, True, False]), "x2": shaped("where/mixed/3", "uint8", (3,))})
    c.add("where", "empty", {"condition": np.zeros((0, 3), dtype=bool), "x1": np.zeros((0, 3)), "x2": np.zeros((3,))})

    # ---- running totals and differences
    for dt in SOME:
        isfloat = dt.startswith("float")
        for f in ["cumulative_sum", "cumulative_prod"]:
            for n in [0, 1, 5, 40]:
                x = mixed_values(f"{f}/{dt}/n{n}", dt, max(n, 2))[:n]
                c.add(f, f"{dt}/n{n}", {"x": x})
                c.add(f, f"{dt}/n{n}-with-initial", {"x": x, "=include_initial": True})
            m = shaped(f"{f}/{dt}/2x3x4", dt, (2, 3, 4))
            for axis in [0, 1, 2, -1]:
                c.add(f, f"{dt}/2x3x4-axis{axis}", {"x": m, "=axis": axis})
            c.add(f, f"{dt}/2x3x4-axis1-with-initial", {"x": m, "=axis": 1, "=include_initial": True})
            c.add_call(f, f"{dt}/3x4-transposed-axis0", {"x": m[0], "view": "transposed", "axis": 0},
                       getattr(np, f)(m[0].T, axis=0))
            if isfloat:
                c.add(f, f"{dt}/special", {"x": special_values(dt)})
        if dt != "bool":
            x = np.concatenate([special_values(dt), mixed_values(f"diff/{dt}", dt, 10)])
            for n in [0, 1, 2, 3]:
                c.add("diff", f"{dt}/n{n}", {"x": x, "=n": n})
            m = shaped(f"diff/{dt}/3x4", dt, (3, 4))
            for axis in [0, 1, -1]:
                c.add("diff", f"{dt}/3x4-axis{axis}", {"x": m, "=axis": axis})
            c.add("diff", f"{dt}/3x4-axis0-n5", {"x": m, "=axis": 0, "=n": 5})
            c.add("diff", f"{dt}/one", {"x": x[:1]})

    # ---- joining and repeating. Several arrays are the arguments x0, x1, ...
    def several(parts) -> dict:
        return {f"x{k}": p for k, p in enumerate(parts)}

    for dt in SOME:
        a, b, d = (shaped(f"join/{dt}/{k}", dt, (2, 3)) for k in "abd")
        for axis in [0, 1, -1, -2]:
            c.add_call("concat", f"{dt}/2x3+2x3+2x3-axis{axis}", {**several([a, b, d]), "axis": axis}, np.concat([a, b, d], axis=axis))
            c.add_call("stack", f"{dt}/2x3+2x3-axis{axis}", {**several([a, b]), "axis": axis}, np.stack([a, b], axis=axis))
        c.add_call("stack", f"{dt}/2x3+2x3-axis2", {**several([a, b]), "axis": 2}, np.stack([a, b], axis=2))
        c.add_call("concat", f"{dt}/flattened", {**several([a, b[0], d[:1, :2]]), "axis": None}, np.concat([a, b[0], d[:1, :2]], axis=None))
        c.add_call("concat", f"{dt}/2x3+1x3+0x3", {**several([a, b[:1], d[:0]]), "axis": 0}, np.concat([a, b[:1], d[:0]], axis=0))
        c.add_call("concat", f"{dt}/views", {**several([a.T, b.T[::-1], d[:, ::-1].T]), "axis": 1},
                   np.concat([a.T, b.T[::-1], d[:, ::-1].T], axis=1), )
        c.add_call("concat", f"{dt}/one", {**several([a]), "axis": 0}, np.concat([a], axis=0))
        row = shaped(f"join/{dt}/row", dt, (4,))
        c.add_call("stack", f"{dt}/rows", {**several([row, row[::-1], row]), "axis": 0}, np.stack([row, row[::-1], row]))
        for axis in [None, 0, 1, -1]:
            for repeats in [0, 1, 3]:
                c.add("repeat", f"{dt}/2x3-{repeats}-times-{axis_label(axis)}", {"x": a, "repeats": repeats, "=axis": axis})
        c.add("repeat", f"{dt}/2x3-each-axis1", {"x": a, "repeats": np.array([2, 0, 1]), "=axis": 1})
        c.add("repeat", f"{dt}/2x3-each-all", {"x": a, "repeats": np.array([1, 0, 2, 3, 0, 1])})
        c.add("repeat", f"{dt}/2x3-each-axis0", {"x": a, "repeats": np.array([3, 2]), "=axis": 0})
    c.add_call("concat", "mixed/int8+float32", several([shaped("join/mixed/1", "int8", (3,)), shaped("join/mixed/2", "float32", (2,))]) | {"axis": 0},
               np.concat([shaped("join/mixed/1", "int8", (3,)), shaped("join/mixed/2", "float32", (2,))]))
    c.add_call("concat", "mixed/bool+uint8+int16", several([np.array([True]), shaped("join/mixed/3", "uint8", (2,)), shaped("join/mixed/4", "int16", (2,))]) | {"axis": 0},
               np.concat([np.array([True]), shaped("join/mixed/3", "uint8", (2,)), shaped("join/mixed/4", "int16", (2,))]))
    c.add_call("stack", "mixed/int8+float32", several([shaped("join/mixed/1", "int8", (3,)), shaped("join/mixed/5", "float32", (3,))]) | {"axis": 0},
               np.stack([shaped("join/mixed/1", "int8", (3,)), shaped("join/mixed/5", "float32", (3,))]))

    # ---- sorting and searching. `stable` is what the standard asks by default: with it the
    # order of equal items is defined, and NumPy's answer is one answer.
    for dt in REAL:
        isfloat = dt.startswith("float")
        r = rng(f"sort/{dt}")
        rows = [special_values(dt)]
        for n in [0, 1, 2, 17, 100]:
            x = mixed_values(f"sort/{dt}/n{n}", dt, max(n, 2))[:n]
            if n >= 17 and dt != "bool":
                x[r.randint(0, n, size=n // 3)] = x[0]          # repeats
            if n >= 17 and isfloat:
                x[r.randint(0, n, size=3)] = 0.0
                x[r.randint(0, n, size=3)] = -0.0
            rows.append(x)
        for x in rows:
            for descending in [False, True]:
                label = f"{dt}/n{len(x)}{'-descending' if descending else ''}"
                c.add("sort", label, {"x": x, "=stable": True, "=descending": descending})
                c.add("argsort", label, {"x": x, "=stable": True, "=descending": descending})
        m = shaped(f"sort/{dt}/3x4x5", dt, (3, 4, 5))
        if dt != "bool":
            m[1] = m[0][::-1]
        for axis in [0, 1, 2, -1]:
            c.add("sort", f"{dt}/3x4x5-axis{axis}", {"x": m, "=axis": axis, "=stable": True})
            c.add("argsort", f"{dt}/3x4x5-axis{axis}", {"x": m, "=axis": axis, "=stable": True})
        c.add("argsort", f"{dt}/3x4x5-axis1-descending", {"x": m, "=axis": 1, "=stable": True, "=descending": True})
        c.add_call("sort", f"{dt}/4x5-transposed-axis0", {"x": m[0], "view": "transposed", "axis": 0, "stable": True},
                   np.sort(m[0].T, axis=0, stable=True))
        if dt == "bool":
            continue
        base = np.sort(np.concatenate([special_values(dt), mixed_values(f"search/{dt}", dt, 12)]), stable=True)
        probes = np.concatenate([special_values(dt), mixed_values(f"search/{dt}/v", dt, 12)])
        for side in ["left", "right"]:
            c.add("searchsorted", f"{dt}/{side}", {"x1": base, "x2": probes, "=side": side})
            c.add("searchsorted", f"{dt}/{side}-2d", {"x1": base, "x2": probes[:12].reshape(3, 4), "=side": side})
            c.add("searchsorted", f"{dt}/{side}-empty", {"x1": base[:0], "x2": probes[:3], "=side": side})
            c.add("searchsorted", f"{dt}/{side}-one", {"x1": base[:1], "x2": probes, "=side": side})
        order = np.argsort(probes, stable=True)
        c.add("searchsorted", f"{dt}/sorter", {"x1": probes, "x2": base, "=sorter": order})

    for dt in SOME:
        x = special_values(dt)
        m = shaped(f"nonzero/{dt}", dt, (3, 4))
        m[rng(f"nonzero/{dt}/z").randint(0, 2, size=(3, 4)).astype(bool)] = 0
        cube = np.stack([m, m[::-1]])
        for label, a in [("special", x), ("3x4", m), ("2x3x4", cube), ("none", np.zeros((2, 2), dtype=dt)),
                         ("empty", np.zeros((0,), dtype=dt)), ("transposed", m.T)]:
            found = np.nonzero(a)
            c.add_call("nonzero", f"{dt}/{label}", {"x": a}, np.stack(found) if len(found) else np.zeros((0, 0), dtype="int64"))
            c.add("count_nonzero", f"{dt}/{label}", {"x": a})
        c.add("count_nonzero", f"{dt}/3x4-axis0", {"x": m, "=axis": 0})
        c.add("count_nonzero", f"{dt}/2x3x4-axis1-keepdims", {"x": cube, "=axis": 1, "=keepdims": True})
        # the standard does not say in which order the values come, and NumPy's order is the
        # one of its hash table: the case holds them sorted, as nimarray answers
        many = mixed_values(f"unique/{dt}", dt, 60)
        for label, a in [("special", x), ("3x4", m), ("empty", x[:0]), ("one", x[:1]), ("many", many),
                         ("many-of-few", many[rng(f"unique/{dt}/i").randint(0, 5, size=40)])]:
            c.add_call("unique_values", f"{dt}/{label}", {"x": a}, np.sort(np.unique_values(a)))

    # ---- taking by index
    for dt in SOME:
        x = shaped(f"take/{dt}", dt, (3, 4, 5))
        for axis, n in [(0, 3), (1, 4), (2, 5), (-1, 5)]:
            idx = rng(f"take/{dt}/{axis}").randint(0, n, size=7)
            c.add("take", f"{dt}/3x4x5-axis{axis}", {"x": x, "indices": idx, "=axis": axis})
        c.add("take", f"{dt}/negative", {"x": x[0, 0], "indices": np.array([-1, 0, -5, 4, 2, 2])})
        c.add("take", f"{dt}/none", {"x": x[0], "indices": np.zeros((0,), dtype="int64"), "=axis": 1})
        c.add("take", f"{dt}/int32-indices", {"x": x[0], "indices": np.array([1, 0, 3], dtype="int32"), "=axis": 1})
        c.add("take", f"{dt}/uint8-indices", {"x": x[0], "indices": np.array([1, 0, 3], dtype="uint8"), "=axis": 0 - 1})
        c.add("take", f"{dt}/2d-indices", {"x": x[0], "indices": np.array([[1, 0], [3, 3]]), "=axis": 0})
        c.add("take", f"{dt}/transposed", {"x": x.T, "indices": np.array([4, 0, 0, 2]), "=axis": 0})
        c.add("take", f"{dt}/flattened", {"x": x[0], "indices": np.array([19, 0, 7, -1])})

    # ---- the matrix product. NumPy multiplies integers itself, in order, and wraps around. It
    # hands floats to a BLAS library, whose order and rounding depend on the machine: floats that
    # are whole numbers come out exact anyway (the same bits), the others within a tolerance.
    shapes = [((2, 3), (3, 4)), ((3,), (3,)), ((2, 3), (3,)), ((3,), (3, 2)), ((1, 1), (1, 1)),
              ((2, 2, 3), (3, 2)), ((4, 2), (3, 2, 5)), ((2, 1, 3, 4), (5, 4, 2)), ((0, 3), (3, 2)),
              ((2, 0), (0, 3)), ((5, 7), (7, 6)), ((7,), (2, 7, 3))]
    for dt in ["int8", "int32", "int64", "uint8", "uint64", "bool"]:
        for s1, s2 in shapes:
            c.add("matmul", f"{dt}/{shape_label(s1)}@{shape_label(s2)}",
                  {"x1": shaped(f"matmul/{dt}/1/{s1}{s2}", dt, s1), "x2": shaped(f"matmul/{dt}/2/{s1}{s2}", dt, s2)})
    for dt in ["float32", "float64"]:
        for s1, s2 in shapes:
            whole1 = shaped(f"matmul/{dt}/1/{s1}{s2}", "int8", s1).astype(dt)
            whole2 = shaped(f"matmul/{dt}/2/{s1}{s2}", "int8", s2).astype(dt)
            c.add("matmul", f"{dt}/whole/{shape_label(s1)}@{shape_label(s2)}", {"x1": whole1, "x2": whole2})
            r = rng(f"matmul/{dt}/{s1}{s2}")
            n1, n2 = int(np.prod(s1, dtype=int)), int(np.prod(s2, dtype=int))
            x1 = (r.random_sample(n1) + 0.5).astype(dt).reshape(s1)
            x2 = (r.random_sample(n2) + 0.5).astype(dt).reshape(s2)
            c.add("matmul", f"{dt}/positive/{shape_label(s1)}@{shape_label(s2)}", {"x1": x1, "x2": x2}, tol=TOLERANCE["matmul"])
        c.add("matmul", f"{dt}/views", {"x1": shaped(f"matmul/{dt}/v1", "int8", (4, 3)).astype(dt).T[::-1],
                                       "x2": shaped(f"matmul/{dt}/v2", "int8", (5, 4)).astype(dt)[::2].T})
    c.add("matmul", "mixed/int8@float32", {"x1": shaped("matmul/mixed/1", "int8", (2, 3)),
                                          "x2": shaped("matmul/mixed/2", "int8", (3, 2)).astype("float32")})

    # ---- the kinds of dtypes: `isdtype` answers with a bool, written as an array with no axis
    for dt in DTYPES:
        for kind in ["bool", "signed integer", "unsigned integer", "integral", "real floating",
                     "complex floating", "numeric"]:
            c.add_call("isdtype", f"{dt}/{kind.replace(' ', '-')}", {"x": np.empty(0, dtype=dt), "kind": kind.replace(" ", "-")},
                       np.array(np.isdtype(np.dtype(dt), kind)))


# ---------------------------------------------------------------------------------------------
# operators and brackets (the step Operators and brackets)

# What goes between the brackets, written as nimarray writes it (decisions 0026 and 0027): a
# whole number, `^1` from the end, a range that includes its end, `_` for a whole axis, a step
# after a bar, `new` for a new axis. One line per shape of the array it is tried on.
INDICES = {
    (7,): ["0", "3", "^1", "^7", "0..6", "1..3", "2..2", "3..2", "0..^1", "1..^2", "^3..^1", "^7..0",
           "_", "0..6|2", "1..^1|3", "_|2", "_|-1", "_|-3", "^1..0|-1", "5..1|-2", "6..6|-1", "2..3|-1",
           "new", "_,new", "new,1..2", "7..6",
           "2.._", "0.._", "^2.._", "7.._", "_..2", "_..^2", "_..^1", "_..-1", "_.._", "1.._|2", "_..5|3",
           "_.._|-1", "_..3|-1", "4.._|-1", "^3.._|-2", "_..^2|-1"],
    (3, 4): ["1", "^1", "1,2", "^1,^1", "0..1", "0..1,1..2", "_,0", "0..^1,0", "1,_", "^1,1..^1",
             "_|2,1..^1|2", "_|-1,_|-1", "2..0|-1,^1", "_,new", "new", "1,new", "_,new,0", "1..0", "_,3..2",
             "0,0..^1|3", "_,_", "1.._", "_,_..1", "_..^2,2.._", "_..1,_", "1.._|-1,_..^2|2"],
    (2, 3, 4): ["1", "1,2", "1,2,3", "_,_,0", "_,1", "^1,_,1..2", "0..0,_|2,^1", "_,new,_,0", "1,1..^1,_|-2",
                "new,_,new", "_,^1..0|-1"],
}


def nim_index(spec: str, shape: tuple[int, ...], a=None, b=None) -> tuple:
    """The index NumPy takes for what nimarray writes: every number counted from the start and
    inside the axis, so that NumPy's own rules for negative numbers and clipping play no part.
    `a` and `b` between the brackets are arrays, `rest` is the ellipsis."""
    covers = lambda k: k.ndim if k.dtype == bool else 1
    out, axis = [], 0
    for part in spec.split(","):
        if part == "new":
            out.append(None)
            continue
        if part in ("a", "b"):
            out.append(a if part == "a" else b)
            axis += covers(out[-1])
            continue
        if part == "rest":
            out.append(Ellipsis)
            named = sum(covers(a if k == "a" else b) if k in ("a", "b") else k not in ("rest", "new")
                        for k in spec.split(","))
            axis += len(shape) - named
            continue
        n = shape[axis]
        axis += 1
        step = 1
        if "|" in part:
            part, text = part.split("|")
            step = int(text)
        place = lambda t: n - int(t[1:]) if t.startswith("^") else int(t)
        if part == "_":
            out.append(slice(None, None, step))
        elif ".." in part:
            # an end left open with `_` is where the walk starts or stops: the other way round
            # when the step is negative
            low, high = part.split("..")
            first = place(low) if low != "_" else (0 if step > 0 else n - 1)
            last = place(high) if high != "_" else (n - 1 if step > 0 else 0)
            if step > 0:
                out.append(slice(first, last + 1, step) if last >= first else slice(0, 0))
            else:
                out.append(slice(first, last - 1 if last > 0 else None, step) if first >= last else slice(0, 0))
        else:
            out.append(place(part))
    return tuple(out)


def array_indices(shape: tuple[int, ...]):
    """The indices of the step An array between the brackets, for an array of the shape: what is
    written between the brackets, and the arrays `a` and `b` in it. Where NumPy puts the new axis
    first (an array apart from another index), nimarray refuses, and there is no case."""
    mask = lambda label, s: (int_randoms(f"mask/{shape}/{label}", "int8", 64)[:int(np.prod(s))] % 2 == 0).reshape(s)
    at = lambda *v: np.array(v, dtype="int64")
    if shape == ():
        return [("a", np.array(True), None), ("a", np.array(False), None)]
    if shape == (7,):
        return [("a", mask("a", 7), None), ("a", np.zeros(7, bool), None), ("a", np.ones(7, bool), None),
                ("a", at(2, 0, 0, -1), None), ("a", np.array([[0, 1], [6, -7]]), None),
                ("a", np.array([6, 1], dtype="uint8"), None), ("a", np.array([], dtype="int64"), None),
                ("new,a", at(3, 1), None), ("a,new", mask("b", 7), None), ("rest,a", at(5, 5), None)]
    if shape == (3, 4):
        return [("a", mask("a", (3, 4)), None), ("a", mask("r", 3), None), ("_,a", mask("c", 4), None),
                ("1,a", mask("c", 4), None), ("a,^1", mask("r", 3), None), ("0..1,a", mask("c", 4), None),
                ("a,_|2", mask("r", 3), None), ("a", np.zeros((3, 4), bool), None),
                ("a", at(2, 0), None), ("a", at(-1, 0, 2, 2), None), ("_,a", at(3, -4, 1), None),
                ("_|-1,a", at(0, 3), None), ("1,a", at(3, 3, 0), None), ("a,2", at(2, -1), None),
                ("a,1..2", at(1, 0), None), ("_,a", np.array([[0, 1], [2, 3]]), None),
                ("a,b", at(0, 2, 1), at(1, -1, 0)), ("a,b", np.array([[0], [-1]]), at(1, 3)),
                ("a,b", at(2), at(0, 1, 2, 3)), ("b,a", at(0, 1), at(2, 2)),
                ("a,b,new", at(0, 2), at(1, 3)), ("rest,a", at(1, 2), None), ("a,rest", mask("r", 3), None)]
    return [("a", mask("abc", (2, 3, 4)), None), ("a", mask("ab", (2, 3)), None), ("_,a", mask("bc", (3, 4)), None),
            ("1,a", mask("bc", (3, 4)), None), ("a,0", mask("ab", (2, 3)), None), ("_,a", mask("b", 3), None),
            ("_,a,1..2", mask("b", 3), None), ("rest,a", mask("c", 4), None),
            ("a", at(1, 0, 1), None), ("_,a", at(2, -3), None), ("rest,a", at(3, 0), None),
            ("a,b", at(0, 1), at(2, -1)), ("_,a,b", at(0, 2, 2), at(3, -2, 0)), ("1,a,b", at(0, 2), at(3, 3)),
            ("_,a,^1", at(2, 0), None), ("0..0,a,b", at(1, 1), np.array([[0], [3]])),
            ("a,b,_|-1", at(1, 0), at(0, 2)), ("rest,1,a", at(0, 3), None),
            ("rest", None, None), ("rest,0", None, None), ("0,rest,^1", None, None), ("rest,new", None, None),
            ("1,rest", None, None), ("_,1,2,rest", None, None)]


def build_array_indices(c: Cases):
    """An array between the brackets (decision 0048): read, written, and updated in place."""
    def arguments(x, spec, a, b, **more):
        return {"x": x, "index": spec} | {k: v for k, v in (("a", a), ("b", b)) if v is not None} | more

    def label(dt, shape, spec, k):
        return f"{dt}/{shape_label(shape)}/{spec}#{k}"
    for shape in [(), (7,), (3, 4), (2, 3, 4)]:
        for k, (spec, a, b) in enumerate(array_indices(shape)):
            where = nim_index(spec, shape, a, b)
            for dt in ["float64", "int16", "bool"]:
                x = shaped(f"arrays/{dt}/{shape}", dt, shape)
                c.add_call("getitem", label(dt, shape, spec, k), arguments(x, spec, a, b), x[where])
            for dt in ["float32", "uint8", "bool"]:
                x = shaped(f"arrays/{dt}/{shape}", dt, shape)
                picked = x[where].shape
                values = [("number", True if dt == "bool" else 7), ("each", shaped(f"arrays/{dt}/each/{k}", dt, picked))]
                if len(picked) > 1:
                    values.append(("last", shaped(f"arrays/{dt}/last/{k}", dt, picked[-1:])))
                values.append(("one", shaped(f"arrays/{dt}/one", dt, (1,))))
                for name, value in values:
                    out = x.copy()
                    out[where] = value
                    c.add_call("setitem", f"{label(dt, shape, spec, k)}={name}", arguments(x, spec, a, b, value=value), out)
            for f, dt, number in [("iadd", "int16", 3), ("imul", "float64", 0.5), ("ipow", "float64", 2),
                                  ("isub", "float32", 1)]:
                x = shaped(f"arrays/{dt}/{shape}", dt, shape)
                each = shaped(f"arrays/{dt}/update/{k}", dt, x[where].shape)
                for name, value in [("number", number)] + ([] if f == "ipow" else [("each", each)]):
                    out = x.copy()
                    with np.errstate(all="ignore"):
                        out[where] = INPLACE[f](out[where], value)
                    c.add_call(f, f"{label(dt, shape, spec, k)}/{name}", arguments(x, spec, a, b, x2=value), out)


def build_blocks(c: Cases):
    """Every row with every column (decision 0048): `blockAt`, read, written and updated. The block
    is NumPy's `x[np.ix_(rows, columns)]`; an axis kept, `_`, is all its positions."""
    at = lambda *v: np.array(v, dtype="int64")
    mask = lambda *v: np.array(v, dtype=bool)
    cases = [((3, 4), "a,b", at(2, 0), at(3, 0, 1), (0, 1)), ((3, 4), "a,b", at(1, 1, -1), at(-4, 2), (0, 1)),
             ((3, 4), "a,b", mask(1, 0, 1), at(1, 2), (0, 1)), ((3, 4), "a,b", mask(1, 0, 1), mask(0, 1, 1, 1), (0, 1)),
             ((3, 4), "a,b", at(), at(1, 2), (0, 1)), ((2, 3, 4), "a,b", at(1, 0), at(2, 2), (0, 1)),
             ((2, 3, 4), "_,a,b", at(2, 0), at(3, 1), (1, 2)), ((2, 3, 4), "a,_,b", at(1, 0, 1), at(0, 3), (0, 2)),
             ((2, 3, 4), "rest,a,b", at(0, 1), mask(1, 0, 0, 1), (1, 2))]
    for k, (shape, spec, a, b, axes) in enumerate(cases):
        whole = [np.arange(n) for n in shape]
        whole[axes[0]], whole[axes[1]] = a, b
        where = np.ix_(*whole)
        for dt in ["float64", "int16"]:
            x = shaped(f"blocks/{dt}/{shape}", dt, shape)
            label = f"{dt}/{shape_label(shape)}/{spec}#{k}"
            given = {"x": x, "index": spec, "a": a, "b": b}
            c.add_call("block_at", label, given, x[where])
            for name, value in [("number", 7), ("each", shaped(f"blocks/{dt}/each/{k}", dt, x[where].shape))]:
                out = x.copy()
                out[where] = value
                c.add_call("set_block_at", f"{label}={name}", given | {"value": value}, out)
                out = x.copy()
                out[where] += value
                c.add_call("iadd_block_at", f"{label}/{name}", given | {"x2": value}, out)


def build_formula_gaps(c: Cases):
    """What the formulas waited for (the step What the formulas wait for): the variance and the
    standard deviation, and where the largest and the smallest element are."""
    for f in ["var", "std"]:
        for dt in ["float32", "float64", "int8", "int64", "uint8", "uint64", "bool"]:
            for n in [0, 1, 2, 9, 100, 1000]:
                x = mixed_values(f"{f}/{dt}/n{n}", dt, max(n, 2))[:n]
                c.add(f, f"{dt}/n{n}", {"x": x})
                c.add(f, f"{dt}/n{n}-correction1", {"x": x, "=correction": 1})
            c.add(f, f"{dt}/special", {"x": special_values(dt)})
            for shape, axes in [((3, 4), [None, 0, 1, -1, (0, 1)]),
                                ((2, 3, 4), [None, 0, 1, 2, (0, 2), (1, 2), ()]),
                                ((3, 1), [None, 0, 1]), ((2, 0, 3), [0, 1]), ((), [None])]:
                x = shaped(f"{f}/{dt}/{shape}", dt, shape)
                for axis in axes:
                    c.add(f, f"{dt}/{shape_label(shape)}-{axis_label(axis)}", {"x": x, "=axis": axis})
            c.add(f, f"{dt}/2x3x4-axis1-keepdims", {"x": shaped(f"{f}/{dt}/k", dt, (2, 3, 4)), "=axis": 1, "=keepdims": True})
            c.add(f, f"{dt}/2x3x4-all-keepdims", {"x": shaped(f"{f}/{dt}/k", dt, (2, 3, 4)), "=keepdims": True})
            c.add(f, f"{dt}/3x4-axis0-correction1", {"x": shaped(f"{f}/{dt}/c", dt, (3, 4)), "=axis": 0, "=correction": 1})
            c.add(f, f"{dt}/3x4-axis1-correction1.5", {"x": shaped(f"{f}/{dt}/c", dt, (3, 4)), "=axis": 1, "=correction": 1.5})
            c.add(f, f"{dt}/3x4-axis0-correction5", {"x": shaped(f"{f}/{dt}/c", dt, (3, 4)), "=axis": 0, "=correction": 5})
        for dt in FLOATS:
            big = uniform(rng(f"{f}/{dt}/big"), (3, 9, 20)).astype(dt)
            for view, make in VIEWS.items():
                for axis in [None, 0, 1, 2, (0, 2)]:
                    c.add_call(f, f"{dt}/3x9x20-{view}-{axis_label(axis)}", {"x": big, "view": view, "axis": axis},
                               getattr(np, f)(make(big), axis=axis))
            # numbers close together and far from zero: the mean is taken away before the squares
            c.add(f, f"{dt}/far-from-zero", {"x": (uniform(rng(f"{f}/{dt}/far"), 50) + 1e6).astype(dt)})
    for f in ["argmax", "argmin"]:
        for dt in REAL:
            for n in [1, 2, 9, 100]:
                c.add(f, f"{dt}/n{n}", {"x": mixed_values(f"{f}/{dt}/n{n}", dt, max(n, 2))[:n]})
            c.add(f, f"{dt}/special", {"x": special_values(dt)})
            c.add(f, f"{dt}/all-equal", {"x": np.ones(5, dtype=dt)})
            for shape, axes in [((3, 4), [None, 0, 1, -1]), ((2, 3, 4), [None, 0, 1, 2]), ((3, 1), [None, 0, 1]),
                                ((2, 0, 3), [0, 2]), ((), [None])]:
                x = shaped(f"{f}/{dt}/{shape}", dt, shape)
                for axis in axes:
                    c.add(f, f"{dt}/{shape_label(shape)}-{axis_label(axis)}", {"x": x, "=axis": axis})
            x = shaped(f"{f}/{dt}/k", dt, (2, 3, 4))
            c.add(f, f"{dt}/2x3x4-axis1-keepdims", {"x": x, "=axis": 1, "=keepdims": True})
            c.add(f, f"{dt}/2x3x4-all-keepdims", {"x": x, "=keepdims": True})
            for view, make in VIEWS.items():
                for axis in [None, 0]:
                    c.add_call(f, f"{dt}/2x3x4-{view}-{axis_label(axis)}", {"x": x, "view": view, "axis": axis},
                               getattr(np, f)(make(x), axis=axis))
        for dt in FLOATS:
            # the first of equals, the two zeros being equal, and the first NaN before any number
            c.add(f, f"{dt}/zeros-both", {"x": np.array([-0.0, 0.0, -0.0], dtype=dt)})
            c.add(f, f"{dt}/infinities", {"x": np.array([math.inf, -math.inf, math.inf, -math.inf], dtype=dt)})
            c.add(f, f"{dt}/two-nans", {"x": np.array([1.0, math.inf, math.nan, -math.inf, math.nan], dtype=dt)})
            m = np.array([[1.0, math.nan, 3.0], [math.nan, 2.0, 3.0], [0.0, 5.0, 3.0]], dtype=dt)
            for axis in [None, 0, 1]:
                c.add(f, f"{dt}/nans-{axis_label(axis)}", {"x": m, "=axis": axis})


def build_shapes(c: Cases):
    """What is left where an array is made or rearranged, the sets, and the products that are
    not `matmul` (the step Shapes, sets and searching). A function that answers with several
    arrays has a case for each: `part` says which one."""
    def parts(f: str, label: str, args: dict, found, names=None):
        for k, a in enumerate(found):
            part = k if names is None else names[k]
            c.add_call(f, f"{label}/{part}", {**args, "part": part}, a)

    def many(arrays) -> dict:
        return {f"x{k}": a for k, a in enumerate(arrays)}

    # ---- creation
    for dt in REAL:
        for n, m, k in [(3, None, 0), (3, 4, 0), (4, 3, 1), (3, 5, -1), (3, 3, 7), (3, 3, -7), (0, None, 0), (2, 0, 0), (1, 6, 3)]:
            c.add("eye", f"{dt}/{n}x{m}/k{k}", {"n_rows": n, "n_cols": m, "=k": k, "=dtype": dt})
        x = shaped(f"tri/{dt}", dt, (3, 4))
        cube = shaped(f"tri/{dt}/cube", dt, (2, 4, 3))
        for f in ["tril", "triu"]:
            for k in [0, 1, -1, 2, -3, 9, -9]:
                c.add(f, f"{dt}/3x4/k{k}", {"x": x, "=k": k})
            c.add(f, f"{dt}/2x4x3", {"x": cube})
            c.add(f, f"{dt}/2x4x3/k-1", {"x": cube, "=k": -1})
            c.add(f, f"{dt}/0x3", {"x": x[:0, :3]})
            c.add_call(f, f"{dt}/3x4-transposed", {"x": x, "view": "transposed"}, getattr(np, f)(x.T))
        if dt.startswith("float"):
            s = special_values(dt)[:12].reshape(3, 4)
            for f in ["tril", "triu"]:
                c.add(f, f"{dt}/special", {"x": s})
        grid = [shaped(f"mesh/{dt}/{n}", dt, (n,)) for n in (3, 4, 2)]
        for indexing in ["xy", "ij"]:
            for n in [1, 2, 3]:
                parts("meshgrid", f"{dt}/{n}-{indexing}", {**many(grid[:n]), "indexing": indexing},
                      np.meshgrid(*grid[:n], indexing=indexing))
    for indexing in ["xy", "ij"]:
        a, b, z = np.arange(3), np.array([0.5, 1.5], dtype="float32"), np.zeros(0)
        parts("meshgrid", f"mixed/{indexing}", {**many([a, b]), "indexing": indexing}, np.meshgrid(a, b, indexing=indexing))
        parts("meshgrid", f"empty/{indexing}", {**many([a, z]), "indexing": indexing}, np.meshgrid(a, z, indexing=indexing))
        parts("meshgrid", f"no-axis/{indexing}", {**many([a, np.array(7)]), "indexing": indexing},
              np.meshgrid(a, np.array(7), indexing=indexing))
    # an array given to `asarray` with another dtype
    for a in ["int8", "uint8", "bool", "float32"]:
        for b in ["int64", "float32", "float64"]:
            if a == "float32" and b == "int64":
                continue
            c.add("asarray", f"{a}-to-{b}", {"x": shaped(f"asarray/{a}", a, (2, 3)), "=dtype": b})

    # ---- manipulation
    for dt in SOME:
        x = shaped(f"shapes/{dt}", dt, (2, 3, 4))
        row = shaped(f"shapes/{dt}/row", dt, (7,))
        for source, to in [(0, 2), (0, -1), (2, 0), (-1, 0), (1, 1), (1, -3), ((0, 1), (1, 2)), ((0, 1), (-1, -2)),
                           ((2, 0), (0, 1)), ((), ()), ((0, 1, 2), (2, 1, 0))]:
            c.add("moveaxis", f"{dt}/{source}-{to}".replace(" ", ""), {"x": x, "source": source, "destination": to})
        for axes in [(), (0,), (1, 2), (0, 1, 2), (-1, 0)]:
            c.add("flip", f"{dt}/2x3x4-axes-{shape_label(axes)}", {"x": x, "=axis": axes})
        for shift in [0, 1, 3, -1, -9, 7, 100]:
            c.add("roll", f"{dt}/7/{shift}", {"x": row, "shift": shift})
            c.add("roll", f"{dt}/2x3x4/{shift}", {"x": x, "shift": shift})
            c.add("roll", f"{dt}/2x3x4/{shift}-axis1", {"x": x, "shift": shift, "=axis": 1})
        for shift, axis in [((1, 2), (0, 2)), ((1, -1), (-1, -2)), (1, (0, 1)), ((1, 1), (2, 2)), ((1, 2, 3), (0, 1, 2))]:
            c.add("roll", f"{dt}/2x3x4/{shift}-axes{axis}".replace(" ", ""), {"x": x, "shift": shift, "=axis": axis})
        c.add("roll", f"{dt}/2x0x4/1", {"x": x[:, :0], "shift": 1})
        c.add("roll", f"{dt}/2x0x4/1-axis1", {"x": x[:, :0], "shift": 1, "=axis": 1})
        c.add_call("roll", f"{dt}/transposed", {"x": x[0], "view": "transposed", "shift": 1, "axis": 0}, np.roll(x[0].T, 1, axis=0))
        c.add_call("roll", f"{dt}/transposed-all", {"x": x[0], "view": "transposed", "shift": 5}, np.roll(x[0].T, 5))
        for reps in [(2,), (1,), (0,), (2, 1), (2, 3), (1, 1, 1), (2, 1, 1, 2), (1, 0, 1), (3, 1, 2), ()]:
            c.add("tile", f"{dt}/2x3x4/{shape_label(reps)}", {"x": x, "repetitions": reps})
            c.add("tile", f"{dt}/7/{shape_label(reps)}", {"x": row, "repetitions": reps})
        c.add("tile", f"{dt}/scalar/2x2", {"x": x[0, 0, 0], "repetitions": (2, 2)})
        c.add("tile", f"{dt}/7/3", {"x": row, "repetitions": 3})
        c.add_call("tile", f"{dt}/transposed", {"x": x[0], "view": "transposed", "repetitions": (2, 2)}, np.tile(x[0].T, (2, 2)))
        for axis in [0, 1, 2, -1]:
            parts("unstack", f"{dt}/2x3x4-axis{axis}", {"x": x, "axis": axis}, np.unstack(x, axis=axis))
        parts("broadcast_arrays", f"{dt}/3", many([x, x[:1, :, :1], x[0, 0]]), np.broadcast_arrays(x, x[:1, :, :1], x[0, 0]))
        parts("broadcast_arrays", f"{dt}/both", many([x[:, :1, 0], x[0, :1]]), np.broadcast_arrays(x[:, :1, 0], x[0, :1]))
        parts("broadcast_arrays", f"{dt}/one", many([row]), np.broadcast_arrays(row))
        if dt != "bool":
            table = shaped(f"shapes/{dt}/diff", dt, (3, 4))
            for axis in [0, 1, -1]:
                first, last = np.take(table, [1, 0], axis=axis), np.take(table, [2], axis=axis)
                for n in [0, 1, 2]:
                    label = f"{dt}/3x4-axis{axis}-n{n}"
                    c.add("diff", f"{label}-prepend", {"x": table, "=axis": axis, "=n": n, "=prepend": first})
                    c.add("diff", f"{label}-append", {"x": table, "=axis": axis, "=n": n, "=append": last})
                    c.add("diff", f"{label}-both", {"x": table, "=axis": axis, "=n": n, "=prepend": first, "=append": last})
            c.add("diff", f"{dt}/prepend-number", {"x": table, "=prepend": np.zeros((), dtype=dt)})
            c.add("diff", f"{dt}/append-number", {"x": table, "=append": np.ones((), dtype=dt), "=axis": 0})
    c.add("diff", "mixed/prepend-float", {"x": np.array([1, 4, 9]), "=prepend": np.array([0.5])})
    for shapes in [((2, 1, 3), (4, 1)), ((5,), (3, 1), (2, 1, 1)), ((), (2,), (1, 1)), ((3,),), ((1, 0), (2, 1), (1,))]:
        c.add_call("broadcast_shapes", "+".join(shape_label(s) for s in shapes),
                   {f"shape{k}": s for k, s in enumerate(shapes)}, np.array(np.broadcast_shapes(*shapes), dtype="int64"))

    # ---- sets
    for dt in SOME:
        x = special_values(dt)
        few = x[rng(f"sets/{dt}").randint(0, len(x), size=30)]
        wide = mixed_values(f"sets/{dt}/wide", dt, 40)
        for label, a in [("special", x), ("few-3x10", few.reshape(3, 10)), ("wide", wide), ("one", x[:1]),
                         ("empty", x[:0]), ("scalar", x[0]), ("2x0", np.zeros((2, 0), dtype=dt)), ("same", np.ones((2, 2), dtype=dt))]:
            a = np.asarray(a)
            everything = np.unique_all(a)
            parts("unique_all", f"{dt}/{label}", {"x": a}, everything, ["values", "indices", "inverse_indices", "counts"])
            # these two do not ask for the first place of each value, and NumPy then sorts with
            # a sort that is not stable: which zero, and which NaN, comes first is not defined
            # by it, and the case holds what its stable sort says
            assert np.array_equal(np.unique_counts(a).counts, everything.counts)
            parts("unique_counts", f"{dt}/{label}", {"x": a}, [everything.values, everything.counts], ["values", "counts"])
            parts("unique_inverse", f"{dt}/{label}", {"x": a}, [everything.values, everything.inverse_indices], ["values", "inverse_indices"])
        pool = x[1:6]
        for invert in [False, True]:
            tail = "-invert" if invert else ""
            c.add("isin", f"{dt}/special{tail}", {"x1": x, "x2": pool, "=invert": invert})
            c.add("isin", f"{dt}/few-3x10{tail}", {"x1": few.reshape(3, 10), "x2": pool[:4].reshape(2, 2), "=invert": invert})
            c.add("isin", f"{dt}/in-nothing{tail}", {"x1": x, "x2": x[:0], "=invert": invert})
            c.add("isin", f"{dt}/nothing-in{tail}", {"x1": x[:0], "x2": x, "=invert": invert})
            c.add("isin", f"{dt}/scalars{tail}", {"x1": x[0], "x2": x[3], "=invert": invert})
            if dt != "bool":
                c.add("isin", f"{dt}/array-3{tail}", {"x1": x, "x2": 3, "=invert": invert})
                c.add("isin", f"{dt}/3-array{tail}", {"x1": 3, "x2": x, "=invert": invert})
    c.add("isin", "mixed/int8-in-int64", {"x1": np.arange(-3, 6, dtype="int8"), "x2": np.array([300, 4, -2])})
    c.add("isin", "mixed/int64-in-float32", {"x1": np.arange(5), "x2": np.array([0.5, 2.0, 4.0], dtype="float32")})
    c.add("isin", "uint8/array-300", {"x1": np.arange(5, dtype="uint8"), "x2": 300})

    # ---- searching: a number on either side of `where`
    for dt in REAL:
        x = shaped(f"where/{dt}/1", dt, (3, 4))
        cond = rng(f"where/{dt}/c").randint(0, 2, size=(3, 4)).astype(bool)
        for value in [3, 0.3, True]:
            c.add("where", f"number/{dt}/array-{value}", {"condition": cond, "x1": x, "x2": value})
            c.add("where", f"number/{dt}/{value}-array", {"condition": cond, "x1": value, "x2": x})
    for a, b in [(1, 0), (1.5, -0.0), (True, False)]:
        c.add("where", f"number/{a}-{b}", {"condition": cond, "x1": a, "x2": b})

    # ---- indexing
    for dt in SOME:
        x = shaped(f"along/{dt}", dt, (3, 4, 5))
        for axis in [0, 1, 2, -1]:
            n = x.shape[axis]
            r = rng(f"along/{dt}/{axis}")
            shape = list(x.shape)
            shape[axis] = 2
            c.add("take_along_axis", f"{dt}/3x4x5-axis{axis}", {"x": x, "indices": r.randint(0, n, size=shape), "=axis": axis})
            c.add("take_along_axis", f"{dt}/3x4x5-axis{axis}-negative", {"x": x, "indices": r.randint(-n, n, size=shape), "=axis": axis})
            order = np.argsort(x, axis=axis, stable=True)
            c.add("take_along_axis", f"{dt}/3x4x5-axis{axis}-argsort", {"x": x, "indices": order, "=axis": axis})
            shape = [1, 1, 1]
            shape[axis] = n + 1
            c.add("take_along_axis", f"{dt}/3x4x5-axis{axis}-broadcast", {"x": x, "indices": r.randint(0, n, size=shape), "=axis": axis})
        c.add("take_along_axis", f"{dt}/1x4-stretched", {"x": x[0, :1, :4], "indices": np.array([[0, 1], [3, 2], [1, 1]]), "=axis": 1})
        c.add("take_along_axis", f"{dt}/default-axis", {"x": x[0], "indices": np.array([[4], [0], [2], [2]], dtype="int32")})
        c.add("take_along_axis", f"{dt}/uint8-indices", {"x": x[0], "indices": np.array([[3, 0, 2, 1, 1]], dtype="uint8"), "=axis": 0})
        c.add("take_along_axis", f"{dt}/one-axis", {"x": x[0, 0], "indices": np.array([4, 0, -1])})
        c.add("take_along_axis", f"{dt}/none", {"x": x[0], "indices": np.zeros((4, 0), dtype="int64")})
        c.add_call("take_along_axis", f"{dt}/transposed", {"x": x[0], "view": "transposed", "indices": np.array([[3, 0, 2, 1]]), "axis": 0},
                   np.take_along_axis(x[0].T, np.array([[3, 0, 2, 1]]), axis=0))

    # ---- products. As for `matmul`: whole numbers have the same bits, other floats a tolerance.
    tensors = [((3, 4), (3, 4), 2), ((2, 3, 4), (3, 4, 5), 2), ((2, 3), (3, 4), 1),
               ((2, 3), (4,), 0), ((3,), (3,), 1), ((), (2, 2), 0),
               ((2, 3, 4), (4, 3, 5), ((1, 2), (1, 0))), ((2, 3, 4), (5, 3), ((1,), (-1,))),
               ((3, 4, 2), (4, 2, 3), ((-1, 0), (1, 2))), ((2, 0), (0, 3), 1), ((0, 2), (2, 3), 1),
               ((2, 3), (4, 5), ((), ()))]
    pairs_ = [((3,), (3,), -1), ((2, 3), (2, 3), -1), ((2, 3), (3,), -1), ((4, 2, 3), (2, 3), -1), ((2, 1, 3), (4, 3), -1),
              ((3, 2), (3, 2), -2), ((4, 3, 2), (3, 2), -2), ((2, 0), (2, 0), -1), ((0, 3), (3,), -1), ((3, 4), (3, 4), 0)]
    def two(f, dt, s1, s2, kind):
        if kind == "whole":
            return (shaped(f"{f}/{dt}/1/{s1}{s2}", "int8" if dt.startswith("float") else dt, s1).astype(dt),
                    shaped(f"{f}/{dt}/2/{s1}{s2}", "int8" if dt.startswith("float") else dt, s2).astype(dt))
        r = rng(f"{f}/{dt}/{s1}{s2}")
        return tuple((r.random_sample(int(np.prod(s, dtype=int))) + 0.5).astype(dt).reshape(s) for s in (s1, s2))
    for dt in ["int8", "int64", "uint8", "uint64", "bool", "float32", "float64"]:
        for kind in ["whole"] + (["positive"] if dt.startswith("float") else []):
            for s1, s2, axes in tensors:
                x1, x2 = two("tensordot", dt, s1, s2, kind)
                label = f"{dt}/{kind}/{shape_label(s1)}+{shape_label(s2)}"
                tol = 0 if kind == "whole" else TOLERANCE["tensordot"]
                if isinstance(axes, int):
                    c.add("tensordot", f"{label}/{axes}", {"x1": x1, "x2": x2, "=axes": axes}, tol=tol)
                else:
                    with np.errstate(all="ignore"):
                        out = np.tensordot(x1, x2, axes=axes)
                    c.add_call("tensordot", f"{label}/{axes}".replace(" ", ""), {"x1": x1, "x2": x2, "axes1": axes[0], "axes2": axes[1]}, out, tol)
            for s1, s2, axis in pairs_:
                x1, x2 = two("vecdot", dt, s1, s2, kind)
                c.add("vecdot", f"{dt}/{kind}/{shape_label(s1)}+{shape_label(s2)}/{axis}", {"x1": x1, "x2": x2, "=axis": axis},
                      tol=0 if kind == "whole" else TOLERANCE["vecdot"])
    for f in ["tensordot", "vecdot"]:
        x1, x2 = shaped(f"{f}/mixed/1", "int8", (2, 3)), shaped(f"{f}/mixed/2", "int8", (2, 3)).astype("float32")
        c.add(f, "mixed/int8+float32", {"x1": x1, "x2": x2})


def linalg(c: Cases, function: str, label: str, args: dict, tol: int = 0, whole: int = 0):
    """A case of a function of `np.linalg`. Asked by that name: NumPy has another `trace`, `diagonal`, `outer`
    and `cross`, which take the first two axes, or arrays of any shape. A `view` in `args` is made of
    `x` before the call."""
    given = {k.lstrip("="): v for k, v in args.items() if k != "view"}
    keywords = {k[1:]: v for k, v in args.items() if k.startswith("=")}
    if "view" in args:
        given["x"] = VIEWS[args["view"]](given["x"])
    positional = [v for k, v in given.items() if k not in keywords]
    if "dtype" in keywords:
        keywords["dtype"] = np.dtype(keywords["dtype"])
    with np.errstate(all="ignore"):
        out = getattr(np.linalg, function)(*positional, **keywords)
    c.add_call(function, label, {k.lstrip("="): v for k, v in args.items()}, out, tol, whole)


# The norms of a vector that add, count or compare have NumPy's bits; the others go through a power.
VECTOR_NORMS = [(0, 0), (1, 0), (2, 0), (math.inf, 0), (-math.inf, 0), (3, 4), (0.5, 4), (-1, 4), (1.5, 4), (-2, 4)]
MATRIX_NORMS = ["fro", 1, -1, math.inf, -math.inf]
SINGULAR_NORMS = [2, -2, "nuc"]


def build_products(c: Cases):
    """What the linalg extension has that needs no decomposition (the step Products, norms and
    what needs no decomposition)."""
    # ---- diagonals, and their sums
    for dt in SOME:
        for shape in [(3, 4), (4, 3), (4, 4), (1, 5), (5, 1), (0, 3), (3, 0), (2, 3, 4), (2, 2, 3, 3), (0, 2, 2)]:
            x = shaped(f"diagonal/{dt}/{shape}", dt, shape)
            for offset in [0, 1, -1, 2, -2, 9, -9]:
                label = f"{dt}/{shape_label(shape)}/{offset}"
                linalg(c, "diagonal", label, {"x": x, "=offset": offset})
                if dt != "bool":
                    linalg(c, "trace", label, {"x": x, "=offset": offset})
        x = shaped(f"diagonal/{dt}/views", dt, (4, 3, 5))
        for view in VIEWS:
            for offset in [0, 1, -2]:
                label = f"{dt}/4x3x5-{view}/{offset}"
                linalg(c, "diagonal", label, {"x": x, "view": view, "=offset": offset})
                if dt != "bool":
                    linalg(c, "trace", label, {"x": x, "view": view, "=offset": offset})
    for dt in ["int8", "uint8", "float32", "float64"]:
        # enough items for the order of the additions to be seen in the last bits
        x = shaped(f"trace/{dt}/long", dt, (40, 40))
        linalg(c, "trace", f"{dt}/40x40", {"x": x})
        for to in ["int8", "int64", "float32", "float64"]:
            if dt.startswith("float") and to.startswith("int"):
                continue
            linalg(c, "trace", f"{dt}/40x40-as-{to}", {"x": x, "=dtype": to})

    # ---- products
    for dt in ["int8", "int64", "uint8", "uint64", "float32", "float64"]:
        for n, m in [(3, 4), (1, 1), (4, 1), (0, 3), (3, 0)]:
            linalg(c, "outer", f"{dt}/{n}+{m}", {"x1": shaped(f"outer/{dt}/1/{n}", dt, (n,)), "x2": shaped(f"outer/{dt}/2/{m}", dt, (m,))})
        for s1, s2, axis in [((3,), (3,), -1), ((4, 3), (4, 3), -1), ((4, 3), (3,), -1), ((2, 1, 3), (4, 3), -1), ((3, 4), (3, 4), 0),
                             ((2, 3, 4), (3, 4), -2), ((3, 2, 2), (3, 2, 2), 0), ((0, 3), (0, 3), -1), ((3, 0), (3, 0), 0)]:
            linalg(c, "cross", f"{dt}/{shape_label(s1)}+{shape_label(s2)}/{axis}",
                   {"x1": shaped(f"cross/{dt}/1/{s1}", dt, s1), "x2": shaped(f"cross/{dt}/2/{s2}", dt, s2), "=axis": axis})
    for f in ["outer", "cross"]:
        linalg(c, f, "mixed/int8+float32", {"x1": shaped(f"{f}/mixed/1", "int8", (3,)), "x2": shaped(f"{f}/mixed/2", "float32", (3,))})
    for dt in ["bool", "int8", "int64", "uint8", "float32", "float64"]:
        for shape in [(3, 3), (2, 2, 2), (1, 1), (0, 0), (0, 2, 2)]:
            whole = shaped(f"power/{dt}/{shape}", "int8" if dt.startswith("float") else dt, shape)
            if dt.startswith("float"):
                whole = (whole % 5).astype(dt)            # small, so that every sum is exact
            for n in [0, 1, 2, 3, 4, 5, 7]:
                linalg(c, "matrix_power", f"{dt}/{shape_label(shape)}/{n}", {"x": whole, "n": n})
        if dt.startswith("float"):
            x = (rng(f"power/{dt}/positive").random_sample(9) + 0.5).astype(dt).reshape(3, 3)
            for n in [2, 3, 6, 10]:
                linalg(c, "matrix_power", f"{dt}/positive/{n}", {"x": x, "n": n}, tol=TOLERANCE["matrix_power"])

    # ---- norms
    for dt in ["float32", "float64", "int8", "uint8", "bool"]:
        for shape, axes in [((7,), [None, 0]), ((3, 4), [None, 0, 1, (0, 1), (1, 0)]),
                            ((2, 3, 4), [None, 1, -1, (0, 2), (2, 0), (0, 1, 2), (-1,)]), ((), [None])]:
            x = shaped(f"norm/{dt}/{shape}", dt, shape)
            for p, tol in VECTOR_NORMS:
                for axis in axes:
                    linalg(c, "vector_norm", f"{dt}/{shape_label(shape)}/{p}/axis-{axis_label(axis)}", {"x": x, "=axis": axis, "=ord": p}, tol)
        x = shaped(f"norm/{dt}/keep", dt, (2, 3, 4))
        for axis in [None, 1, (0, 2)]:
            linalg(c, "vector_norm", f"{dt}/keepdims/axis-{axis_label(axis)}", {"x": x, "=axis": axis, "=keepdims": True})
        for shape in [(3, 4), (4, 3), (2, 3, 4), (1, 1)]:
            x = shaped(f"norm/{dt}/matrix/{shape}", dt, shape)
            for p in MATRIX_NORMS:
                for keep in [False, True]:
                    linalg(c, "matrix_norm", f"{dt}/{shape_label(shape)}/{p}" + ("-keepdims" if keep else ""),
                           {"x": x, "=ord": p, "=keepdims": keep})
            # the three that are singular values: NumPy's within rounding, not to the bit (decision 0092)
            if dt != "bool":
                for p in SINGULAR_NORMS:
                    for keep in [False, True]:
                        linalg(c, "matrix_norm", f"{dt}/{shape_label(shape)}/{p}" + ("-keepdims" if keep else ""),
                               {"x": x, "=ord": p, "=keepdims": keep}, tol=TOLERANCE["singular_norm"])
    for dt in FLOATS:
        x = shaped(f"norm/{dt}/views", dt, (12, 15))        # long enough for the order of the additions to be seen
        for view in VIEWS:
            for axis in [None, 0, (1, 0)]:
                linalg(c, "vector_norm", f"{dt}/12x15-{view}/axis-{axis_label(axis)}", {"x": x, "view": view, "=axis": axis})
            for p in ["fro", 1, math.inf]:
                linalg(c, "matrix_norm", f"{dt}/12x15-{view}/{p}", {"x": x, "view": view, "=ord": p})
        for p, tol in VECTOR_NORMS:
            if p != -math.inf:                              # NumPy has no smallest of nothing
                linalg(c, "vector_norm", f"{dt}/none/{p}", {"x": np.zeros(0, dtype=dt), "=ord": p}, tol)
                linalg(c, "vector_norm", f"{dt}/3x0/{p}", {"x": np.zeros((3, 0), dtype=dt), "=axis": 1, "=ord": p}, tol)
            for name, values in {"nan": [1.0, math.nan, -2.0], "infinite": [1.0, -math.inf, 2.0], "zeros": [0.0, -0.0, 0.0],
                                 "a-zero": [3.0, 0.0, -4.0], "huge": [float(np.finfo(dt).max), 1.0]}.items():
                linalg(c, "vector_norm", f"{dt}/{name}/{p}", {"x": np.array(values, dtype=dt), "=ord": p}, tol)
        for p in MATRIX_NORMS:
            linalg(c, "matrix_norm", f"{dt}/nan/{p}", {"x": np.array([[1.0, math.nan], [2.0, 3.0]], dtype=dt), "=ord": p})
            if p != -math.inf and p != -1:
                for shape in [(0, 3), (3, 0), (2, 0, 0)]:
                    linalg(c, "matrix_norm", f"{dt}/{shape_label(shape)}/{p}", {"x": np.zeros(shape, dtype=dt), "=ord": p})


def fourier(c: Cases, function: str, label: str, args: dict, exact: bool = False):
    """A case of a function of `np.fft`, whose names the files keep. A `view` in `args` is made of `x`
    before the call. Every number of a transform is a sum of the whole signal, so what it may be
    away is measured beside the largest number of the answer (`signal`)."""
    given = {k.lstrip("="): v for k, v in args.items() if k != "view"}
    keywords = {k[1:]: v for k, v in args.items() if k.startswith("=")}
    if "view" in args:
        given["x"] = VIEWS[args["view"]](given["x"])
    positional = [v for k, v in given.items() if k not in keywords]
    with np.errstate(all="ignore"):
        out = getattr(np.fft, function)(*positional, **keywords)
    c.add_call(function, label, {k.lstrip("="): v for k, v in args.items()}, out, signal=0 if exact else TOLERANCE["fourier"])


def signal(label: str, dt: str, shape) -> np.ndarray:
    """Numbers between -2 and 2; of a complex dtype, in both parts."""
    n = int(np.prod(shape, dtype=int))
    if not dt.startswith("complex"):
        return uniform(rng(f"fourier/{label}/{dt}"), n).astype(dt).reshape(shape)
    parts = uniform(rng(f"fourier/{label}/{dt}"), 2 * n).astype("float64" if dt == "complex128" else "float32")
    return parts.view(dt).reshape(shape)


# Every length to 32, then: squares and products of larger primes, primes that are too long for a pass of their
# own (101, 251, 499), twice one, powers of two and of ten.
LENGTHS = list(range(1, 33)) + [35, 36, 45, 49, 60, 64, 77, 97, 100, 101, 121, 128, 169, 202, 210, 243, 251, 256, 499, 1000, 1024]
FEWER = [15, 16, 17, 30, 49, 101, 128]       # of these beyond 12, where the code is the one of another case
NORMS = ["backward", "ortho", "forward"]
TO_COMPLEX, TO_REAL = ["fft", "ifft", "rfft", "ihfft"], ["irfft", "hfft"]


def build_fourier(c: Cases):
    """The standard's fft extension (the step Fourier transforms)."""
    one = TO_COMPLEX + TO_REAL
    for f in one:
        real = f in ("rfft", "ihfft")
        # ---- every length, in both sizes of number
        for dt in (["float64", "float32"] if real else ["complex128", "complex64"]):
            for n in LENGTHS:
                if (dt in ("float32", "complex64") or f in ("ihfft", "hfft")) and n > 12 and n not in FEWER:
                    continue
                if f in TO_REAL:
                    fourier(c, f, f"{dt}/n{n}", {"x": signal(f"{f}/{n}", dt, n // 2 + 1), "=n": n})
                else:
                    fourier(c, f, f"{dt}/n{n}", {"x": signal(f"{f}/{n}", dt, n)})
        # ---- the other dtypes: a real signal, whole numbers, bools
        for dt in ["float64", "float32", "int8", "int64", "uint8", "bool"]:
            for n in [1, 2, 7, 12, 15]:
                x = shaped(f"fourier/{f}/{dt}/{n}", dt, (n,)) if dt[0] in "iub" else signal(f, dt, n)
                if f in TO_REAL and n == 1:
                    continue                            # it would be a signal of no length
                fourier(c, f, f"{dt}/real-n{n}", {"x": x})
        dt = "float64" if real else "complex128"
        for norm in NORMS:
            for n in [1, 5, 8, 12]:
                fourier(c, f, f"{dt}/{norm}-n{n}", {"x": signal(f"{f}/norm", dt, 7), "=n": n, "=norm": norm})
        # ---- cut and filled with zeros, along each axis, and of views
        for shape in [(6,), (4, 5), (3, 4, 5), (2, 9, 3), (0, 4), (4, 0, 2), (1, 1)]:
            x = signal(f"{f}/{shape}", dt, shape)
            for axis in range(-1, len(shape)):
                for n in ([None, 3, 8] if len(shape) > 1 else [None, 1, 3, 8, 11]):
                    long = shape[axis] if n is None else n
                    if long < 1 or shape[axis] == 0 or (n is None and f in TO_REAL and long < 2):
                        continue
                    fourier(c, f, f"{dt}/{shape_label(shape)}/axis-{axis}-n-{n}", {"x": x, "=n": n, "=axis": axis})
        x = signal(f"{f}/views", dt, (4, 5, 10))
        for view in VIEWS:
            for axis in [0, 1, 2]:
                fourier(c, f, f"{dt}/4x5x10-{view}/axis-{axis}", {"x": x, "view": view, "=axis": axis})
        fourier(c, f, f"{dt}/zeros", {"x": np.zeros(6, dtype=dt)})
    # ---- in several dimensions
    for f in ["fftn", "ifftn", "rfftn", "irfftn"]:
        for dt in (["float64", "float32", "int64"] if f == "rfftn" else ["complex128", "complex64", "float64"]):
            for shape in [(5,), (4, 6), (3, 4, 5), (2, 3, 2, 4)]:
                x = shaped(f"fourier/{f}/{shape}", dt, shape) if dt == "int64" else signal(f"{f}/{shape}", dt, shape)
                fourier(c, f, f"{dt}/{shape_label(shape)}/all", {"x": x})
                for axes in [(0,), (-1,), (0, 1), (1, 0), (-1, 0), (0, 2), (2, 0, 1), (1, 3)]:
                    if max(axes) >= len(shape) or len({a % len(shape) for a in axes}) < len(axes):
                        continue
                    fourier(c, f, f"{dt}/{shape_label(shape)}/axes-{axis_label(axes)}", {"x": x, "=axes": axes})
                    if dt in ("float64", "complex128"):
                        for norm in NORMS:
                            fourier(c, f, f"{dt}/{shape_label(shape)}/axes-{axis_label(axes)}-{norm}-s",
                                    {"x": x, "=s": (7, 2, 4)[:len(axes)], "=axes": axes, "=norm": norm})
    # ---- the frequencies, and the middle moved: to the bit
    for f in ["fftfreq", "rfftfreq"]:
        for n in [1, 2, 3, 4, 7, 8, 15, 100]:
            for d in [1.0, 0.1, 1 / 44100, 3.0, -2.0]:
                fourier(c, f, f"n{n}-d{d:.3g}", {"n": n, "=d": d}, exact=True)
    for f in ["fftshift", "ifftshift"]:
        for dt in ["float64", "int32", "bool", "complex64"]:
            for shape in [(1,), (4,), (5,), (3, 4), (2, 3, 5), (0, 3)]:
                x = signal(f"{f}/{shape}", dt, shape) if dt == "complex64" else shaped(f"{f}/{shape}", dt, shape)
                for axes in [None, 0, -1, (0,), (0, 1), (2, 0)]:
                    if axes is not None and np.max(axes) >= len(shape):
                        continue
                    fourier(c, f, f"{dt}/{shape_label(shape)}/axes-{axis_label(axes)}", {"x": x, "=axes": axes}, exact=True)


INPLACE = {"iadd": np.add, "isub": np.subtract, "imul": np.multiply, "itruediv": np.divide,
           "ifloordiv": np.floor_divide, "imod": np.remainder, "ipow": np.power}


def build_operators(c: Cases):
    # the comparisons that were missing: every pair of edges, NaN and the two zeros included
    for dt in FLOATS:
        e1, e2 = pairs(float_edges(dt))
        for f in ["less_equal", "greater", "greater_equal", "not_equal"]:
            c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2})
    for dt in INTS:
        e1, e2 = pairs(int_edges(dt))
        for f in ["less_equal", "greater", "greater_equal", "not_equal"]:
            c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2})
    for dt in ["float64", "int8", "uint64"]:
        for s1, s2 in BROADCASTS:
            x1 = shaped(f"broadcast/{dt}/1/{s1}{s2}", dt, s1)
            x2 = shaped(f"broadcast/{dt}/2/{s1}{s2}", dt, s2)
            for f in ["less_equal", "greater", "greater_equal", "not_equal"]:
                c.add(f, f"broadcast/{dt}/{shape_label(s1)}+{shape_label(s2)}", {"x1": x1, "x2": x2})
    b1, b2 = pairs(np.array([False, True]))
    for f in ["equal", "not_equal", "less", "less_equal", "greater", "greater_equal"]:
        c.add(f, "bool/all", {"x1": b1, "x2": b2})
    for a, b in [("int8", "float32"), ("uint8", "int64"), ("bool", "float64"), ("int16", "uint32")]:
        for f in ["less_equal", "greater", "greater_equal", "not_equal", "equal", "less"]:
            c.add(f, f"mixed/{a}+{b}", {"x1": mixed_values(f"cmp/{a}+{b}/1", a), "x2": mixed_values(f"cmp/{a}+{b}/2", b)})

    # a number on either side: it takes the array's dtype, as a Python number does in NumPy 2
    for dt in REAL:
        x = shaped(f"number/{dt}", dt, (2, 3))
        whole = [] if dt == "bool" else ["add", "subtract", "multiply"]
        if dt in INTS or dt in ("int16", "uint16", "uint32"):
            whole += ["floor_divide", "remainder"]
        for f in whole:
            c.add(f, f"number/{dt}/array-3", {"x1": x, "x2": 3})
            c.add(f, f"number/{dt}/3-array", {"x1": 3, "x2": x + (1 if f in ("floor_divide", "remainder") else 0)})
        if dt == "bool":
            c.add("add", "number/bool/array-3", {"x1": x, "x2": 3})
        for f in ["add", "subtract", "multiply"] + (["divide"] if dt.startswith("float") else []):
            c.add(f, f"number/{dt}/array-0.3", {"x1": x, "x2": 0.3})
            c.add(f, f"number/{dt}/0.3-array", {"x1": 0.3, "x2": x})
        if dt.startswith("float"):
            c.add("divide", f"number/{dt}/array-4", {"x1": x, "x2": 4})
            c.add("add", f"number/{dt}/array-1e300", {"x1": x, "x2": 1e300})
        if dt != "bool":
            for f in ["maximum", "minimum"]:
                c.add(f, f"number/{dt}/array-3", {"x1": x, "x2": 3})
                c.add(f, f"number/{dt}/3-array", {"x1": 3, "x2": x})
                c.add(f, f"number/{dt}/array-0.5", {"x1": x, "x2": 0.5})
                c.add(f, f"number/{dt}/0.5-array", {"x1": 0.5, "x2": x})
        for f in ["equal", "not_equal", "less", "less_equal", "greater", "greater_equal"]:
            if dt != "bool":
                c.add(f, f"number/{dt}/array-3", {"x1": x, "x2": 3})
                c.add(f, f"number/{dt}/3-array", {"x1": 3, "x2": x})
            c.add(f, f"number/{dt}/array-0.5", {"x1": x, "x2": 0.5})
            c.add(f, f"number/{dt}/0.5-array", {"x1": 0.5, "x2": x})
    # the same in every function of two arrays that takes a number, whatever its operator is
    for dt in REAL:
        x = shaped(f"number/{dt}", dt, (2, 3))
        if dt == "bool":
            for v in [True, False]:
                for f in ["logical_and", "logical_or", "logical_xor", "bitwise_and", "bitwise_or", "bitwise_xor", "equal", "not_equal"]:
                    c.add(f, f"number/bool/array-{v}", {"x1": x, "x2": v})
                    c.add(f, f"number/bool/{v}-array", {"x1": v, "x2": x})
            continue
        for v in [0.5, 7]:
            for f in ["floor_divide", "remainder"]:
                c.add(f, f"number/{dt}/array-{v}-function", {"x1": x, "x2": v})
                c.add(f, f"number/{dt}/{v}-array-function", {"x1": v, "x2": np.where(x == 0, 1, x).astype(dt)})
        base = np.sort(x.ravel(), stable=True)
        for v in [3, 0.5, float(base[2]) if dt.startswith("float") else int(base[2])]:
            for side in ["left", "right"]:
                c.add("searchsorted", f"number/{dt}/{v}-{side}", {"x1": base, "x2": v, "=side": side})
            c.add("searchsorted", f"number/{dt}/{v}-sorter", {"x1": x.ravel(), "x2": v, "=sorter": np.argsort(x.ravel(), stable=True)})
        lows, highs = shaped(f"clip/{dt}/lo", dt, (3,)), shaped(f"clip/{dt}/hi", "float32", (3,))
        for label, lo, hi in [("0.5-7", 0.5, 7), ("2-7.5", 2, 7.5), ("0.5-none", 0.5, None), ("none-7.5", None, 7.5),
                              ("array-7", lows, 7), ("array-7.5", lows, 7.5), ("array-none", lows, None),
                              ("2-array", 2, highs), ("0.5-array", 0.5, highs), ("none-array", None, highs)]:
            c.add_call("clip", f"{dt}/number-{label}", {"x": x, "min": lo, "max": hi}, np.clip(x, lo, hi))
    for dt in ["int8", "uint8", "int16", "uint16"]:
        x = shaped(f"number/{dt}", dt, (2, 3))
        for f in ["equal", "less", "greater_equal"]:
            # a whole number the dtype cannot hold: NumPy compares it all the same
            c.add(f, f"number/{dt}/array-70000", {"x1": x, "x2": 70000})
            c.add(f, f"number/{dt}/70000-array", {"x1": 70000, "x2": x})
    for dt in ["int8", "int64", "float32"]:
        x = shaped(f"number/{dt}", dt, (2, 3))
        for f in ["add", "multiply", "less"]:
            c.add(f, f"number/{dt}/array-minus2", {"x1": x, "x2": -2})

    # the brackets, read
    for dt in ["float64", "int16", "bool"]:
        for shape, specs in INDICES.items():
            x = shaped(f"getitem/{dt}/{shape}", dt, shape)
            for spec in specs:
                c.add_call("getitem", f"{dt}/{shape_label(shape)}/{spec}", {"x": x, "index": spec},
                           x[nim_index(spec, shape)])

    # the brackets, written: the array after `x[index] = value`
    def written(x, spec, value):
        out = x.copy()
        out[nim_index(spec, x.shape)] = value
        return out
    for dt in ["float64", "int16", "uint8", "bool"]:
        x = shaped(f"setitem/{dt}", dt, (3, 4))
        row = shaped(f"setitem/{dt}/row", dt, (4,))
        block = shaped(f"setitem/{dt}/block", dt, (2, 2))
        column = shaped(f"setitem/{dt}/column", dt, (3, 1))
        number = True if dt == "bool" else 7
        for spec, value in [("1", row), ("^1", row), ("_", row), ("0..1,1..2", block), ("_|2,2..^1", block),
                            ("_,1..2", column), ("_|-1", row), ("1,2", number), ("_,0", number),
                            ("0..1", number), ("^1,_|2", number), ("_", number), ("1..0", number),
                            ("_,^1", column[:, 0]), ("2..0|-1,0", column[:, 0]),
                            ("1.._,_..1", block), ("_..^2", number), ("_..0|-1,3", column[:, 0])]:
            label = "number" if not isinstance(value, np.ndarray) else shape_label(value.shape)
            c.add_call("setitem", f"{dt}/3x4/{spec}={label}", {"x": x, "index": spec, "value": value},
                       written(x, spec, value))
    xf = shaped("setitem/float32", "float32", (3, 4))
    c.add_call("setitem", "float32/3x4/1=0.3", {"x": xf, "index": "1", "value": 0.3}, written(xf, "1", 0.3))
    c.add_call("setitem", "float32/3x4/_,0=int8", {"x": xf, "index": "_,0", "value": shaped("setitem/i8", "int8", (3,))},
               written(xf, "_,0", shaped("setitem/i8", "int8", (3,))))
    xi = shaped("setitem/int64", "int64", (3, 4))
    c.add_call("setitem", "int64/3x4/1=uint8", {"x": xi, "index": "1", "value": shaped("setitem/u8", "uint8", (4,))},
               written(xi, "1", shaped("setitem/u8", "uint8", (4,))))
    # a part written with another part of the same array: NumPy reads it whole first
    xo = np.arange(8, dtype="int32")
    c.add_call("setitem_overlap", "int32/8/1..7=0..6", {"x": xo}, written(xo, "1..7", xo[0:7].copy()))
    c.add_call("setitem_overlap", "int32/8/0..6=1..7", {"x": xo}, written(xo, "0..6", xo[1:8].copy()))

    # in place: the left array after `x1 op= x2`. NumPy keeps its dtype and its shape.
    def after(f, x1, view, x2):
        base = x1.copy()
        target = VIEWS[view](base)
        with np.errstate(all="ignore"):
            INPLACE[f](target, x2, out=target, casting="same_kind")
        return target
    for dt in ["float64", "float32", "int8", "int64", "uint8", "uint64"]:
        x1 = shaped(f"inplace/{dt}/1", dt, (3, 4))
        x2 = shaped(f"inplace/{dt}/2", dt, (3, 4))
        row = shaped(f"inplace/{dt}/row", dt, (4,))
        names = ["iadd", "isub", "imul"] + (["itruediv"] if dt.startswith("float") else ["ifloordiv", "imod"])
        for f in names:
            c.add_call(f, f"{dt}/3x4", {"x1": x1, "view": "whole", "x2": x2}, after(f, x1, "whole", x2))
            c.add_call(f, f"{dt}/3x4-row", {"x1": x1, "view": "whole", "x2": row}, after(f, x1, "whole", row))
            c.add_call(f, f"{dt}/3x4-number", {"x1": x1, "view": "whole", "x2": 3}, after(f, x1, "whole", 3))
            c.add_call(f, f"{dt}/3x4-reversed", {"x1": x1, "view": "reversed", "x2": x2}, after(f, x1, "reversed", x2))
            c.add_call(f, f"{dt}/3x4-every-second-number", {"x1": x1, "view": "every-second", "x2": 3},
                       after(f, x1, "every-second", 3))
        if dt.startswith("float"):
            c.add_call("imul", f"{dt}/3x4-0.3", {"x1": x1, "view": "whole", "x2": 0.3}, after("imul", x1, "whole", 0.3))
    # the dtypes NumPy lets an in-place answer be written back as (`same_kind`)
    for a, b in [("int8", "int64"), ("int8", "uint8"), ("float32", "float64"), ("float32", "int64"),
                 ("int64", "bool"), ("uint8", "uint64"), ("float64", "uint64"), ("int16", "uint32")]:
        x1, x2 = mixed_values(f"inplace/{a}+{b}/1", a), mixed_values(f"inplace/{a}+{b}/2", b)
        c.add_call("iadd", f"mixed/{a}+={b}", {"x1": x1, "view": "whole", "x2": x2}, after("iadd", x1, "whole", x2))


# ---------------------------------------------------------------------------------------------
# the rest of the elementwise functions (the step The rest of the elementwise functions)

# The functions no standard defines to the last bit: compared within TOLERANCE.
APPROXIMATE = ["tan", "asin", "acos", "atan", "sinh", "cosh", "tanh", "asinh", "acosh", "atanh",
               "expm1", "log1p", "log2", "log10"]
APPROXIMATE2 = ["atan2", "hypot", "logaddexp", "pow"]


def maths_inputs(dt: str) -> np.ndarray:
    """The edges, numbers of every size, and numbers where the new functions live: between -1
    and 1 (`asin`, `atanh`), just above 1 (`acosh`), near 0 (`expm1`, `log1p`)."""
    r = rng(f"maths/{dt}")
    unit = r.random_sample(24) * 2.0 - 1.0
    above = 1.0 + r.random_sample(12) * np.array([1e-6, 1e-3, 1.0, 10.0] * 3)
    small = (r.random_sample(12) * 2.0 - 1.0) * np.array([1e-12, 1e-8, 1e-4, 1e-2] * 3)
    tens = r.random_sample(12) * 60.0 - 30.0
    exact = np.array([2.0, 4.0, 8.0, 1024.0, 0.25, 10.0, 100.0, 1000.0, 1e6, 0.001, 27.0, 80.0, -80.0])
    return np.concatenate([float_edges(dt), float_randoms(f"{dt}/maths", dt, 40),
                           np.concatenate([unit, above, small, tens, exact]).astype(dt)])


def build_elementwise(c: Cases):
    for dt in FLOATS:
        x = maths_inputs(dt)
        for f in APPROXIMATE:
            c.add(f, f"{dt}/edges-and-random", {"x": x}, tol=TOLERANCE[f])
        # these are exact: IEEE 754, or a choice between a few numbers
        for f in ["sign", "signbit", "isinf", "square", "reciprocal", "positive"]:
            c.add(f, f"{dt}/edges-and-random", {"x": x})
        e1, e2 = pairs(float_edges(dt))
        r1, r2 = float_randoms(f"{dt}/two/a", dt, 60), float_randoms(f"{dt}/two/b", dt, 60)
        for f in ["copysign", "nextafter", "floor_divide", "remainder"]:
            c.add(f, f"{dt}/float-edges", {"x1": e1, "x2": e2})
            c.add(f, f"{dt}/float-random", {"x1": r1, "x2": r2})
        # a quotient that is almost whole, where rounding down twice goes wrong
        tenths = np.arange(-30, 31).astype(dt) / np.array(10, dtype=dt)
        for f in ["floor_divide", "remainder"]:
            c.add(f, f"{dt}/tenths", {"x1": tenths, "x2": np.array([0.1], dtype=dt)})
            c.add(f, f"{dt}/large", {"x1": np.abs(r1) * np.array(1e9, dtype=dt), "x2": np.array([0.7], dtype=dt)})
        # the smallest numbers there are, and the powers of two, where the distance changes
        steps = np.array([2.0**k for k in ((-149, -148, -127, -126, -125, -124, -1, 0, 1, 24, 127) if dt == "float32"
                                           else (-1074, -1073, -1023, -1022, -1021, -970, -969, -968, -967, -1, 0, 1, 53, 1023))], dtype=dt)
        steps = np.concatenate([steps, steps * np.array(1.5, dtype=dt), -steps])
        for toward in [math.inf, -math.inf, 0.0]:
            c.add("nextafter", f"{dt}/steps-toward-{toward}", {"x1": steps, "x2": np.full(steps.shape, toward, dtype=dt)})
        for f in APPROXIMATE2:
            c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2}, tol=TOLERANCE[f])
            c.add(f, f"{dt}/random", {"x1": r1, "x2": r2}, tol=TOLERANCE[f])
        r = rng(f"pow/{dt}")
        base, power = np.ldexp(1.0, r.randint(-4, 5, size=40)).astype(dt), (r.random_sample(40) * 12 - 6).astype(dt)
        base = base * (1 + r.random_sample(40)).astype(dt)
        c.add("pow", f"{dt}/positive", {"x1": base, "x2": power}, tol=TOLERANCE["pow"])
        whole = np.arange(-6, 7).astype(dt)
        c.add("pow", f"{dt}/whole", {"x1": whole.reshape(13, 1), "x2": np.arange(-4, 5).astype(dt)}, tol=TOLERANCE["pow"])

    ints = [d for d in REAL if "int" in d]
    for dt in ints:
        e = int_edges(dt)
        e1, e2 = pairs(e)
        r1, r2 = int_randoms(f"{dt}/two/a", dt), int_randoms(f"{dt}/two/b", dt)
        for f in ["bitwise_and", "bitwise_or", "bitwise_xor", "divide"]:
            c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2})
            c.add(f, f"{dt}/random", {"x1": r1, "x2": r2})
        x = np.concatenate([e, int_randoms(f"{dt}/rest", dt)])
        for f in ["bitwise_invert", "sign", "isinf", "square", "positive", "floor", "ceil", "trunc"]:
            c.add(f, f"{dt}/edges-and-random", {"x": x})
        # shifts by every distance worth trying: none, some, the width, more, and below zero
        width = np.dtype(dt).itemsize * 8
        by = np.array([0, 1, 2, 7, width - 1, width, width + 1, 100] + ([-1, -8] if not dt.startswith("u") else []), dtype=dt)
        for f in ["bitwise_left_shift", "bitwise_right_shift"]:
            c.add(f, f"{dt}/every-distance", {"x1": x.reshape(-1, 1), "x2": by})
        # a power wraps around as a product does
        c.add("pow", f"{dt}/whole", {"x1": x.reshape(-1, 1), "x2": np.array([0, 1, 2, 3, 5, 8, 63, 100], dtype=dt)})
    b1, b2 = pairs(np.array([False, True]))
    for f in ["bitwise_and", "bitwise_or", "bitwise_xor", "divide"]:
        c.add(f, "bool/all", {"x1": b1, "x2": b2})
    c.add("bitwise_invert", "bool/all", {"x": np.array([False, True])})
    c.add("isinf", "bool/all", {"x": np.array([False, True])})

    # two dtypes, and shapes that broadcast
    for a, b in [("int8", "int64"), ("uint8", "int16"), ("uint8", "uint64"), ("int32", "uint32")]:
        x1, x2 = mixed_values(f"rest/{a}+{b}/1", a), mixed_values(f"rest/{a}+{b}/2", b)
        for f in ["bitwise_and", "bitwise_or", "bitwise_xor", "divide"]:
            c.add(f, f"mixed/{a}+{b}", {"x1": x1, "x2": x2})
        for f in ["bitwise_left_shift", "bitwise_right_shift"]:
            c.add(f, f"mixed/{a}+{b}", {"x1": x1, "x2": np.abs(x2 % 12)})
    c.add("bitwise_and", "mixed/bool+int16", {"x1": np.array([True, False, True]), "x2": np.array([3, 3, -2], dtype="int16")})
    c.add("divide", "mixed/bool+int8", {"x1": np.array([True, False, True]), "x2": np.array([3, 3, -2], dtype="int8")})
    for a, b in [("int8", "float32"), ("float32", "float64"), ("int64", "float64"), ("uint8", "float32")]:
        x1, x2 = mixed_values(f"rest/{a}+{b}/1", a), mixed_values(f"rest/{a}+{b}/2", b)
        for f in ["copysign", "nextafter", "floor_divide", "remainder"]:
            c.add(f, f"mixed/{a}+{b}", {"x1": x1, "x2": x2})
        for f in APPROXIMATE2:
            c.add(f, f"mixed/{a}+{b}", {"x1": x1, "x2": x2}, tol=TOLERANCE[f])
    for s1, s2 in BROADCASTS:
        label = f"{shape_label(s1)}+{shape_label(s2)}"
        for f, dt in [("floor_divide", "float64"), ("remainder", "float32"), ("copysign", "float64"), ("bitwise_xor", "int16"),
                      ("divide", "int8"), ("atan2", "float32"), ("hypot", "float64"), ("logaddexp", "float64")]:
            c.add(f, f"broadcast/{dt}/{label}",
                  {"x1": shaped(f"rest/{f}/1/{label}", dt, s1), "x2": shaped(f"rest/{f}/2/{label}", dt, s2)}, tol=TOLERANCE.get(f, 0))

    # a number on either side
    for dt in REAL:
        if dt == "bool":
            continue
        x = shaped(f"number/{dt}", dt, (2, 3))
        isfloat = dt.startswith("float")
        for n in [0, 1, 2, 3]:
            c.add_call("pow", f"number/{dt}/array-{n}", {"x1": x, "x2": n}, x ** n, tol=TOLERANCE["pow"] if isfloat and n == 3 else 0)
        small = np.arange(6).astype(dt).reshape(2, 3)
        c.add_call("pow", f"number/{dt}/3-array", {"x1": 3, "x2": small}, 3 ** small, tol=TOLERANCE["pow"] if isfloat else 0)
        c.add_call("pow", f"number/{dt}/2.5-array", {"x1": 2.5, "x2": small}, 2.5 ** small, tol=TOLERANCE["pow"])
        # the three exponents NumPy does not take a power for: a square, a root, a reciprocal
        with np.errstate(all="ignore"):
            for n in [0.5, 2.0, -1.0]:
                y = float_edges(dt) if isfloat else x
                c.add_call("pow", f"number/{dt}/array-{n}", {"x1": y, "x2": n}, y ** n)
            c.add_call("pow", f"number/{dt}/array-1.5", {"x1": x, "x2": 1.5}, x ** 1.5, tol=TOLERANCE["pow"])
        if isfloat:
            for f in ["floor_divide", "remainder"]:
                c.add(f, f"number/{dt}/array-3", {"x1": x, "x2": 3})
                c.add(f, f"number/{dt}/array-0.3", {"x1": x, "x2": 0.3})
                c.add(f, f"number/{dt}/0.3-array", {"x1": 0.3, "x2": x})
            for f in ["atan2", "hypot", "logaddexp", "copysign", "nextafter"]:
                for n in [2, -0.5]:
                    c.add(f, f"number/{dt}/array-{n}", {"x1": x, "x2": n}, tol=TOLERANCE.get(f, 0))
                    c.add(f, f"number/{dt}/{n}-array", {"x1": n, "x2": x}, tol=TOLERANCE.get(f, 0))
        else:
            for f in ["bitwise_and", "bitwise_or", "bitwise_xor", "bitwise_left_shift", "bitwise_right_shift", "divide"]:
                c.add(f, f"number/{dt}/array-3", {"x1": x, "x2": 3})
                c.add(f, f"number/{dt}/3-array", {"x1": 3, "x2": x})
            c.add("divide", f"number/{dt}/array-300", {"x1": x, "x2": 300})
            c.add("divide", f"number/{dt}/array-0.3", {"x1": x, "x2": 0.3})

    # in place
    for dt in ["float64", "float32", "int8", "uint64"]:
        x1 = shaped(f"inplace/{dt}/1", dt, (3, 4))
        for view in ["whole", "every-second"]:
            out = x1.copy()
            target = VIEWS[view](out)
            target **= 2
            c.add_call("ipow", f"{dt}/3x4-{view}-2", {"x1": x1, "view": view, "x2": 2}, target)
        if dt.startswith("float"):
            for f, np_f in [("ifloordiv", np.floor_divide), ("imod", np.remainder)]:
                out = x1.copy()
                np_f(out, 0.3, out=out)
                c.add_call(f, f"{dt}/3x4-0.3", {"x1": x1, "view": "whole", "x2": 0.3}, out)


# ---------------------------------------------------------------------------------------------
# random numbers: NumPy's legacy generator, RandomState (the step Random numbers)

# What a case does to the generator before the call it records: `name:n`, joined by commas.
# The answer of a call depends on everything drawn since the seed, and a normal draw keeps
# its second number for the next call, so calls are checked one after another too.
def random_before(r: np.random.RandomState, script: str):
    for step in script.split(","):
        name, n = step.split(":")
        n = int(n)
        if name == "random_sample": r.random_sample(n)
        elif name == "standard_normal": r.standard_normal(n)
        elif name == "one_normal":
            for _ in range(n): r.standard_normal()
        elif name == "randint": r.randint(0, 100, n)
        elif name == "bytes8": r.randint(0, 200, n, dtype="uint8")
        elif name == "shuffle": r.shuffle(np.arange(n))
        else: raise SystemExit(f"ERROR no step {name}")


def seed_label(seed) -> str:
    return str(seed) if isinstance(seed, int) else "array" + str(len(seed))


def build_random(c: Cases):
    def record(method: str, label: str, seed, args: dict, call, before: str = "", tol: int = 0):
        r = np.random.RandomState(seed)
        if before: random_before(r, before)
        out = np.asarray(call(r))
        seed_value = np.uint32(seed) if isinstance(seed, int) else np.array(seed, dtype=np.int64)
        lines = [f"case {seed_label(seed)}/{label}" + (f"/after-{before}" if before else ""), f"tol {tol}",
                 argument_text("seed", seed_value)]
        if before: lines.append(argument_text("before", before))
        lines += [argument_text(k, v) for k, v in args.items()]
        lines.append(f"out {array_text(out)}")
        c.by_function.setdefault("random_" + method if method != "random_sample" else method, []).extend(lines)

    seeds = [0, 1, 42, 12345, 2**31 - 1, 2**31, 2**32 - 1, [1, 2, 3], [0], list(range(700))]
    small = [0, 42, [1, 2, 3]]
    T = TOLERANCE

    # ---- the stream itself: floats in [0, 1), two 32-bit words each. 1500 of them need the
    # state to be remade four times (it holds 624 words)
    for seed in seeds:
        record("random_sample", "one", seed, {"size": None}, lambda r: r.random_sample())
        record("random_sample", "5", seed, {"size": (5,)}, lambda r: r.random_sample(5))
        record("random_sample", "2x3", seed, {"size": (2, 3)}, lambda r: r.random_sample((2, 3)))
    for seed in small:
        record("random_sample", "1500", seed, {"size": (1500,)}, lambda r: r.random_sample(1500))
        record("random_sample", "empty", seed, {"size": (0,)}, lambda r: r.random_sample(0))
        record("random_sample", "4", seed, {"size": (4,)}, lambda r: r.random_sample(4),
               before="random_sample:311,randint:7,shuffle:10")

    # ---- uniform: low + (high - low) * a float of the stream
    for seed in small:
        for low, high in [(0.0, 1.0), (-1.0, 1.0), (2.5, 2.75), (5.0, -5.0), (1e10, 1e12), (3.0, 3.0)]:
            record("uniform", f"{low}..{high}/6", seed, {"low": low, "high": high, "size": (6,)},
                   lambda r: r.uniform(low, high, 6))
        record("uniform", "one", seed, {"low": -2.0, "high": 3.0, "size": None}, lambda r: r.uniform(-2.0, 3.0))
        record("uniform", "2x2x2", seed, {"low": 0.0, "high": 10.0, "size": (2, 2, 2)},
               lambda r: r.uniform(0.0, 10.0, (2, 2, 2)))

    # ---- integers. NumPy draws them by rejection under a mask, from 32-bit words, from
    # pieces of a word for the small dtypes, from two words when the range needs more than 32 bits
    ranges = {
        "int64": [(0, 10), (0, 1), (-5, 5), (0, 2**31), (0, 2**32), (0, 2**32 + 1), (-2**62, 2**62),
                  (0, 1000003), (-2**63, 2**63 - 1), (2**40, 2**40 + 3), (7, 8), (0, 2**32 - 1)],
        "int32": [(0, 10), (-2**31, 2**31), (-7, 100), (0, 2**31), (5, 6)],
        "int16": [(0, 10), (-2**15, 2**15), (-300, 300), (0, 2**15)],
        "int8": [(0, 10), (-128, 128), (-3, 4), (0, 127)],
        "uint8": [(0, 10), (0, 256), (0, 200), (250, 256)],
        "uint16": [(0, 10), (0, 2**16), (0, 50000)],
        "uint32": [(0, 10), (0, 2**32), (0, 3000000000), (2**31, 2**32)],
        "uint64": [(0, 10), (0, 2**33), (0, 2**63 - 1), (2**62, 2**62 + 5)],
        "bool": [(0, 2), (0, 1), (1, 2)],
    }
    for seed in small:
        for dt, pairs_ in ranges.items():
            for low, high in pairs_:
                args = {"low": np.int64(low), "high": np.int64(high) if high < 2**63 else np.uint64(high)}
                record("randint", f"{dt}/{low}..{high}/9", seed, {**args, "size": (9,), "dtype": dt},
                       lambda r: r.randint(low, high, 9, dtype=dt))
            low, high = pairs_[0]
            args = {"low": np.int64(low), "high": np.int64(high)}
            record("randint", f"{dt}/{low}..{high}/one", seed, {**args, "size": None, "dtype": dt},
                   lambda r: r.randint(low, high, dtype=dt))
            record("randint", f"{dt}/{low}..{high}/3x4", seed, {**args, "size": (3, 4), "dtype": dt},
                   lambda r: r.randint(low, high, (3, 4), dtype=dt))
    record("randint", "int64/0..10/700", 42, {"low": np.int64(0), "high": np.int64(10), "size": (700,), "dtype": "int64"},
           lambda r: r.randint(0, 10, 700))
    record("randint", "uint8/0..200/50", 42, {"low": np.int64(0), "high": np.int64(200), "size": (50,), "dtype": "uint8"},
           lambda r: r.randint(0, 200, 50, dtype="uint8"), before="bytes8:3,random_sample:1")

    # ---- permutations and shuffles: one walk from the last place down, each step swaps with
    # a place drawn at or before it
    for seed in small:
        for n in [0, 1, 2, 10, 100, 1000]:
            record("permutation", f"n{n}", seed, {"n": n}, lambda r: r.permutation(n))
        x = np.arange(12, dtype=np.float64).reshape(4, 3) * 1.5
        record("permutation", "rows-4x3", seed, {"x": x}, lambda r: r.permutation(x))
        x3 = np.arange(24, dtype=np.int32).reshape(3, 4, 2)
        record("permutation", "blocks-3x4x2", seed, {"x": x3}, lambda r: r.permutation(x3))
        y = np.array([True, False, True, True, False])
        record("permutation", "bools-5", seed, {"x": y}, lambda r: r.permutation(y))

        def shuffled(a):
            def call(r):
                b = a.copy()
                r.shuffle(b)
                return b
            return call
        record("shuffle", "10", seed, {"x": np.arange(10)}, shuffled(np.arange(10)))
        record("shuffle", "rows-4x3", seed, {"x": x}, shuffled(x))
        record("shuffle", "blocks-3x4x2", seed, {"x": x3}, shuffled(x3))
        record("shuffle", "one", seed, {"x": np.array([7.0])}, shuffled(np.array([7.0])))
        record("shuffle", "10", seed, {"x": np.arange(10)}, shuffled(np.arange(10)), before="shuffle:10,one_normal:1")

    # ---- choice: with replacement it is randint, or a search in the running total of p;
    # without, a permutation's head, or draws repeated until enough differ
    p5 = np.array([0.1, 0.2, 0.3, 0.15, 0.25])
    p3 = np.array([0.5, 0.0, 0.5])
    letters = np.array([10.5, 20.5, 30.5, 40.5, 50.5])
    for seed in small:
        record("choice", "n10/6", seed, {"a": 10, "size": (6,), "replace": True}, lambda r: r.choice(10, 6))
        record("choice", "n10/one", seed, {"a": 10, "size": None, "replace": True}, lambda r: r.choice(10))
        record("choice", "n10/2x3", seed, {"a": 10, "size": (2, 3), "replace": True}, lambda r: r.choice(10, (2, 3)))
        record("choice", "n10/6/apart", seed, {"a": 10, "size": (6,), "replace": False},
               lambda r: r.choice(10, 6, replace=False))
        record("choice", "n10/10/apart", seed, {"a": 10, "size": (10,), "replace": False},
               lambda r: r.choice(10, 10, replace=False))
        record("choice", "n10/one/apart", seed, {"a": 10, "size": None, "replace": False},
               lambda r: r.choice(10, replace=False))
        record("choice", "n5/p/8", seed, {"a": 5, "size": (8,), "replace": True, "p": p5},
               lambda r: r.choice(5, 8, p=p5))
        record("choice", "n5/p/one", seed, {"a": 5, "size": None, "replace": True, "p": p5},
               lambda r: r.choice(5, p=p5))
        record("choice", "n3/p-with-zero/8", seed, {"a": 3, "size": (8,), "replace": True, "p": p3},
               lambda r: r.choice(3, 8, p=p3))
        record("choice", "n5/p/4/apart", seed, {"a": 5, "size": (4,), "replace": False, "p": p5},
               lambda r: r.choice(5, 4, replace=False, p=p5))
        record("choice", "n5/p/5/apart", seed, {"a": 5, "size": (5,), "replace": False, "p": p5},
               lambda r: r.choice(5, 5, replace=False, p=p5))
        record("choice", "x5/4", seed, {"x": letters, "size": (4,), "replace": True}, lambda r: r.choice(letters, 4))
        record("choice", "x5/one", seed, {"x": letters, "size": None, "replace": True}, lambda r: r.choice(letters))
        record("choice", "x5/3/apart", seed, {"x": letters, "size": (3,), "replace": False},
               lambda r: r.choice(letters, 3, replace=False))
        record("choice", "x5/p/2x2", seed, {"x": letters, "size": (2, 2), "replace": True, "p": p5},
               lambda r: r.choice(letters, (2, 2), p=p5))

    # ---- normal draws. The stream decides which pairs are kept; the numbers go through a
    # logarithm, which no standard defines to the last bit (decision 0009)
    for seed in seeds:
        record("standard_normal", "one", seed, {"size": None}, lambda r: r.standard_normal(), tol=T["standard_normal"])
        record("standard_normal", "5", seed, {"size": (5,)}, lambda r: r.standard_normal(5), tol=T["standard_normal"])
    for seed in small:
        record("standard_normal", "2x3", seed, {"size": (2, 3)}, lambda r: r.standard_normal((2, 3)), tol=T["standard_normal"])
        record("standard_normal", "1000", seed, {"size": (1000,)}, lambda r: r.standard_normal(1000), tol=T["standard_normal"])
        # an odd number of draws leaves one kept; other draws do not throw it away
        record("standard_normal", "4", seed, {"size": (4,)}, lambda r: r.standard_normal(4), tol=T["standard_normal"],
               before="standard_normal:3,random_sample:2,randint:3")
        record("standard_normal", "3", seed, {"size": (3,)}, lambda r: r.standard_normal(3), tol=T["standard_normal"],
               before="one_normal:5,shuffle:6")
        for loc, scale in [(0.0, 1.0), (10.0, 0.5), (-3.0, 100.0), (2.0, 0.0)]:
            record("normal", f"{loc}+{scale}/6", seed, {"loc": loc, "scale": scale, "size": (6,)},
                   lambda r: r.normal(loc, scale, 6), tol=T["normal"])
        record("normal", "one", seed, {"loc": 1.0, "scale": 2.0, "size": None}, lambda r: r.normal(1.0, 2.0), tol=T["normal"])
        record("normal", "2x2", seed, {"loc": 1.0, "scale": 2.0, "size": (2, 2)}, lambda r: r.normal(1.0, 2.0, (2, 2)), tol=T["normal"])
        for scale in [1.0, 0.25, 30.0]:
            record("exponential", f"{scale}/6", seed, {"scale": scale, "size": (6,)},
                   lambda r: r.exponential(scale, 6), tol=T["exponential"])
        record("exponential", "one", seed, {"scale": 1.0, "size": None}, lambda r: r.exponential(), tol=T["exponential"])


# How far, in units in the last place, an implementation may be from the stored value
# (decision 0009). Measured in the post *The referee*: NumPy itself moves by this much between
# machines, and so do the maths libraries of C and of JavaScript.
#
# A normal draw is a square root of a logarithm times a float: where the logarithm is one unit
# away the draw can be three (measured on 100,000 draws on each target, in the post *The same
# random numbers*, docs/devlog/data/the_same_random_numbers/normals.json; decision 0041).
TOLERANCE = {"exp": 2, "log": 2, "sin": 2, "cos": 2, "matmul": 4, "tensordot": 4, "vecdot": 4, "matrix_power": 8, "singular_norm": 16, "fourier": 8,
             "standard_normal": 4, "normal": 4, "exponential": 2}
# singular_norm: the norms 2, -2 and nuc are singular values, found another way than LAPACK's (decision 0092); difftest measured 8
# on these cases, and float32 is computed with float64 here and with float32 there.
# The functions of build_elementwise move by up to 2 as well (docs/devlog/data/
# the_rest_of_the_elementwise_functions/machines.py).
TOLERANCE |= {f: 2 for f in APPROXIMATE + APPROXIMATE2}


# ---------------------------------------------------------------------------------------------
# the files

def nim_name(function: str) -> str:
    head, *rest = function.split("_")
    return head + "".join(w.capitalize() for w in rest)


def module_text(function: str, lines: list[str]) -> str:
    header = [
        f"## NumPy's values for `{function}`: written by tools/reference.py, do not edit.",
        "## The text is read by tools/referee.nim; the page The referee explains the format.",
        f"const {nim_name(function)}Cases* = \"\"\"",
        f"nimarray-reference {FORMAT}",
        f"numpy {np.__version__}",
        f"function {function}",
    ]
    return "\n".join(header + lines + ['"""', ""])


def index_text(functions: list[str]) -> str:
    out = [
        "## Every file of reference/values/, by function: written by tools/reference.py, do not edit.",
    ]
    out += [f"import {f}_values" for f in functions]
    out += [
        "",
        "proc referenceValues*(): seq[(string, string)] =",
        "  ## The name of each function with reference values, and the text of its cases.",
        "  result = @[]",
    ]
    out += [f"  result.add ((\"{f}\", {nim_name(f)}Cases))" for f in functions]
    return "\n".join(out) + "\n"


def complex_cases() -> dict[str, list[str]]:
    """The cases of tools/reference_complex.py, which says why they need a process of their own."""
    import reference_complex
    env = dict(os.environ, NPY_DISABLE_CPU_FEATURES=reference_complex.WITHOUT)
    script = pathlib.Path(__file__).with_name("reference_complex.py")
    done = subprocess.run([sys.executable, "-W", "ignore", str(script)], env=env, stdout=subprocess.PIPE, text=True, check=True)
    return json.loads(done.stdout)


def main() -> int:
    warnings.simplefilter("ignore", RuntimeWarning)   # a mean of nothing, a float32 that overflows
    check = "--check" in sys.argv[1:]
    pinned = pinned_numpy()
    if np.__version__ != pinned:
        print(f"ERROR reference/PIN says NumPy {pinned}, this is NumPy {np.__version__}")
        return 1
    cases = build()
    for f, lines in complex_cases().items():
        cases.by_function.setdefault(f, []).extend(lines)
    functions = sorted(cases.by_function)
    files = {f"{f}_values.nim": module_text(f, cases.by_function[f]) for f in functions}
    files["index.nim"] = index_text(functions)

    stale = 0
    OUT.mkdir(parents=True, exist_ok=True)
    for name, text in files.items():
        path = OUT / name
        old = path.read_text() if path.exists() else None
        if old != text:
            stale += 1
            if check:
                print(f"ERROR {path.relative_to(ROOT)} is not what NumPy {pinned} says")
            else:
                path.write_text(text)
    for path in sorted(OUT.glob("*.nim")):
        if path.name not in files:
            stale += 1
            if check:
                print(f"ERROR {path.relative_to(ROOT)} is not written by this script")
            else:
                path.unlink()
    n_cases = sum(sum(1 for line in v if line.startswith("case ")) for v in cases.by_function.values())
    verb = "differ" if check else "written"
    print(f"reference: NumPy {pinned}, {len(functions)} functions, {n_cases} cases, {stale} files {verb}")
    return 1 if check and stale else 0


if __name__ == "__main__":
    sys.exit(main())
