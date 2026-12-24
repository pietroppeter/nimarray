# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""What bench.nim times, in NumPy: prints the same line of JSON. Run by measure.sh with uv."""
import json, time
import numpy as np

np.seterr(all="ignore")


def ns(points, f):
    fastest, batch = 1e30, max(1, 10_000 // points)
    for _ in range(5):
        reps, elapsed, start = 0, 0, time.perf_counter_ns()
        while elapsed < 20_000_000:
            for _ in range(batch):
                f()
            reps += batch
            elapsed = time.perf_counter_ns() - start
        fastest = min(fastest, elapsed / reps)
    return round(fastest / points, 2)


def plane(rows, columns):
    x, tall = np.linspace(-2.2, 1.0, columns), 3.2 / (columns - 1) * (rows - 1) / 2
    return x, np.linspace(tall, -tall, rows)[:, None]


def two_reals(cr, ci):
    zr = zi = 0.0
    count = 0
    for _ in range(50):
        zr, zi = zr * zr - zi * zi + cr, 2.0 * zr * zi + ci
        count = count + (zr * zr + zi * zi <= 4.0)
    return count


def one_complex(c):
    z, count = np.zeros_like(c), np.zeros(c.shape, dtype=np.int64)
    for _ in range(50):
        z = z * z + c
        count += np.abs(z) <= 2.0
    return count


def living(whole):
    c = whole.ravel()
    count, place, z = np.full(c.size, 50), np.arange(c.size), np.zeros_like(c)
    for turn in range(50):
        if not z.size:
            break
        z = z * z + c
        near = np.abs(z) <= 2.0
        count[place[~near]] = turn
        z, c, place = z[near], c[near], place[near]
    return count.reshape(whole.shape)


pictures = []
for rows, columns in [(90, 120), (300, 400)]:
    x, y = plane(rows, columns)
    c, n = x + 1j * y, rows * columns
    pictures.append({"rows": rows, "columns": columns, "differ": int((one_complex(c) != two_reals(x, y)).sum()),
                     "two_reals": ns(n, lambda: two_reals(x, y)), "one_complex": ns(n, lambda: one_complex(c)),
                     "living": ns(n, lambda: living(c))})
x, y = plane(300, 400)
z = x + 1j * y + 0.1
r = z.real + 3.0
ops = {"real add": lambda: r + r, "add": lambda: z + z, "real multiply": lambda: r * r, "multiply": lambda: z * z,
       "divide": lambda: z / z, "abs": lambda: np.abs(z), "real exp": lambda: np.exp(r), "exp": lambda: np.exp(z),
       "sqrt": lambda: np.sqrt(z), "real sum": lambda: r.sum(), "sum": lambda: z.sum()}
print(json.dumps({"target": "NumPy " + np.__version__, "pictures": pictures, "operations": {k: ns(z.size, f) for k, f in ops.items()}}))
