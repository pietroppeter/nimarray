# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""The order a new array lies in memory: asks NumPy (at the version of reference/PIN) for the
strides of what an operation gives when its arguments are views, and writes reference/orders.nim.

    uv run tools/orders.py

NumPy keeps the order its arguments have in memory, so `a.T + a.T` is itself a transposed array,
and a sum over it adds in another order than a sum over a copy: it is seen in the last bits of a
variance. The referee's cases (tools/reference.py) compare values; here each line has the strides
too. tests/test_orders.nim runs the CPU backend on every line.

A line is an operation, its arguments, and NumPy's answer:
    operation | argument [| argument [| argument]] | strides in items | sum of the answer
An argument is `memory shape / axes / steps`: the numbers `(k * 7919 % 1009) / 1000.0` in rows of
that shape, the axes permuted so, then each axis read with its step (`a[::step]`). The operations:
`sqrt`, `add`, `where` (of the first above 0.5, the second and the third), `sum`, `var` over the
axes after the name, `concat` along the axis after the name, and `roll` by the shift and along the
axis after it. The stride of an axis of one item is written 0: nothing reads it. The sum is
the hexadecimal of a float64. CI never runs this script: the file is committed.
"""
import pathlib
import struct

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent
LINES = 500
JOINED = 200


def argument(r, shape, may_stretch):
    """A view of that shape (or one that broadcasts to it), and its text."""
    n = len(shape)
    lengths = [1 if may_stretch and r.random_sample() < 0.25 else length for length in shape]
    steps = [int(r.choice([1, 1, 1, 2, -1])) for _ in shape]
    axes = [int(k) for k in (r.permutation(n) if r.random_sample() < 0.8 else range(n))]
    memory = [0] * n
    for k, axis in enumerate(axes):                 # axis k of the view is axis `axis` in memory
        memory[axis] = lengths[k] * abs(steps[k])
    a = (np.arange(int(np.prod(memory))) * 7919 % 1009 / 1000.0).reshape(memory).transpose(axes)
    a = a[tuple(slice(None, None, s) for s in steps)]
    return a, " / ".join(" ".join(map(str, v)) for v in (memory, axes, steps))


def line(name, texts, out):
    strides = [0 if n == 1 else s // out.itemsize for n, s in zip(out.shape, out.strides)]
    total = struct.pack(">d", float(np.sum(out))).hex()
    return " | ".join([name, *texts, " ".join(map(str, strides)), total])


def main():
    r = np.random.RandomState(20261224)
    lines = []
    for k in range(LINES):
        shape = [int(v) for v in r.choice([1, 2, 3, 5, 9, 17], size=int(r.choice([2, 3, 3, 4])))]
        name = ["add", "where", "sum", "var", "sqrt"][k % 5]
        if name in ("sum", "var"):
            x, text = argument(r, shape, False)
            axes = tuple(i for i in range(len(shape)) if r.random_sample() < 0.4)
            out = getattr(np, name)(x, axis=axes, keepdims=True)
            name, texts = " ".join([name, *map(str, axes)]), [text]
        else:
            count = {"add": 2, "where": 3, "sqrt": 1}[name]
            made = [argument(r, shape, count > 1) for _ in range(count)]
            xs, texts = [m[0] for m in made], [m[1] for m in made]
            out = (np.where(xs[0] > 0.5, xs[1], xs[2]) if name == "where" else getattr(np, name)(*xs))
        lines.append(line(name, texts, out))
    for k in range(JOINED):
        shape = [int(v) for v in r.choice([1, 2, 3, 5, 9, 17], size=int(r.choice([2, 3, 3, 4])))]
        axis = int(r.randint(0, len(shape)))
        if k % 2:
            x, text = argument(r, shape, False)
            shift = int(r.randint(-9, 10))
            lines.append(line(f"roll {shift} {axis}", [text], np.roll(x, shift, axis=axis)))
        else:
            made = []
            for _ in range(int(r.choice([2, 2, 3]))):
                shape[axis] = int(r.choice([1, 2, 3, 5, 9]))
                made.append(argument(r, shape, False))
            lines.append(line(f"concat {axis}", [m[1] for m in made], np.concat([m[0] for m in made], axis=axis)))
    (ROOT / "reference" / "orders.nim").write_text("\n".join([
        "## The order NumPy's answers lie in memory: written by tools/orders.py, do not edit.",
        "## A line: operation | arguments | strides in items | sum of the answer.",
        'const memoryOrders* = """', f"numpy {np.__version__}", *lines, '"""', ""]))
    print(f"{len(lines)} operations written to reference/orders.nim (NumPy {np.__version__})")


if __name__ == "__main__":
    main()
