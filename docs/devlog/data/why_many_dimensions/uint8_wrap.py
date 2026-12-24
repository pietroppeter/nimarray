# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""Asks NumPy what the three numbers of the ladybird's red add up to when they are kept as
a picture keeps them, in one byte each (uint8), and writes uint8_wrap.txt beside this file.

    uv run docs/devlog/data/why_many_dimensions/uint8_wrap.py
"""
import pathlib

import numpy as np

pixel = np.array([215, 40, 35], dtype=np.uint8)
lines = [
    f"pixel.dtype | {pixel.dtype}",
    f"pixel[0] + pixel[1] + pixel[2] | {pixel[0] + pixel[1] + pixel[2]}",
    f"(pixel[0] + pixel[1] + pixel[2]) // 3 | {(pixel[0] + pixel[1] + pixel[2]) // 3}",
    f"pixel.sum() | {pixel.sum()}",
    f"pixel.sum().dtype | {pixel.sum().dtype}",
    f"pixel.sum() // 3 | {pixel.sum() // 3}",
    f"pixel.mean() | {pixel.mean()}",
]
pathlib.Path(__file__).with_name("uint8_wrap.txt").write_text("\n".join(lines) + "\n")
print("\n".join(lines))
