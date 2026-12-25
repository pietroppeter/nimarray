# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy"]
# ///
# Asks NumPy for a Fourier transform and SciPy for a spectrogram of the tune, and writes both in
# numpy_cases.nim, which check.nim compares with sound.nim.
#   uv run numpy_cases.py
import numpy as np, scipy
from scipy.signal import stft

RATE, LOUDEST = 8000, 12000
MELODY, DRONE = [523, 659, 784, 1047, 1319, 1047, 784, 659], [262, 392]

def triangle(n, hertz):
    x = 4 * (n * hertz % RATE)
    v = x - 4 * RATE if x >= 3 * RATE else 2 * RATE - x if x >= RATE else x
    return int(LOUDEST * v / RATE)          # Nim's div cuts towards zero, as int() does

def note(n, notes, length):
    m = n % length
    return int(triangle(n, notes[n // length]) * (100 - 80 * m // length) / 100)

tune = np.array([note(n, MELODY, RATE // 4) + note(n, DRONE, RATE) for n in range(2 * RATE)]) / 32768
signal = np.array([3, -1, 4, 1, -5, 9, 2, -6, 5, 3, -5, 8, 9, 7, -9, 3])
fft = np.fft.fft(signal)

def seq(name, values, about):
    items = ", ".join(repr(float(v)) for v in values)
    return f"  {name}*: seq[float] = @[{items}]   ## {about}\n"

out = f"## Written by numpy_cases.py: what NumPy {np.__version__} and SciPy {scipy.__version__} answer. Do not edit.\n"
out += "let\n  signal*: seq[int] = @[" + ", ".join(map(str, signal)) + "]\n"
out += seq("fftRe", fft.real, "`np.fft.fft(signal)`, the real parts")
out += seq("fftIm", fft.imag, "and the imaginary parts")
for n in (128, 512, 2048):
    z = 2 * np.abs(stft(tune, RATE, window="hann", nperseg=n, noverlap=n - 128, boundary=None, padded=False)[2]).T
    out += f"  shape{n}*: seq[int] = @[{z.shape[0]}, {z.shape[1]}]\n"
    out += seq(f"overPitches{n}", z.max(axis=1)[::8], f"`scipy.signal.stft`, pieces of {n}: the strongest of every eighth piece")
    out += seq(f"overTime{n}", z.sum(axis=0)[:: max(1, n // 32)], "and the sum over time of some of the pitches")
open("numpy_cases.nim", "w").write(out)
