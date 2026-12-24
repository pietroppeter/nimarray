# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""Asks NumPy (at the version of reference/PIN) what every chain of two operations on an
array with four axes gives, and writes numpy_cases.txt beside this file.

    uv run docs/devlog/data/why_many_dimensions/numpy_cases.py

The start is `np.arange(36).reshape(2, 3, 2, 3) - 12`, so some items are negative. A line
is a chain and NumPy's answer:
    operations | shape | strides in items | offset in items | shared or apart | items
Strides and offset are written only for a view of the start (`-` otherwise): NumPy is free
to lay out a new array as it likes. The operations are the ones of nd.nim that the post
*Why so many dimensions?* uses, which compare.nim mirrors.
"""
import pathlib

import numpy as np


def available(a):
    ops = []
    for axis in range(a.ndim):
        n = a.shape[axis]
        for i in sorted({0, n - 1}):
            ops.append(f"pick {axis} {i}")
        for to in range(a.ndim):
            if to != axis:
                ops.append(f"move {axis} {to}")
        ops += [f"sum {axis}", f"mean {axis}", f"step {axis}", f"rev {axis}"]
    return ops


def apply(a, op):
    name, *numbers = op.split()
    axis = int(numbers[0])
    index = [slice(None)] * axis
    if name == "pick":
        return a[tuple(index + [int(numbers[1])])]
    if name == "move":
        return np.moveaxis(a, axis, int(numbers[1]))
    if name == "sum":
        return a.sum(axis=axis)
    if name == "mean":
        return a.sum(axis=axis) // a.shape[axis]
    if name == "step":
        return a[tuple(index + [slice(None, None, 2)])]
    return a[tuple(index + [slice(None, None, -1)])]


def describe(a, start):
    shared = np.shares_memory(a, start)
    if shared:
        item = a.itemsize
        strides = " ".join(str(s // item) for s in a.strides)
        offset = str((a.__array_interface__["data"][0] - start.base.__array_interface__["data"][0]) // item)
    else:
        strides, offset = "-", "-"
    return " | ".join([
        " ".join(map(str, a.shape)),
        strides,
        offset,
        "shared" if shared else "apart",
        " ".join(map(str, np.asarray(a).ravel().tolist())),
    ])


def main():
    start = (np.arange(36) - 12).reshape(2, 3, 2, 3)
    lines = []
    for first in available(start):
        b = apply(start, first)
        lines.append(first + " | " + describe(b, start))
        for second in available(b):
            lines.append(first + "; " + second + " | " + describe(apply(b, second), start))
    out = pathlib.Path(__file__).with_name("numpy_cases.txt")
    out.write_text("\n".join(lines) + "\n")
    print(f"{len(lines)} chains written to {out.name} (NumPy {np.__version__})")


if __name__ == "__main__":
    main()
