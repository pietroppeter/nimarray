# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
"""Writes expected.nim: a small picture with holes, one of them at a corner, and what the holes
settle to. NumPy finds it in one step: "every missing pixel is the mean of its neighbours" is a
system of linear equations, one for each missing pixel, and numpy.linalg.solve solves it.
   uv run docs/devlog/data/heal_a_picture/oracle.py > docs/devlog/data/heal_a_picture/expected.nim"""
import numpy as np

rng = np.random.RandomState(7)
rows, columns = 9, 11
p = np.round(rng.uniform(size=(rows, columns)), 3)
hole = np.zeros(p.shape, bool)
hole[2:6, 3:8] = True     # inside
hole[0:3, 0:2] = True     # at a corner
hole[8, 9] = hole[6, 10] = True
places = list(zip(*np.nonzero(hole)))
number = {at: k for k, at in enumerate(places)}
A, b = np.zeros((len(places),) * 2), np.zeros(len(places))
for (r, c), k in number.items():
    for at in ((r - 1, c), (r + 1, c), (r, c - 1), (r, c + 1)):
        if 0 <= at[0] < rows and 0 <= at[1] < columns:
            A[k, k] += 1
            if at in number: A[k, number[at]] -= 1
            else: b[k] += p[at]
x = np.linalg.solve(A, b)

def lines(name, what, values):
    print(f"  {name}*: seq[float] = @[{', '.join(values)}]  ## {what}")

print("## Written by oracle.py with NumPy 2.5.5: what `heal` must settle to.")
print("import std/math")
print("const")
print(f"  smallShape*: seq[int] = @[{rows}, {columns}]")
lines("damaged", "the picture row by row, NaN where a pixel is missing",
      ["NaN" if h else repr(float(v)) for v, h in zip(p.ravel(), hole.ravel())])
lines("solved", "the missing pixels, from the equations", [repr(float(v)) for v in x])
