# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
# The same picture in NumPy, four ways, on the points of `window` in mandelbrot.nim: the
# operations of nimarray's `turns` on two real arrays, the same with one complex array, the
# mask of NumPy's own quickstart (a point that left is written over with 2), and only the
# living points (Dan Goodman's idea, as in Rougier's book). Every way is checked against the
# first before it is timed. Prints one line of JSON, nanoseconds per point: the fastest of
# five rounds of at least 20 ms. Run by measure.sh with uv.
import json, time
import numpy as np

LIMIT = 50

def window(rows, columns, x=-0.6, y=0.0, width=3.2):
    half = width / 2.0
    tall = width / (columns - 1) * (rows - 1) / 2.0
    return np.linspace(x - half, x + half, columns), np.linspace(y + tall, y - tall, rows)[:, None]

def two_reals(cr, ci, limit):
    zr = zi = 0.0
    count = 0
    for turn in range(limit):
        zr, zi = zr * zr - zi * zi + cr, 2.0 * zr * zi + ci
        count = count + (zr * zr + zi * zi <= 4.0)
    return count

def one_complex(cr, ci, limit):
    c = cr + 1j * ci
    z = np.zeros_like(c)
    count = np.zeros(c.shape, dtype=np.int64)
    for turn in range(limit):
        z = z * z + c
        count += np.abs(z) <= 2.0
    return count

def quickstart(cr, ci, limit):
    c = cr + 1j * ci
    z = np.zeros_like(c)
    count = np.full(c.shape, limit)
    for turn in range(limit):
        z = z * z + c
        gone = np.abs(z) > 2.0
        now = gone & (count == limit)
        count[now] = turn
        z[gone] = 2.0
    return count

def living(cr, ci, limit):
    c = (cr + 1j * ci).ravel()
    count = np.full(c.size, limit)
    place = np.arange(c.size)
    z = np.zeros_like(c)
    for turn in range(limit):
        if not z.size: break
        z = z * z + c
        near = np.abs(z) <= 2.0
        count[place[~near]] = turn
        z, c, place = z[near], c[near], place[near]
    return count.reshape(ci.size, cr.size)

np.seterr(all="ignore")
pictures = []
for rows, columns in [(9, 12), (90, 120), (300, 400), (384, 512), (750, 1000)]:
    cr, ci = window(rows, columns)
    points = rows * columns
    row = {"rows": rows, "columns": columns}
    first = two_reals(cr, ci, LIMIT)
    for way in (two_reals, one_complex, quickstart, living):
        # abs of a complex number may round: a point or two on the edge may differ by a turn
        row[way.__name__ + "_differ"] = int((way(cr, ci, LIMIT) != first).sum())
        fastest, batch = 1e30, max(1, 10_000 // points)
        for _ in range(5):
            reps, start, elapsed = 0, time.perf_counter_ns(), 0
            while elapsed < 20_000_000:
                for _ in range(batch):
                    way(cr, ci, LIMIT)
                reps += batch
                elapsed = time.perf_counter_ns() - start
            fastest = min(fastest, elapsed / reps)
        row[way.__name__] = round(fastest / points, 2)
    row["total"] = int(first.sum())
    pictures.append(row)
print(json.dumps({"target": "NumPy " + np.__version__, "limit": LIMIT, "pictures": pictures}))
