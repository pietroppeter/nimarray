# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
"""Writes expected.nim: what NumPy says of three of the pictures, drawn again here with NumPy.
   uv run docs/devlog/data/a_picture_in_few_numbers/oracle.py > docs/devlog/data/a_picture_in_few_numbers/expected.nim"""
import numpy as np

rows, columns = 72, 96
y, x = np.arange(rows)[:, None] // 2, np.arange(columns) // 2
across, down = abs(x % 12 - 6), abs(y % 12 - 6)
far = across + down
mosaic = np.select([far <= 1, far <= 3, far <= 5], [0.05, 0.95, 0.35], 0.85)
mosaic = np.where((across == 6) | (down == 6), 0.15, mosaic)
edge = np.minimum(np.minimum(y, 35 - y), np.minimum(x, 47 - x))
mosaic = np.where(edge < 3, np.where(edge == 1, 0.95, 0.15), mosaic)

noise = np.random.RandomState(23).random_sample((rows, columns))

y, x, turn = np.arange(rows)[:, None] - 35.5, np.arange(columns) - 47.5, np.radians(30)
bar = 1.0 * ((abs(np.cos(turn) * x + np.sin(turn) * y) < 24) & (abs(np.cos(turn) * y - np.sin(turn) * x) < 8))

print("## Written by oracle.py with NumPy 2.5.5: the weights of the parts of three pictures, and the noise after five parts.")
print("const")
for name, picture in [("mosaic", mosaic), ("noise", noise), ("bar", bar)]:
    s = np.linalg.svd(picture, compute_uv=False)
    print(f"  {name}Weights*: seq[float] = @[{', '.join(repr(float(v)) for v in s)}]")
u, s, vh = np.linalg.svd(noise, full_matrices=False)
five = (u[:, :5] * s[:5]) @ vh[:5]
print(f"  noiseFive*: seq[float] = @[{', '.join(repr(float(v)) for v in five[10])}]  ## row 10 of its first five parts")
