# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""The formulas of tryout.nim in NumPy: prints the same lines (millionths, rounded)."""
import numpy as np


def show(name, x):
    print(name + ":", *[int(round(v * 1e6)) for v in np.ravel(x)])


w = np.array([0.0, 0.5, 1.0, 2.0])
s = 1j * w
h = 1 / (1 + s)
show("filter", np.abs(h))

k = np.arange(5)
z = np.exp(2j * np.pi * k / 5)
show("circle real", z.real)
show("circle imag", z.imag)

n = np.arange(4)
x = np.array([1.0, 2.0, 0.0, -1.0])
turns = np.exp(-2j * np.pi * (n[:, None] * n) / 4)
X = (turns * x).sum(axis=1)
show("fourier real", X.real)
show("fourier imag", X.imag)
show("power", (X * X.conj()).real)
