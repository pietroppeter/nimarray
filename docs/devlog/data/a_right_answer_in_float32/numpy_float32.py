# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""How far NumPy's own float32 functions are from the right answer (its float64 ones), on one float32 in every 1,021 and
many pairs: a line `function | worst | where | mean | odd answers that differ` for each. Prints numpy.txt.

    uv run numpy_float32.py > numpy.txt
"""
import numpy as np

np.seterr(all="ignore")
x = np.arange(0, 2**32, 1021, dtype=np.uint64).astype(np.uint32).view(np.float32)
x = np.concatenate([x] + [np.arange(p - 20000, p + 20000).astype(np.uint32).view(np.float32) * s
                          for p in (0x3e800000, 0x3f000000, 0x3f3504f3, 0x3f490fdb, 0x3f800000, 0x3fc90fdb, 0x40490fdb, 0x42b17218) for s in (1, -1)])
r = np.random.default_rng(1)
n = 2_000_000
near = lambda: (r.uniform(-1, 1, n) * 2.0 ** r.integers(-4, 5, n)).astype(np.float32)
a, b = np.concatenate([near(), x[:n]]), np.concatenate([near(), r.permutation(x)[:n]])


def judge(name, got, want, *at):
    tiny = np.zeros(len(got), bool)
    for v in (*at, want):
        tiny |= (np.abs(v) < 2.0**-126) & (v != 0)
    w32 = want.astype(np.float32)
    odd = ~np.isfinite(w32) | ~np.isfinite(got)
    wrong = odd & ~tiny & ~((got == w32) | (np.isnan(got) & np.isnan(w32)))
    use = ~odd & ~tiny
    unit = 2.0 ** (np.floor(np.log2(np.maximum(np.abs(want[use]), 2.0**-126))) - 23)
    away = np.abs(got[use].astype(np.float64) - want[use]) / unit
    k = int(away.argmax())
    print(f"{name} | {away.max():.2f} | {' '.join(str(v[use][k]) for v in at)} | {away.mean():.3f} | {int(wrong.sum())}")


for f in "sqrt exp log sin cos tan arcsin arccos arctan sinh cosh tanh arcsinh arccosh arctanh expm1 log1p log2 log10 reciprocal".split():
    judge(f, getattr(np, f)(x), getattr(np, f)(x.astype(np.float64)), x)
for f in "add subtract multiply divide power arctan2 hypot logaddexp remainder floor_divide".split():
    judge(f, getattr(np, f)(a, b), getattr(np, f)(a.astype(np.float64), b.astype(np.float64)), a, b)
print("floor_divide of -48493.73046875 by 0.0062607815489172935:", np.floor_divide(np.float32(-48493.73046875), np.float32(0.0062607815489172935)),
      np.floor_divide(-48493.73046875, 0.0062607815489172935))
