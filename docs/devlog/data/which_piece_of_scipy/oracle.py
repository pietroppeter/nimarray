# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5", "scipy==1.18.1"]
# ///
"""Asks SciPy the questions of check.nim and writes its answers to expected.nim, in the referee's format.

    uv run docs/devlog/data/which_piece_of_scipy/oracle.py
"""
import pathlib
import sys

import numpy as np
import scipy
from scipy import special, stats
from scipy.integrate import solve_ivp
from scipy.optimize.elementwise import find_root

here = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(here.parents[3] / "tools"))
from reference import array_text  # noqa: E402

cases = []


def case(name, out, **given):
    cases.append(f"case {name}\ntol 0")
    cases.extend(f"in {k} {array_text(v)}" for k, v in given.items())
    cases.append(f"out {array_text(out)}")


def roots(name, res):
    for what in ("success", "status", "x", "f_x", "nfev", "nit"):
        case(f"{name}/{what}", getattr(res, what))
    case(f"{name}/left", res.bracket[0])
    case(f"{name}/right", res.bracket[1])
    case(f"{name}/f_left", res.f_bracket[0])
    case(f"{name}/f_right", res.f_bracket[1])


# ---- 1. find_root. A cubic, only with + - *, so the bits should be the same; two of its problems have no answer.
c = np.array([[3.0, 4.0, 5.0], [-0.5, 100.0, np.nan]])
roots("cubic", find_root(lambda x, c: x * x * x - 2 * x - c, (0.0, np.array([[3.0], [4.0]])), args=(c,)))
# Kepler's equation: 40 times of the year by 5 shapes of the orbit
M = np.linspace(0.05, 3.1, 40)[:, None]
e = np.array([0.0167, 0.2056, 0.5, 0.9, 0.967])
roots("kepler", find_root(lambda E, M, e: E - e * np.sin(E) - M, (0.0, np.pi), args=(M, e)))


# ---- 2. solve_ivp. Three bodies that chase each other along an eight, and foxes and rabbits.
def three_bodies(t, y):
    place, speed = y[:6].reshape(3, 2), y[6:]
    apart = place[None, :, :] - place[:, None, :]
    r2 = (apart * apart).sum(axis=2) + np.eye(3)
    pull = (apart / (r2 * np.sqrt(r2))[:, :, None]).sum(axis=1)
    return np.concat([speed, pull.reshape(6)])


def foxes(t, y):
    return np.array([1.5 * y[0] - y[0] * y[1], y[0] * y[1] - 3.0 * y[1]])


eight = np.array([0.97000436, -0.24308753, -0.97000436, 0.24308753, 0.0, 0.0,
                  0.466203685, 0.43236573, 0.466203685, 0.43236573, -0.93240737, -0.86473146])
for name, f, y0, end, rtol, atol in (("eight", three_bodies, eight, 6.32591398, 1e-3, 1e-6),
                                     ("eight-close", three_bodies, eight, 6.32591398, 1e-9, 1e-12),
                                     ("foxes", foxes, np.array([10.0, 5.0]), 15.0, 1e-6, 1e-9)):
    r = solve_ivp(f, (0.0, end), y0, rtol=rtol, atol=atol)
    case(f"{name}/t", r.t)
    case(f"{name}/y", r.y)
    case(f"{name}/nfev", np.array(r.nfev))
at = np.linspace(0.0, 15.0, 50)
case("foxes-at/y", solve_ivp(foxes, (0.0, 15.0), np.array([10.0, 5.0]), t_eval=at, rtol=1e-6, atol=1e-9).y, at=at)

# ---- 3. stats.gamma and what is under it
a = np.array([1.1, 1.5, 2.0, 2.5, 4.0, 7.3, 12.9, 13.0, 20.0])[:, None]
x = np.concat([[0.01, 0.1, 0.5, 1.0], np.linspace(1.2, 45.0, 41)])
q = np.array([0.001, 0.05, 0.25, 0.5, 0.75, 0.95, 0.999])
grid = np.array([0.1, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 5.7, 12.99, 13.0, 50.0, 999.0])
case("gammaln", special.gammaln(grid), x=grid)
case("pdf", stats.gamma.pdf(x, a), x=x, a=a)
case("cdf", stats.gamma.cdf(x, a), x=x, a=a)
case("ppf", stats.gamma.ppf(q, a), q=q, a=a)

module = "\n".join([
    "## SciPy's answers for check.nim: written by oracle.py, do not edit. The referee's format (tools/referee.nim).",
    f'const scipyVersion* = "{scipy.__version__}"',
    'const expectedCases* = """', "nimarray-reference 1", f"numpy {np.__version__}", "function pieces",
    *cases, '"""', ""])
out = here / "expected.nim" if len(sys.argv) == 1 else pathlib.Path(sys.argv[1])
out.write_text(module)
print(f"{len(cases)} lines, SciPy {scipy.__version__}")
