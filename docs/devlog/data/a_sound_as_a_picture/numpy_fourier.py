# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5"]
# ///
# The same timings in NumPy: its own transform, and the loop of sound.nim typed in NumPy.
# Nanoseconds for one number of one signal, the fastest of five rounds of at least 20 ms.
import json, time
import numpy as np

def together(x):
    z = x[:, None, :]
    while z.shape[2] > 1:
        found, half = z.shape[1], z.shape[2] // 2
        even = z[:, :, :half]
        odd = z[:, :, half:] * np.exp(-1j * np.pi * np.arange(found) / found)[:, None]
        z = np.concatenate([even + odd, even - odd], axis=1)
    return z[:, :, 0]

def fastest(work, points):
    best = 1e30
    for _ in range(5):
        reps, start, took = 0, time.perf_counter_ns(), 0
        while took < 20_000_000:
            work()
            reps += 1
            took = time.perf_counter_ns() - start
        best = min(best, took / reps)
    return round(best / points, 1)

sizes = []
for signals, n in [(1, 512), (125, 128), (125, 512), (125, 2048)]:
    x = np.random.RandomState(1).uniform(-1, 1, (signals, n))
    assert np.allclose(together(x), np.fft.fft(x), atol=1e-11)
    sizes.append({"signals": signals, "n": n, "together": fastest(lambda: together(x), signals * n),
                  "own": fastest(lambda: np.fft.fft(x.astype(complex)), signals * n)})
print(json.dumps({"target": "NumPy " + np.__version__, "sizes": sizes}))
