# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5", "mpmath"]
# ///
"""The short polynomials of careful.wgsl: for each, the coefficients whose worst relative error over a small range is about
the least there is. Prints them, lowest power first, with that error in units in the last place of a float32.

    uv run fit.py
"""
import mpmath as mp
import numpy as np

mp.mp.dps = 40


def fit(name, f, lo, hi, degree, weight=lambda x: 1.0, digits=9):
    """Least squares on Chebyshev's points, then weighted again where the error is largest (Lawson's way to the minimax)."""
    n = 400
    x = (lo + hi) / 2 + (hi - lo) / 2 * np.cos(np.pi * (np.arange(n) + 0.5) / n)
    y = np.array([float(f(mp.mpf(float(v)))) for v in x])
    w0 = np.array([float(weight(mp.mpf(float(v)))) for v in x])      # what an error there does to the answer, relatively
    w = np.ones(n)
    for _ in range(60):
        s = np.sqrt(w) * w0
        t = x / max(abs(lo), abs(hi))
        c = np.linalg.lstsq(np.vander(t, degree + 1, increasing=True) * s[:, None], y * s, rcond=None)[0]
        e = np.abs((np.polyval(c[::-1], t) - y) * w0)
        w = w * e
        w /= w.sum()
    c = c / max(abs(lo), abs(hi)) ** np.arange(degree + 1)
    print(f"{name}: {e.max() * 2**24:.3f} ulp :", " ".join(f"{v:.{digits}g}" for v in c))


ln2 = mp.log(2)
half = float(ln2 / 2) * 1.001
small = lambda f, x: f(x if abs(x) > 1e-12 else mp.mpf(1e-12))
# exp(r) = 1 + r + r r p(r)
fit("exp", lambda r: small(lambda r: (mp.exp(r) - 1 - r) / r**2, r), -half, half, 4, lambda r: r * r)
fit("expm1", lambda r: small(lambda r: (mp.expm1(r) - r) / r**2, r), -half, half, 5, lambda r: r)
# 2^t, for a power
fit("exp2", lambda t: small(lambda t: (mp.mpf(2) ** t - 1) / t, t), -0.5, 0.5, 6, lambda t: t)
# log(1 + f), with s = f / (2 + f) and z = s s: 2 s + s z q(z)
top = float(((mp.sqrt(2) - 1) / (mp.sqrt(2) + 1)) ** 2) * 1.01
fit("log", lambda z: small(lambda z: (2 * mp.atanh(mp.sqrt(z)) / mp.sqrt(z) - 2) / z, z), 0, top, 3, lambda z: z / 2)
q = float(mp.pi / 4) ** 2 * 1.001
fit("sin", lambda z: small(lambda z: (mp.sin(mp.sqrt(z)) / mp.sqrt(z) - 1) / z, z), 0, q, 3, lambda z: z)
fit("cos", lambda z: small(lambda z: (mp.cos(mp.sqrt(z)) - 1 + z / 2) / z**2, z), 0, q, 3, lambda z: z * z)
fit("asin", lambda z: small(lambda z: (mp.asin(mp.sqrt(z)) / mp.sqrt(z) - 1) / z, z), 0, 0.2501, 5, lambda z: z)
fit("atan", lambda z: small(lambda z: (mp.atan(mp.sqrt(z)) / mp.sqrt(z) - 1) / z, z), 0, float(mp.tan(mp.pi / 8) ** 2) * 1.001, 4, lambda z: z)
fit("sinh", lambda z: small(lambda z: (mp.sinh(mp.sqrt(z)) / mp.sqrt(z) - 1) / z, z), 0, 1.0, 3, lambda z: z)
fit("tanh", lambda z: small(lambda z: (mp.tanh(mp.sqrt(z)) / mp.sqrt(z) - 1) / z, z), 0, 0.3026, 5, lambda z: z)
fit("asinh", lambda z: small(lambda z: (mp.asinh(mp.sqrt(z)) / mp.sqrt(z) - 1) / z, z), 0, 0.2501, 6, lambda z: z)
fit("atanh", lambda z: small(lambda z: (mp.atanh(mp.sqrt(z)) / mp.sqrt(z) - 1) / z, z), 0, 0.2501, 7, lambda z: z)
# log2(1 + f) / f, in whole numbers, for a power: it needs 32 bits
fit("log2", lambda f: small(lambda f: mp.log(1 + f) / ln2 / f, f), float(mp.sqrt(0.5) - 1), float(mp.sqrt(2) - 1), 15, digits=13)
print("2/pi:", " ".join(f"0x{int(mp.floor(mp.ldexp(2 / mp.pi, 32 * (k + 1)))) & 0xffffffff:08x}u" for k in range(8)) if mp.mp.__setattr__("dps", 120) is None else "")
