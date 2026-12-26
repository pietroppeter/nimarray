"""NumPy's side of speed.nim: the same calls under the same names. Run by measure.sh with NumPy at the pin."""
import time

import numpy as np

r = np.random.RandomState(1)


def table(rows, cols):
    return r.uniform(-1, 1, (rows, cols))


def clock(name, numbers, call):
    call()
    best, rounds, begun = 1e300, 0, time.perf_counter()
    calls = max(1, 20000 // numbers)
    while rounds < 5 or time.perf_counter() - begun < 0.08:
        start = time.perf_counter()
        for _ in range(calls):
            call()
        best = min(best, (time.perf_counter() - start) * 1e9 / calls / numbers)
        rounds += 1
    print(name, best)


f = np.fft
for n in [8, 64, 100, 1000, 1009, 1024, 1536, 16384, 100000, 1048576]:
    x = r.uniform(-1, 1, n)
    z = x + 1j * r.uniform(-1, 1, n)
    clock(f"one-fft-{n}", n, lambda: f.fft(z))
    clock(f"one-rfft-{n}", n, lambda: f.rfft(x))
sound = table(125, 512)
clock("many-rfft-125x512", 64000, lambda: f.rfft(sound))
z = table(125, 512) + 1j * table(125, 512)
clock("many-fft-125x512", 64000, lambda: f.fft(z))
clock("many-ifft-125x512", 64000, lambda: f.ifft(z))
clock("many-fft-125x512-axis0", 64000, lambda: f.fft(z, axis=0))
half = f.rfft(sound)
clock("many-irfft-125x512", 64000, lambda: f.irfft(half))
w = table(100, 499) + 1j * table(100, 499)
clock("many-fft-100x499", 49900, lambda: f.fft(w))
picture = table(512, 512)
clock("picture-rfftn-512x512", 262144, lambda: f.rfftn(picture))
flat = table(512, 512) + 1j * table(512, 512)
clock("picture-fftn-512x512", 262144, lambda: f.fftn(flat))
