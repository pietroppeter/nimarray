# /// script
# requires-python = ">=3.12"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1"]
# ///
"""The same orbit, found another way: SciPy's least squares over the astronomers' six elements, and Kepler's equation one night at a
time. Reads the table of sightings.nim and writes expected.nim, which check.nim compares orbit.nim with.

    uv run docs/devlog/data/a_planet_lost_and_found/oracle.py
"""
import re
from math import asin, atan2, cos, degrees, hypot, pi, radians, sin, sqrt
from pathlib import Path

import numpy as np
from scipy.optimize import brentq, least_squares

here = Path(__file__).parent
text = (here / "sightings.nim").read_text()
nights = [int(n) for n in re.search(r"nights\* = \[(.*?)\]", text)[1].split(",")]
rows = [[float(x) for x in r.split(",")] for r in re.findall(r"^    \[(.*?)\]", text, re.M)]
assert len(rows) == len(nights) == 19

K, LIGHT, TILT, DRIFT = 0.01720209895, 0.0057755183, radians(23.47), 50.24 / 3600 / 365.25
whole = lambda d, m, s: d + m / 60 + s / 3600


def ecliptic(right, up):
    a, d = radians(right), radians(up)
    long = atan2(cos(d) * sin(a) * cos(TILT) + sin(d) * sin(TILT), cos(d) * cos(a))
    return degrees(long), degrees(asin(sin(d) * cos(TILT) - cos(d) * sin(a) * sin(TILT)))


def sighting(day, right, up, sun, far):
    long, lat = ecliptic(right, up)
    still = (day - 21) * DRIFT
    s = radians(sun - still)
    earth = np.array([-far * cos(s), -far * sin(s), 0.0])
    return day, long - still, lat, earth, K * np.array([sin(s), -cos(s), 0.0])


def place(orbit, day):
    a, e, lean, knot, near, mean = orbit
    anomaly = mean + K / a**1.5 * (day - 21)
    E = brentq(lambda E: E - e * sin(E) - anomaly, anomaly - 1, anomaly + 1, xtol=1e-15)
    x, y = a * (cos(E) - e), a * sqrt(1 - e * e) * sin(E)
    u, r = atan2(y, x) + near, hypot(x, y)
    return r * np.array([cos(knot) * cos(u) - sin(knot) * sin(u) * cos(lean), sin(knot) * cos(u) + cos(knot) * sin(u) * cos(lean), sin(u) * sin(lean)])


def seen(orbit, s):
    day, _, _, earth, speed = s
    late = 0.0
    for _ in range(4):
        line = place(orbit, day - late) - earth + late * speed
        late = LIGHT * np.linalg.norm(line)
    return degrees(atan2(line[1], line[0])), degrees(asin(line[2] / np.linalg.norm(line)))


def misses(orbit, sky):
    out = [], []
    for s in sky:
        long, lat = seen(orbit, s)
        out[0].append(3600 * ((s[1] - long + 180) % 360 - 180) * cos(radians(s[2])))
        out[1].append(3600 * (s[2] - lat))
    return np.array(out[0] + out[1])


sky = [sighting(n + whole(*r[0:3]) / 24, whole(*r[3:6]), whole(*r[6:9]), whole(*r[9:12]), 10 ** r[12]) for n, r in zip(nights, rows)]
best = min((least_squares(misses, [2.7, 0.1, 0.2, radians(80), near, mean], args=(sky,), x_scale="jac", jac="3-point",
                          bounds=([2, 0, 0, 0, -4, -4], [4, 0.9, 1, 3, 7, 7]), xtol=1e-15, ftol=1e-15, gtol=1e-12)
            for near in (0.5, 2.5) for mean in (-1.0, 0.5)), key=lambda f: f.cost)
a, e, lean, knot, near, _ = best.x

day = 341 + whole(18, 48, 10.3) / 24 + 2.63 / 360
t = (day - 13.36 / 360 + 2378861.0 - 2451545.0) / 36525
m = radians(357.52911 + 35999.05029 * t)
c = (1.914602 - 0.004817 * t) * sin(m) + 0.019993 * sin(2 * m) + 0.000289 * sin(3 * m)
o = 0.016708634 - 0.000042037 * t
far = (1 - o * o) / (1 + o * cos(m + radians(c)))
there = sighting(day, whole(178, 33, 30.65), whole(11, 41.5, 0), 280.46646 + 36000.76983 * t + c, far)
long, lat = seen(best.x, there)

listed = lambda v: ", ".join(repr(float(x)) for x in v)
(here / "expected.nim").write_text(f"""## The best orbit as SciPy finds it, with other formulas. Written by oracle.py; check.nim compares.
const
  theirElements* = [{listed([a, e, degrees(lean), degrees(knot) % 360, degrees(knot + near + pi) % 360])}]
  theirMisses* = [{listed(misses(best.x, sky))}]
  theirDecember* = [{listed([long % 360, lat])}]       ## longitude and latitude, 7 December 1801
  foundThere* = [{listed([there[1] % 360, there[2]])}]
""")
print((here / "expected.nim").read_text())
