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
import math
import pathlib
import sys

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
    if isinstance(value, np.ndarray):
        return f"in {name} {array_text(value)}"
    if value is None:
        return f"arg {name} none"
    if isinstance(value, bool):
        return f"arg {name} bool {int(value)}"
    if isinstance(value, int):
        return f"arg {name} int {value}"
    if isinstance(value, float):
        return f"arg {name} float {tokens(np.float64(value))[0]}"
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

    def add(self, function: str, label: str, args: dict, tol: int = 0):
        """Calls NumPy and records the call. `tol` is how many units in the last place an
        implementation may be away (0: the same bits; decision 0009)."""
        positional = [v for k, v in args.items() if not k.startswith("=")]
        keywords = {k[1:]: v for k, v in args.items() if k.startswith("=")}
        with np.errstate(all="ignore"):
            out = getattr(np, function)(*positional, **keywords)
        lines = [f"case {label}", f"tol {tol}"]
        lines += [argument_text(k.lstrip("="), v) for k, v in args.items()]
        lines.append(f"out {array_text(out)}")
        self.by_function.setdefault(function, []).extend(lines)

    def add_call(self, function: str, label: str, args: dict, out):
        """Records a call that is not one NumPy function: `out` is what NumPy returned for it.
        For a slice, which Python writes with brackets."""
        lines = [f"case {label}", "tol 0"]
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
    return c


# How far, in units in the last place, an implementation may be from the stored value
# (decision 0009). Measured in the post *The referee*: NumPy itself moves by this much between
# machines, and so do the maths libraries of C and of JavaScript.
TOLERANCE = {"exp": 2, "log": 2, "sin": 2, "cos": 2}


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


def main() -> int:
    check = "--check" in sys.argv[1:]
    pinned = pinned_numpy()
    if np.__version__ != pinned:
        print(f"ERROR reference/PIN says NumPy {pinned}, this is NumPy {np.__version__}")
        return 1
    cases = build()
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
