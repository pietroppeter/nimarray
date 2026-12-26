# /// script
# dependencies = ["numpy", "pillow"]
# ///
"""Reads the pressure of two snowflakes off figure 1 of Crum, Pumphrey, Roy and Prosperetti (1999), and writes it as flakes.nim.
The figure is not kept here. Take it out of the paper, then run this on it:
    pdfimages -f 2 -l 2 -png 1999-crum.pdf figure
    uv run read_trace.py figure-000.png
The line is followed from left to right: of all the paths, the one that stays on ink, avoids the lines of the grid and jumps least."""
import sys
import numpy as np
from PIL import Image

ink = np.array(Image.open(sys.argv[1]).convert("L")) < 128
LEFT, RIGHT = 79, 781                 # columns between the first and the last line of the grid: 100 millionths of a second
PER_PASCAL = 35.3                     # rows
ROWS = [1, 2, 36, 37, 72, 107, 108, 141, 142, 143, 144, 178, 179, 213, 214, 248, 249, 283, 284, 319, 320, 354, 355, 389, 390, 425,
        459, 460, 461, 462, 495, 496, 531, 566, 567, 601]
COLUMNS = [147, 148, 218, 219, 288, 289, 359, 360, 428, 429, 430, 431, 500, 501, 570, 571, 641, 642, 711]


def follow(top, bottom, zero):
    part = ink[top:bottom, LEFT:RIGHT]
    high, wide = part.shape
    grid = np.zeros_like(part)
    for r in ROWS:
        for near in (r - 1, r, r + 1):
            if top <= near < bottom: grid[near - top] = True
    for c in COLUMNS: grid[:, max(c - LEFT - 1, 0):c - LEFT + 2] = True
    cost = np.where(part & ~grid, 0.0, np.where(part, 0.75, 1.3))
    total = cost[:, 0] + abs(np.arange(high) + top - zero) * 0.05
    came = []
    for x in range(1, wide):
        best, jump = np.full(high, 1e9), np.zeros(high, int)
        for m in range(-16, 17):
            moved = np.full(high, 1e9)
            if m > 0: moved[m:] = total[:-m]
            elif m < 0: moved[:m] = total[-m:]
            else: moved[:] = total
            moved += abs(m) * 0.045
            better = moved < best
            best[better], jump[better] = moved[better], m
        total = best + cost[:, x]
        came.append(jump)
    y = np.zeros(wide, int)
    y[-1] = total.argmin()
    for x in range(wide - 1, 0, -1): y[x - 1] = y[x] - came[x - 1][y[x]]
    return (zero - top - y) / PER_PASCAL


out = ["## The pressure of two snowflakes that fell on water in Mississippi in 1987, in hundredths of a pascal, 320 numbers for 100 millionths of a second:",
       "## read by read_trace.py off figure 1 of Crum, Pumphrey, Roy and Prosperetti (1999).", "", "const flakes*: array[2, array[320, int]] = ["]
for top, bottom, zero in ((3, 283, 142.5), (321, 600, 460.5)):
    y = follow(top, bottom, zero)
    y = np.interp((np.arange(320) + 0.5) / 320 * len(y), np.arange(len(y)) + 0.5, y)
    numbers = [str(round(100 * v)) for v in y]
    out.append("  [" + ",\n   ".join(", ".join(numbers[i:i + 32]) for i in range(0, 320, 32)) + "],")
open("flakes.nim", "w").write("\n".join(out) + "\n]\n")
