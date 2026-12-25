# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""Chains of views: asks NumPy (at the version of reference/PIN) what every chain of up to
three operations gives, starting from np.arange(12), and writes reference/chains.nim.

    uv run tools/chains.py

The referee's cases (tools/reference.py) say which values a view has. They cannot say that
nothing was copied: for that, each line here has NumPy's shape, strides (divided by the size of
an item: nimarray counts items), offset, and whether the answer still shares memory with the
start. tests/test_views.nim runs the CPU backend on every chain and compares all five.

A line is a chain and NumPy's answer:
    operations | shape | strides in items | offset in items | shared or apart | items
The operations: `reshape 3 4`, `T` (the axes reversed), `step0` (`a[::2]` on axis 0), `rev0`
(`a[::-1]`), `tail0` (`a[1:]`), `pick0` (`a[1, ...]`, one item and the axis goes: nimarray's `a[1]`;
`pick1` is `a[:, 1, ...]`, nimarray's `a[_, 1]`), `diag1` (`np.linalg.diagonal(a, offset=1)`), `new0` (`np.expand_dims(a, 0)`, nimarray's `a[newaxis]`),
and `copy`. The chains come from the side quest *Pictures of an
array* (docs/devlog/data/pictures_of_an_array/numpy_cases.py), where a toy array passed them.
CI never runs this script: the file is committed.
"""
import pathlib

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent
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
            ops += [(f"step{axis}", None), (f"rev{axis}", None), (f"tail{axis}", None), (f"pick{axis}", None)]
    if a.ndim > 1:
        # only where the diagonal has items: of an empty one, nobody reads the offset
        ops += [(f"diag{k}", None) for k in (0, 1) if min(a.shape[-2], a.shape[-1] - k) > 0]
    if a.ndim < 3:
        ops.append(("new0", None))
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
    if name == "new0":
        # nimarray's `a[newaxis]` is `expandDims(a, 0)`, so that is what NumPy is asked.
        # NumPy's own `a[np.newaxis]` differs in one number nothing reads: it writes a stride
        # of 0 for the new axis, which has one item, where expand_dims writes the reshape's
        return np.expand_dims(a, 0)
    if name.startswith("diag"):
        return np.linalg.diagonal(a, offset=int(name[-1]))
    axis = int(name[-1])
    index = [slice(None)] * axis
    if name.startswith("pick"):
        # the ellipsis keeps NumPy's answer an array when no axis is left: without it NumPy
        # hands back a number of its own, a copy, where nimarray gives an array with no axes
        # that still shares (decision 0029)
        return a[tuple(index + [1, Ellipsis])]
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
    text = "\n".join([
        "## NumPy's answers for chains of views: written by tools/chains.py, do not edit.",
        "## A line: operations | shape | strides in items | offset | shared or apart | items.",
        'const viewChains* = """',
        f"numpy {np.__version__}",
        *lines,
        '"""',
        "",
    ])
    (ROOT / "reference" / "chains.nim").write_text(text)
    print(f"{len(lines)} chains written to reference/chains.nim (NumPy {np.__version__})")


if __name__ == "__main__":
    main()
