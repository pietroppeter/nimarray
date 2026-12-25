"""The referee's cases for complex numbers. tools/reference.py runs this file, in a process of its
own, and puts its cases with the others: nothing here is run by hand.

Why another process: NumPy's product of two complex numbers changes with the processor. Where
there is an instruction that multiplies and adds with one rounding, NumPy uses it, and the real
part comes out other in its last bits, sometimes in all of them. With the instructions named in
`WITHOUT` turned off, NumPy computes the textbook formula, which is the same number on every
machine, and which nimarray computes. NumPy reads which ones to turn off when it is imported, and
the values of the real functions, which are already in the files, would move: so they are off here
and not there. (The post Complex numbers, docs/devlog/data/complex_numbers/machines.py, measured it.)
"""
from __future__ import annotations

import json
import math
import warnings

import numpy as np

import reference as r

WITHOUT = "X86_V4 AVX512_ICL AVX512_SPR X86_V3"
COMPLEX = ["complex128", "complex64"]
PARTS = {"complex128": "float64", "complex64": "float32"}
inf, nan = math.inf, math.nan

# How far an answer may be from NumPy's: for a complex one, in epsilons of its modulus (`whole`), for a
# real one in units in the last place (`tol`). A function not named here is compared to the bit.
# NumPy itself moves by about 3 between machines, 9 for a power (docs/devlog/data/complex_numbers/
# machines.json).
WHOLE = {f: 4 for f in ["sqrt", "exp", "log", "sin", "cos", "asin", "acos", "atan", "sinh", "cosh", "asinh", "acosh",
                        "atanh", "expm1", "log2", "log10", "sign"]}
WHOLE |= {"tan": 6, "tanh": 6, "pow": 12, "log1p": 4, "matmul": 4, "vecdot": 4, "tensordot": 4}


def make(re, im, dt: str) -> np.ndarray:
    """An array from its two parts. `re + 1j * im` would lose infinities and the sign of a zero."""
    re, im = np.broadcast_arrays(np.asarray(re, dtype=PARTS[dt]), np.asarray(im, dtype=PARTS[dt]))
    z = np.empty(re.shape, dtype=dt)
    z.real, z.imag = re, im
    return z


def numbers(label: str, dt: str, shape) -> np.ndarray:
    """Random numbers between -2 and 2 in both parts."""
    g = r.rng(f"complex/{label}/{dt}")
    n = int(np.prod(shape, dtype=int))
    return make(r.uniform(g, n), r.uniform(g, n), dt).reshape(shape)


def edges(dt: str) -> np.ndarray:
    """Every pair of parts among the ones that matter: both zeros, both infinities, a NaN."""
    values = np.array([0.0, -0.0, 1.0, -1.5, inf, -inf, nan])
    return make(values.reshape(-1, 1), values, dt).reshape(-1)


def hard(dt: str) -> dict[str, tuple]:
    """The cases that go wrong in a careless formula: overflow on the way, digits lost, the two sides
    of a cut. The sizes are the dtype's: 200 decimal digits are 25 in a complex64."""
    big, huge = (1e200, 1e308) if dt == "complex128" else (1e25, 1e38)
    eps = float(np.finfo(PARTS[dt]).eps)
    top = 710.0 if dt == "complex128" else 89.0
    thin = 1e-10 if dt == "complex128" else 1e-6
    return {
        "multiply": ([(1 + eps, 1), (inf, 0), (inf, inf), (inf, nan), (huge, huge)],
                     [(1 - eps / 2, 1), (1, 0), (1, 1), (1, 1), (10, 1)]),
        "divide": ([(1, 0), (1 / big, 1 / big), (huge, huge), (1, 1), (1, 1), (1, 1), (0, 0), (nan, 1)],
                   [(big, big), (1 / big, 1 / big), (huge, huge), (0, 0), (inf, inf), (-0.0, -0.0), (0, 0), (1, 1)]),
        "abs": ([(3 * big, 4 * big), (inf, nan), (nan, -inf), (3 / big, 4 / big), (huge, huge)],),
        "sign": ([(3, 4), (0, 0), (-0.0, -0.0), (inf, 1), (1, -inf), (inf, inf), (nan, 1), (0, -2)],),
        "sqrt": ([(-4, 0.0), (-4, -0.0), (huge, huge), (-1, thin), (-1, -thin), (1 / huge, 1 / huge), (0, 0), (-0.0, -0.0)],),
        "log": ([(-1, 0.0), (-1, -0.0), (0, 0), (-0.0, -0.0), (huge, huge), (1 / huge, 1 / huge), (0.6, 0.8), (1, thin)],),
        "exp": ([(top, 1.5), (-inf, inf), (-inf, 1), (inf, 0), (0, math.pi), (-1e4, 1), (inf, 1)],),
        "pow": ([(1, 2), (0, 0), (0, 0), (0, 0), (1, 1), (2, 0), (0, 1), (-1, 0), (1, 1), (2, 3)],
                [(2, 0), (-1, 0), (2, 0), (0, 0), (-3, 0), (0.5, 0), (0, 1), (0.5, 0), (99, 0), (1, 0)]),
        "tanh": ([(800, 1), (-800, 1), (inf, 1), (0, thin), (thin, 0), (20, 1), (1, inf)],),
        "tan": ([(1, 800), (1, -800), (thin, 0), (1, 20)],),
        "asin": ([(2, 0.0), (2, -0.0), (-2, 0.0), (-2, -0.0), (1, 0), (thin, 0), (big, big), (inf, 1), (0.5, thin)],),
        "acos": ([(2, 0.0), (2, -0.0), (-2, 0.0), (-2, -0.0), (1, 0), (0, 0), (big, big), (inf, 1)],),
        "atan": ([(thin, 0), (0.0, 2), (-0.0, 2), (0.0, -2), (-0.0, -2), (big, big), (0, 1), (inf, 1)],),
        "asinh": ([(0.0, 2), (-0.0, 2), (0.0, -2), (-0.0, -2), (thin, 0), (big, -big), (0, 1), (inf, 1)],),
        "acosh": ([(0.5, 0.0), (0.5, -0.0), (-2, 0.0), (-2, -0.0), (1, 0), (big, big), (0, 0), (inf, 1)],),
        "atanh": ([(2, 0.0), (2, -0.0), (-2, 0.0), (-2, -0.0), (thin, 0), (big, big), (0.5, 0), (inf, 1)],),
        "sinh": ([(top, 1), (-top, 1), (0, inf), (inf, 0), (inf, 1), (1, inf)],),
        "cosh": ([(top, 1), (-top, 1), (0, inf), (inf, 0), (inf, 1), (1, inf)],),
        "sin": ([(1, top), (1, -top), (inf, 0), (0, inf)],),
        "cos": ([(1, top), (1, -top), (inf, 0), (0, inf)],),
        "expm1": ([(thin, thin), (0, 0), (-0.0, -0.0), (0, math.pi)],),
        "log2": ([(8, 0), (-8, -0.0), (0, 0)],),
        "log10": ([(1000, 0), (-1000, -0.0), (0, 0)],),
        "log1p": ([(-2, 0.0), (-2, -0.0), (1, 1), (0, 0)],),
        "reciprocal": ([(big, big), (0, 0), (inf, 1), (1, inf), (1, 2), (2, 1)],),
        "square": ([(1 + eps, 1), (inf, 0), (big, big), (1, 1)],),
    }


def build() -> r.Cases:
    c = r.Cases()

    def close(f: str) -> dict:
        return {"whole": WHOLE.get(f, 0)}

    def record(f: str, label: str, args: dict, out, **near):
        c.add_call(f, label, args, out, **near)

    for dt in COMPLEX:
        part = PARTS[dt]
        # ---- one function, on the hard cases, on a row of random numbers, on a table and its views
        for f, args in hard(dt).items():
            given = [make([p[0] for p in a], [p[1] for p in a], dt) for a in args]
            names = ["x"] if len(given) == 1 else ["x1", "x2"]
            near = {"tol": 2} if f == "abs" else close(f)
            c.add(f, f"{dt}/hard", dict(zip(names, given)), **near)
        x, y = numbers("one", dt, 60), numbers("two", dt, 60)
        for f in ["negative", "positive", "round", "square", "reciprocal", "conj", "sign", "abs", "isnan", "isinf",
                  "isfinite", "sqrt", "exp", "log", "sin", "cos", "tan", "asin", "acos", "atan", "sinh", "cosh", "tanh",
                  "asinh", "acosh", "atanh", "expm1", "log2", "log10"]:
            near = {"tol": 2} if f == "abs" else close(f)
            c.add(f, f"{dt}/random", {"x": x}, **near)
        c.add("log1p", f"{dt}/random", {"x": x + 3}, **close("log1p"))    # far from where it loses its digits
        for f in ["negative", "positive", "round", "conj", "isnan", "isinf", "isfinite"]:
            c.add(f, f"{dt}/edges", {"x": edges(dt)})
        for f in ["real", "imag"]:
            c.add(f, f"{dt}/edges", {"x": edges(dt)})
            c.add(f, f"{dt}/2x3x4", {"x": numbers("parts", dt, (2, 3, 4))})
            c.add(f, f"{part}/real", {"x": numbers("parts", dt, 5).real})
        # ---- two arrays
        for f in ["add", "subtract", "multiply", "divide", "equal", "not_equal"]:
            c.add(f, f"{dt}/random", {"x1": x, "x2": y})
            for s1, s2 in r.BROADCASTS:
                c.add(f, f"{dt}/broadcast/{r.shape_label(s1)}+{r.shape_label(s2)}",
                      {"x1": numbers("left", dt, s1), "x2": numbers("right", dt, s2)})
        e1, e2 = r.pairs(edges(dt)[::3])
        for f in ["add", "subtract", "equal", "not_equal"]:
            c.add(f, f"{dt}/edges", {"x1": e1, "x2": e2})
        many = 1500                                    # enough to see one bit in a thousand
        for f in ["multiply", "divide"]:
            c.add(f, f"{dt}/many", {"x1": numbers("many/1", dt, many), "x2": numbers("many/2", dt, many)})
        c.add("equal", f"{dt}/one-part", {"x1": make([1, 1, 1], [2, 2, 3], dt), "x2": make([1, 2, 1], [2, 2, 2], dt)})
        base = numbers("pow", dt, 40)
        c.add("pow", f"{dt}/random", {"x1": base, "x2": numbers("pow/by", dt, 40)}, **close("pow"))
        c.add("pow", f"{dt}/whole", {"x1": base[:8].reshape(-1, 1), "x2": make(np.arange(-3, 6), 0, dt)})
        # ---- with a real array, and a number on either side
        for real in ["int8", "int64", "uint8", "float32", "float64", "bool"]:
            v = r.mixed_values(f"complex/mixed/{real}", real, 8)
            for f in ["add", "multiply", "subtract", "divide", "equal"]:
                c.add(f, f"mixed/{dt}+{real}", {"x1": x[:8], "x2": v})
                c.add(f, f"mixed/{real}+{dt}", {"x1": v, "x2": y[:8]})
            record("astype", f"{real}-to-{dt}", {"x": v, "dtype": dt}, v.astype(dt))
        other = COMPLEX[1 - COMPLEX.index(dt)]
        for f in ["add", "multiply", "divide"]:
            c.add(f, f"mixed/{dt}+{other}", {"x1": x[:8], "x2": numbers("other", other, 8)})
        record("astype", f"{dt}-to-{other}", {"x": numbers("cast", dt, (3, 4)), "dtype": other},
               numbers("cast", dt, (3, 4)).astype(other))
        record("astype", f"{dt}-to-bool", {"x": edges(dt), "dtype": "bool"}, edges(dt).astype(bool))
        t = numbers("number", dt, (2, 3))
        for f in ["add", "subtract", "multiply", "divide", "equal", "not_equal"]:
            for n in [2, 0.3, 2j, 0.5 - 1.5j]:
                c.add(f, f"number/{dt}/array-{n}", {"x1": t, "x2": n})
                c.add(f, f"number/{dt}/{n}-array", {"x1": n, "x2": t})
        for real in ["float32", "float64", "int8", "bool"]:
            v = r.shaped(f"complex/number/{real}", real, (2, 3))
            for f in ["add", "multiply", "divide"]:
                c.add(f, f"number/{real}-{dt}/array-2j", {"x1": v, "x2": 2j})
                c.add(f, f"number/{real}-{dt}/2j-array", {"x1": 1 + 2j, "x2": v})
        with np.errstate(all="ignore"):
            for n in [0, 1, 2, 3, -1, -2, 0.5, 2.0, 1.5]:
                record("pow", f"number/{dt}/array-{n}", {"x1": t, "x2": n}, t ** n, **(close("pow") if n in (0.5, 1.5) else {}))
            record("pow", f"number/{dt}/array-1j", {"x1": t, "x2": 1j}, t ** 1j, **close("pow"))
            record("pow", f"number/{dt}/2-array", {"x1": 2, "x2": t}, 2 ** t, **close("pow"))
            record("pow", f"number/{dt}/1j-array", {"x1": 1j, "x2": t}, 1j ** t, **close("pow"))
        # ---- made from parts
        g = r.float_edges(part)[[0, 1, 2, 3, -1, -2, -3]]
        record("complex", f"{dt}/edges", {"re": g.reshape(-1, 1), "im": g}, make(g.reshape(-1, 1), g, dt))
        # ---- reductions: the sum adds in NumPy's order, seen in the last bits
        for f in ["sum", "prod", "mean", "var", "std"]:
            sizes = [1, 2, 3, 4, 5, 7, 8, 63, 64, 65, 66, 128, 129, 1000] if f in ("sum", "mean", "var") else [1, 2, 9]
            for n in sizes + ([0] if f in ("sum", "prod") else []):
                c.add(f, f"{dt}/n{n}", {"x": numbers(f"{f}/n{n}", dt, n)})
        for f in ["sum", "prod", "mean", "any", "all", "count_nonzero", "var"]:
            for shape, axes in [((3, 4), [None, 0, 1, -1, (0, 1)]), ((2, 3, 4), [None, 0, 1, 2, (0, 2), (1, 2), (0, 1)])]:
                z = numbers(f"{f}/{shape}", dt, shape)
                if f in ("any", "all", "count_nonzero"):
                    z = np.round(z / 2)                  # many zeros, and numbers with one part zero
                for axis in axes:
                    if f == "var" and isinstance(axis, tuple):
                        continue
                    c.add(f, f"{dt}/{r.shape_label(shape)}/axis-{r.axis_label(axis)}", {"x": z, "=axis": axis})
            c.add(f, f"{dt}/keepdims", {"x": numbers(f, dt, (3, 4)), "=axis": 0, "=keepdims": True})
        for f in ["sum", "mean"]:
            for shape in [(300, 7), (7, 300), (40, 90)]:
                z = numbers(f"{f}/large/{shape}", dt, shape)
                for axis in [None, 0, 1]:
                    c.add(f, f"{dt}/{r.shape_label(shape)}/axis-{r.axis_label(axis)}", {"x": z, "=axis": axis})
            for view in ["reversed", "every-second", "transposed"]:
                z = numbers(f"{f}/view", dt, (9, 70))
                for axis in [None, 0, 1]:
                    record(f, f"{dt}/9x70-{view}/axis-{r.axis_label(axis)}", {"x": z, "view": view, "axis": axis},
                           getattr(np, f)(r.VIEWS[view](z), axis=axis))
        c.add("sum", f"{dt}/special", {"x": edges(dt)[:4]})
        for f in ["cumulative_sum", "cumulative_prod"]:
            c.add(f, f"{dt}/n20", {"x": numbers(f, dt, 20)})
            for axis in [0, 1]:
                c.add(f, f"{dt}/3x4/axis-{axis}", {"x": numbers(f, dt, (3, 4)), "=axis": axis})
            c.add(f, f"{dt}/initial", {"x": numbers(f, dt, 5), "=include_initial": True})
        c.add("diff", f"{dt}/n9", {"x": numbers("diff", dt, 9)})
        # ---- moved, joined, chosen, picked
        z = numbers("views", dt, (2, 3, 4))
        for shape in [(24,), (6, 4), (3, 2, 4)]:
            c.add("reshape", f"{dt}/2x3x4-to-{r.shape_label(shape)}", {"x": z, "shape": shape})
        for axes in [(2, 1, 0), (1, 0, 2)]:
            c.add("permute_dims", f"{dt}/2x3x4-axes-{r.shape_label(axes)}", {"x": z, "axes": axes})
        c.add("matrix_transpose", f"{dt}/2x3x4", {"x": z})
        c.add("flip", f"{dt}/2x3x4-axis-1", {"x": z, "=axis": 1})
        a, b = numbers("join/1", dt, (2, 3)), numbers("join/2", dt, (2, 3))
        for axis in [0, 1]:
            record("concat", f"{dt}/2x3+2x3/axis-{axis}", {"x0": a, "x1": b, "axis": axis}, np.concat([a, b], axis=axis))
        record("concat", f"{dt}+float32/axis-0", {"x0": a, "x1": b.real.astype("float32"), "axis": 0},
               np.concat([a, b.real.astype("float32")], axis=0))
        record("stack", f"{dt}/2x3+2x3/axis-1", {"x0": a, "x1": b, "axis": 1}, np.stack([a, b], axis=1))
        c.add("take", f"{dt}/3x4-axis-1", {"x": z[0], "indices": np.array([2, 0, -1]), "=axis": 1})
        c.add("repeat", f"{dt}/n5", {"x": z[0, 0], "repeats": 2})
        c.add("where", f"{dt}/3x4", {"condition": z[0].real > 0, "x1": z[0], "x2": z[1]})
        c.add("where", f"{dt}/broadcast", {"condition": z[0, 0].real > 0, "x1": z[0], "x2": z[1, :, :1]})
        for f in ["zeros", "ones"]:
            c.add(f, f"{dt}/2x3", {"shape": (2, 3), "=dtype": dt})
        record("full", f"{dt}/2x3-2j", {"shape": (2, 3), "fill_value": 1 + 2j, "dtype": dt}, np.full((2, 3), 1 + 2j, dtype=dt))
        for f in ["zeros_like", "ones_like"]:
            c.add(f, f"{dt}/2x3", {"x": a})
        for spec in ["_,1", "1", "_|-1,_|2", "^1,0", "0,1..2"]:
            m = z[0]
            at = r.nim_index(spec, m.shape)
            record("getitem", f"{dt}/3x4/{spec}", {"x": m, "index": spec}, m[at])
            for label, value in [("number", 1 + 2j), ("real", 7), ("half", 0.5)]:
                w = m.copy()
                w[at] = value
                record("setitem", f"{dt}/3x4/{spec}={label}", {"x": m, "index": spec, "value": value}, w)
        w = m.copy()
        w[1] = z[1, 0].real.astype("float32")
        record("setitem", f"{dt}/3x4/1=float32", {"x": m, "index": "1", "value": z[1, 0].real.astype("float32")}, w)
        x1, x2 = z[0], z[1]
        for f, op in [("iadd", np.add), ("isub", np.subtract), ("imul", np.multiply), ("itruediv", np.divide)]:
            for view in ["whole", "reversed", "every-second"]:
                for label, by in [("complex", 0.5 - 2j), ("real", 3)] + ([("array", x2)] if view != "every-second" else []):
                    out = x1.copy()
                    target = r.VIEWS[view](out)
                    op(target, by, out=target)
                    record(f, f"{dt}/3x4-{view}-{label}", {"x1": x1, "view": view, "x2": by}, target)
        out = x1.copy()
        out += x2.real
        record("iadd", f"mixed/{dt}+={part}", {"x1": x1, "view": "whole", "x2": x2.real}, out)
        # ---- products of matrices: whole numbers to the bit, others within the tolerance (BLAS)
        for s1, s2 in [((2, 3), (3, 2)), ((3,), (3,)), ((2, 3), (3,)), ((2, 2, 3), (3, 4))]:
            m1, m2 = np.round(numbers("matmul/1", dt, s1) * 4), np.round(numbers("matmul/2", dt, s2) * 4)
            c.add("matmul", f"{dt}/whole/{r.shape_label(s1)}@{r.shape_label(s2)}", {"x1": m1, "x2": m2})
        m1, m2 = numbers("matmul/1", dt, (4, 5)), numbers("matmul/2", dt, (5, 3))
        m1, m2 = make(abs(m1.real), 0.1 * m1.imag, dt), make(abs(m2.real), 0.1 * m2.imag, dt)      # nothing cancels
        c.add("matmul", f"{dt}/positive/4x5@5x3", {"x1": m1, "x2": m2}, **close("matmul"))
        v1, v2 = np.round(numbers("vecdot/1", dt, (3, 4)) * 4), np.round(numbers("vecdot/2", dt, (3, 4)) * 4)
        c.add("vecdot", f"{dt}/whole/3x4", {"x1": v1, "x2": v2})
        # ---- the linalg extension: views and sums to the bit, powers of whole numbers too
        z = numbers("linalg", dt, (2, 3, 4))
        for offset in [0, 1, -1]:
            for f in ["diagonal", "trace"]:
                r.linalg(c, f, f"{dt}/2x3x4/{offset}", {"x": z, "=offset": offset})
                r.linalg(c, f, f"{dt}/2x3x4-transposed/{offset}", {"x": z, "view": "transposed", "=offset": offset})
        r.linalg(c, "outer", f"{dt}/3+4", {"x1": z[0, :, 0], "x2": z[1, 0]})
        r.linalg(c, "cross", f"{dt}/4x3", {"x1": z[0].T, "x2": z[1].T})
        r.linalg(c, "cross", f"{dt}/3x4+float32/0", {"x1": z[0], "x2": z[1].real.astype("float32"), "=axis": 0})
        for n in [0, 1, 2, 3, 6]:
            r.linalg(c, "matrix_power", f"{dt}/whole/{n}", {"x": np.round(z[:, :2, :2]), "n": n})
        for p in [0, 1, 2, inf, -inf]:
            for axis in [None, 1, (0, 2)]:
                # the modulus moves by 2 between machines, as `abs`
                r.linalg(c, "vector_norm", f"{dt}/2x3x4/{p}/axis-{r.axis_label(axis)}", {"x": z, "=axis": axis, "=ord": p},
                         tol=0 if p in (0, 2) else 2)
        r.linalg(c, "vector_norm", f"{dt}/2x3x4/3", {"x": z, "=ord": 3}, tol=4)
        for p in r.MATRIX_NORMS:
            r.linalg(c, "matrix_norm", f"{dt}/2x3x4/{p}", {"x": z, "=ord": p}, tol=0 if p == "fro" else 2)
        for number, label in [(1j, "complex")]:
            for d in ["bool", "int8", "int64", "uint8", "float32", "float64", "complex64", "complex128"]:
                if dt == "complex128":
                    record("result_type_number", f"{d}+{label}", {"x": np.empty(0, dtype=d), "number": number},
                           np.empty(0, dtype=np.result_type(np.dtype(d), number)))
    # the hard cases of the sum: more numbers than NumPy gathers at a time. Few, for they are long
    for n in [10000]:
        z = np.tile(numbers("sum/long", "complex64", 100), n // 100)
        c.add_call("sum_tiled", f"complex64/n{n}", {"x": z[:100], "times": n // 100, "view": "whole"}, np.sum(z))
        c.add_call("sum_tiled", f"complex64/n{n}-reversed", {"x": z[:100], "times": n // 100, "view": "reversed"}, np.sum(z[::-1]))
        m = z.reshape(100, 100)
        c.add_call("sum_tiled", f"complex64/n{n}-table", {"x": z[:100], "times": n // 100, "view": "transposed"},
                   np.sum(m[:, ::2].T))
    return c


if __name__ == "__main__":
    warnings.simplefilter("ignore", RuntimeWarning)
    print(json.dumps(build().by_function))
