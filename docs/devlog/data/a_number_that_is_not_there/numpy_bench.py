# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
# The sums and the additions of bench.nim in NumPy, with nansum and numpy.ma. Prints one line
# of JSON, nanoseconds an item. Run by measure.sh with uv.
import json, time
import numpy as np

def ns(n, f):
    batch, fastest = max(1, 10_000 // n), 1e30
    for _ in range(7):
        reps, start = 0, time.perf_counter_ns()
        while (elapsed := time.perf_counter_ns() - start) < 20_000_000:
            for _ in range(batch): f()
            reps += batch
        fastest = min(fastest, elapsed / reps)
    return round(fastest / n, 3)

rng = np.random.default_rng(7)
out = []
for n in [10, 1000, 100_000, 1_000_000]:
    x = rng.integers(0, 41, n).astype(float)
    gone = rng.random(n) < 0.1
    flagged, holed = np.where(gone, -9999.0, x), np.where(gone, np.nan, x)
    m = np.ma.array(x, mask=gone)
    right = x[~gone].sum()
    assert np.nansum(holed) == right and m.sum() == right and np.where(flagged == -9999, 0, flagged).sum() == right
    out.append({"n": n, "all": ns(n, lambda: x.sum()), "sentinel": ns(n, lambda: np.where(flagged == -9999, 0, flagged).sum()),
                "nan": ns(n, lambda: np.nansum(holed)), "nan_where": ns(n, lambda: np.where(np.isnan(holed), 0, holed).sum()),
                "mask": ns(n, lambda: m.sum()), "add": ns(n, lambda: x + x), "add_nan": ns(n, lambda: holed + holed),
                "add_mask": ns(n, lambda: m + m)})
print(json.dumps(out))
