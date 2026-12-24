# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""Asks NumPy (at the version of reference/PIN) what every chain of the explorer's operations
gives, starting from np.arange(12), and writes numpy_cases.txt beside this file.

    uv run docs/devlog/data/pictures_of_an_array/numpy_cases.py

A line is a chain and NumPy's answer:
    operations | shape | strides in items | offset in items | shares memory with the start | items
The operations are the ones of ops.nim (`available`), which this file mirrors. The page
*Pictures of an array* runs the toy array on every chain and compares.
"""
import pathlib

import numpy as np

DEPTH = 3


def shapes_of(size):
    out = [(size,)]
    out += [(rows, size // rows) for rows in range(2, size) if size % rows == 0]
    if size == 12:
        out.append((2, 2, 3))
    return out


def available(a):
    ops = [("reshape " + " ".join(map(str, s)), s) for s in shapes_of(a.size) if s != a.shape]
    if a.ndim > 1:
        ops.append(("T", None))
    for axis in range(min(a.ndim, 2)):
        if a.shape[axis] > 1:
            ops += [(f"step{axis}", None), (f"rev{axis}", None), (f"tail{axis}", None)]
    ops.append(("copy", None))
    return ops


def apply(a, op):
    name, shape = op
    if name.startswith("reshape"):
        return a.reshape(shape)
    if name == "T":
        return a.T
    if name == "copy":
        return a.copy()
    axis = int(name[-1])
    index = [slice(None)] * axis
    index.append({"step": slice(None, None, 2), "rev": slice(None, None, -1), "tail": slice(1, None)}[name[:-1]])
    return a[tuple(index)]


def owner(a):
    while a.base is not None:
        a = a.base
    return a


def describe(a, start):
    item = a.itemsize
    offset = (a.__array_interface__["data"][0] - owner(a).__array_interface__["data"][0]) // item
    return " | ".join([
        " ".join(map(str, a.shape)),
        " ".join(str(s // item) for s in a.strides),
        str(offset),
        "shared" if np.shares_memory(a, start) else "apart",
        " ".join(map(str, a.ravel().tolist())),
    ])


def main():
    start = np.arange(12)
    lines = []
    level = [("", start)]
    for _ in range(DEPTH):
        following = []
        for chain, a in level:
            for op in available(a):
                b = apply(a, op)
                name = (chain + "; " if chain else "") + op[0]
                lines.append(name + " | " + describe(b, start))
                following.append((name, b))
        level = following
    out = pathlib.Path(__file__).with_name("numpy_cases.txt")
    out.write_text("\n".join(lines) + "\n")
    print(f"{len(lines)} chains written to {out.name} (NumPy {np.__version__})")


if __name__ == "__main__":
    main()
