# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""What NumPy answers where its rules for several indices surprise people.

    uv run rules.py > rules.txt
"""
import numpy as np

x = np.arange(24).reshape(2, 3, 4)
i = np.array([0, 1])
print("x.shape            ", x.shape)
print("x[:, [0, 1], 0]    ", x[:, i, 0].shape)
print("x[0, :, [0, 1]]    ", x[0, :, i].shape)
print("x[0][:, [0, 1]]    ", x[0][:, i].shape)
c = np.arange(9).reshape(3, 3)
print("c[[0, 2], [0, 2]]  ", c[[0, 2], [0, 2]].tolist())
print("c[np.ix_(...)]     ", c[np.ix_([0, 2], [0, 2])].tolist())
a = np.zeros(4, int)
a[np.array([1, 1, 3, 1])] += 1
print("a[[1, 1, 3, 1]] += 1", a.tolist())
