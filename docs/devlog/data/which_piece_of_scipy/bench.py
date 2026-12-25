# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1"]
# ///
"""The lines of bench.nim, asked of SciPy. measure.sh runs it."""
import time

import numpy as np
from scipy import special
from scipy.integrate import solve_ivp
from scipy.optimize.elementwise import find_root


def best(name, f):
    least, runs, began = float("inf"), 0, time.perf_counter()
    while runs < 3 or time.perf_counter() - began < 0.6:
        t = time.perf_counter()
        f()
        least = min(least, time.perf_counter() - t)
        runs += 1
    print(f"{name} | {least * 1000:.4f}")


def three_bodies(t, y):
    place, speed = y[:6].reshape(3, 2), y[6:]
    apart = place[None, :, :] - place[:, None, :]
    r2 = (apart * apart).sum(axis=2) + np.eye(3)
    pull = (apart / (r2 * np.sqrt(r2))[:, :, None]).sum(axis=1)
    return np.concat([speed, pull.reshape(6)])


def swings(t, y):
    n = len(y) // 2
    return np.concat([y[n:], -np.sin(y[:n])])


eight = np.array([0.97000436, -0.24308753, -0.97000436, 0.24308753, 0.0, 0.0,
                  0.466203685, 0.43236573, 0.466203685, 0.43236573, -0.93240737, -0.86473146])
for n in (1, 100, 100_000):
    M = np.linspace(0.05, 3.1, n)
    best(f"roots {n}", lambda: find_root(lambda E, M, e: E - e * np.sin(E) - M, (0.0, np.pi), args=(M, 0.5)))
best("orbit 12", lambda: solve_ivp(three_bodies, (0.0, 6.32591398), eight, rtol=1e-9, atol=1e-12))
many = np.concat([np.linspace(0.1, 3.0, 50_000), np.zeros(50_000)])
best("orbit 100000", lambda: solve_ivp(swings, (0.0, 5.0), many))
for n in (100, 100_000):
    x = np.linspace(0.01, 45.0, n)
    best(f"gamma {n}", lambda: special.gammainc(4.0, x))
