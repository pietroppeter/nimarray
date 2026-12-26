"""How far the transforms are from the exact ones: NumPy's, and nimarray's in C and on JavaScript. Writes accuracy.json.

    uv run --no-project --with numpy==2.5.5 python docs/devlog/data/fourier_transforms/accuracy.py

The exact answer is the definition, summed in numbers of 80 bits (`longdouble` on an Intel processor), which are 2,000 times finer. A
distance is the largest one of the answer, in epsilons of the answer's largest number: what the referee's `signal` counts."""
import json
import pathlib
import subprocess

import numpy as np

here = pathlib.Path(__file__).resolve().parent
root = here.parents[3]
assert np.finfo(np.longdouble).eps < 1e-18, "this machine has no longer floats"
PI = np.longdouble("3.14159265358979323846264338327950288")
LENGTHS = list(range(1, 257)) + [499, 512, 1000, 1009, 1024]


def exact(re, im):
    n = len(re)
    turns = 2 * PI * np.arange(n, dtype=np.longdouble) / n
    c, s = np.cos(turns), np.sin(turns)
    k = np.outer(np.arange(n), np.arange(n)) % n
    c, s = c[k], s[k]
    re, im = re.astype(np.longdouble), im.astype(np.longdouble)
    return c @ re + s @ im, c @ im - s @ re


def distance(got, want_re, want_im):
    far = np.sqrt((got.real - want_re) ** 2 + (got.imag - want_im) ** 2).max()
    return float(far / np.sqrt(want_re**2 + want_im**2).max() / np.finfo(float).eps)


def answers(command):
    out = subprocess.run(command, cwd=root, check=True, capture_output=True, text=True).stdout
    return {int(line.split()[0]): np.array(line.split()[1:], dtype=float) for line in out.splitlines()}


build = root / "build" / "fourier"
build.mkdir(parents=True, exist_ok=True)
source = str(here / "accuracy.nim")
subprocess.run(["nim", "c", "-d:release", "--hints:off", "--warnings:off", f"-o:{build}/accuracy", source], cwd=root, check=True)
subprocess.run(["nim", "js", "-d:release", "-d:nodejs", "--hints:off", "--warnings:off", f"-o:{build}/accuracy.js", source], cwd=root, check=True)
ours = {"c": answers([str(build / "accuracy")]), "js": answers(["node", str(build / "accuracy.js")])}
r = np.random.RandomState(2)
rows = []
for n in LENGTHS:
    re, im = r.uniform(-1, 1, n), r.uniform(-1, 1, n)
    fr, fi = exact(re, im)
    hr, hi = exact(re, 0 * im)
    h = n // 2 + 1
    row = {"n": n, "numpy": distance(np.fft.fft(re + 1j * im), fr, fi), "numpy_real": distance(np.fft.rfft(re), hr[:h], hi[:h])}
    for name, found in ours.items():
        z = found[n][0::2] + 1j * found[n][1::2]
        row[name] = distance(z[:n], fr, fi)
        row[name + "_real"] = distance(z[n:], hr[:h], hi[:h])
    rows.append(row)
json.dump({"about": "How far a transform is from the exact one, in epsilons of its largest number: written by accuracy.py", "numpy": np.__version__,
           "rows": rows}, open(here / "accuracy.json", "w"), indent=0)
for key in ["numpy", "c", "js", "numpy_real", "c_real", "js_real"]:
    v = [row[key] for row in rows]
    print(f"{key:11} largest {max(v):.2f} at n = {rows[int(np.argmax(v))]['n']}, middle {np.median(v):.2f}")
