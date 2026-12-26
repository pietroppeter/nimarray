# NumPy at the pin on the numbers of bench.mjs: what each case sums up to. Run with `uv run numpy_answers.py`;
# numpy_answers.txt keeps what it printed, as `case | size | sum of the answer`.
# /// script
# dependencies = ["numpy==2.5.5"]
# ///
import numpy as np


def numbers(n, seed):
    i = np.arange(1, n + 1, dtype=np.float64)
    x = i * 0.6180339887498949 + seed * 0.31
    return 0.5 + 1.5 * (x - np.floor(x))


print("# numpy |", np.__version__)
for n in (10, 1000, 1000000):
    a, b, c = numbers(n, 1), numbers(n, 2), numbers(n, 3)
    print("add |", n, "|", repr(float((a + b).sum())))
    print("formula |", n, "|", repr(float((a * b + c).sum())))
    print("exp |", n, "|", repr(float(np.exp(a).sum())))
    print("sum |", n, "|", repr(float(a.sum())))
for n in (10, 100, 300):
    a, b = numbers(n * n, 1).reshape(n, n), numbers(n * n, 2).reshape(n, n)
    print("matmul |", n, "|", repr(float((a @ b).sum())))
