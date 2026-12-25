# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""The tables that break a solver, with NumPy's decompositions of them.

    uv run tools/decompositions.py            write reference/decompositions/
    uv run tools/decompositions.py --check    fail if the committed tables are not the ones
                                              of this script

A table has more than one right decomposition (decision 0092), so the committed answers are one of
them, and nothing asks for their digits: tools/decompositions.nim checks what a decomposition must
satisfy, and compares only the eigenvalues and singular values. That is also why `--check` does not
compare the vectors: they change with the processor. The post *When are two decompositions the
same?* explains the tables. CI never runs this script.

To add a table: a line in one of the functions below, with a label that says what is hard about it.
"""
from __future__ import annotations

import os
import subprocess
import sys

# One processor's instructions, so that the same machine always writes the same file (tools/fits.py).
SAME = {"OPENBLAS_CORETYPE": "Haswell", "OPENBLAS_NUM_THREADS": "1", "OMP_NUM_THREADS": "1",
        "NPY_DISABLE_CPU_FEATURES": "X86_V4 AVX512_ICL AVX512_SPR"}

if __name__ == "__main__" and any(os.environ.get(k) != v for k, v in SAME.items()):
    sys.exit(subprocess.run([sys.executable, *sys.argv], env=os.environ | SAME).returncode)

import numpy as np

from reference import FORMAT, ROOT, argument_text, array_text, pinned_numpy, rng, uniform

OUT = ROOT / "reference" / "decompositions"
EPS = float(np.finfo(np.float64).eps)


# ---------------------------------------------------------------------------------------------
# the tables

def numbers(label: str, *shape: int) -> np.ndarray:
    return uniform(rng(label), int(np.prod(shape))).reshape(shape)


def symmetric(label: str, n: int) -> np.ndarray:
    a = numbers(label, n, n)
    return (a + a.T) / 2


def hermitian(label: str, n: int) -> np.ndarray:
    a = numbers(label, n, n) + 1j * numbers(label + "-imag", n, n)
    return (a + a.conj().T) / 2


def turned(label: str, values, rows: int | None = None) -> np.ndarray:
    """A table with these eigenvalues, or, with `rows`, a tall one with these singular values (up
    to the rounding of the products): the values between two random turns."""
    n = len(values)
    q = np.linalg.qr(numbers(label, n, n))[0]
    if rows is None:
        a = (q * np.asarray(values)) @ q.T
        return (a + a.T) / 2
    p = np.linalg.qr(numbers(label + "-left", rows, n))[0]
    return (p * np.asarray(values)) @ q.T


def ring(n: int) -> np.ndarray:
    """Points in a circle, each tied to its two neighbours: all but one or two values come in pairs."""
    return 2 * np.eye(n) - np.roll(np.eye(n), 1, axis=0) - np.roll(np.eye(n), -1, axis=0)


def wilkinson(n: int) -> np.ndarray:
    """Wilkinson's table: its largest values are pairs that agree in every digit but the last ones."""
    half = n // 2
    return np.diag(np.abs(np.arange(-half, half + 1)).astype(float)) + np.diag(np.ones(n - 1), 1) + np.diag(np.ones(n - 1), -1)


def hilbert(n: int) -> np.ndarray:
    i = np.arange(n)
    return 1.0 / (i[:, None] + i[None, :] + 1)


def lauchli(n: int, e: float) -> np.ndarray:
    """A row of ones over a small diagonal: squaring it loses the small numbers."""
    return np.vstack([np.ones(n), e * np.eye(n)])


def geometric(n: int, smallest: float) -> np.ndarray:
    return np.array([smallest ** (k / (n - 1)) for k in range(n)])


def eigh_tables() -> dict[str, np.ndarray]:
    steps = np.array([float(f"1e{-2 * k}") for k in range(8)])
    return {
        "no-rows": np.zeros((0, 0)),
        "one-number": np.array([[-3.0]]),
        "two-by-two": np.array([[2.0, 1.0], [1.0, 2.0]]),
        "swap": np.array([[0.0, 1.0], [1.0, 0.0]]),
        "zeros": np.zeros((3, 3)),
        "identity": np.eye(4),
        "diagonal-out-of-order": np.diag([3.0, -1.0, 0.0, 2.0]),
        "ones": np.ones((5, 5)),
        "ring-pairs": ring(8),
        "wilkinson-almost-pairs": wilkinson(21),
        "one-large-rest-tiny": turned("eigh-clustered", [1.0] + [EPS] * 9),
        "one-tiny-rest-equal": turned("eigh-one-small", [1.0] * 9 + [EPS]),
        "falling-to-eps": turned("eigh-geometric", geometric(12, EPS)),
        "graded": symmetric("eigh-graded", 8) * np.outer(steps, steps),
        "hilbert": hilbert(10),
        "huge": symmetric("eigh-huge", 6) * 1e300,
        "tiny": symmetric("eigh-tiny", 6) * 1e-300,
        "random": symmetric("eigh-random", 20),
        "single-precision": symmetric("eigh-single", 12).astype(np.float32),
        "single-precision-ones": np.ones((5, 5), np.float32),
        "complex": hermitian("eigh-complex", 6),
        "complex-equal": np.eye(4) + 0j,
        "complex-single-precision": hermitian("eigh-complex-single", 5).astype(np.complex64),
        "stack": np.stack([symmetric("eigh-stack-0", 3), np.eye(3), np.zeros((3, 3)), np.ones((3, 3))]).reshape(2, 2, 3, 3),
        "stack-of-none": np.zeros((0, 3, 3)),
        "only-the-lower-half": np.array([[1.0, 99.0, 99.0], [2.0, 3.0, 99.0], [4.0, 5.0, 6.0]]),
    }


def rectangles() -> dict[str, np.ndarray]:
    """For `svd` and `qr` alike."""
    return {
        "no-rows": np.zeros((0, 3)),
        "no-columns": np.zeros((4, 0)),
        "one-number": np.array([[-3.0]]),
        "one-row": np.array([[3.0, 0.0, 4.0]]),
        "one-column": np.array([[3.0], [0.0], [-4.0]]),
        "zeros": np.zeros((4, 3)),
        "identity": np.eye(4),
        "two-rows-alike": np.array([[1.0, 2.0, 3.0], [1.0, 2.0, 3.0], [2.0, 5.0, 6.0]]),
        "column-of-zeros": np.array([[0.0, 1.0, 2.0], [0.0, 3.0, 4.0], [0.0, 5.0, 6.0], [0.0, 7.0, 8.0]]),
        "ones": np.ones((5, 3)),
        "all-values-equal": turned("svd-equal", [2.0] * 5, rows=8),
        "lauchli": lauchli(4, 1e-8),
        "falling-to-eps": turned("svd-geometric", geometric(8, EPS), rows=12),
        "hilbert": hilbert(10),
        "huge": numbers("svd-huge", 6, 4) * 1e300,
        "tiny": numbers("svd-tiny", 6, 4) * 1e-300,
        "tall": numbers("svd-tall", 30, 5),
        "wide": numbers("svd-wide", 5, 14),
        "square": numbers("svd-square", 12, 12),
        "single-precision": numbers("svd-single", 9, 6).astype(np.float32),
        "complex": numbers("svd-complex", 6, 4) + 1j * numbers("svd-complex-imag", 6, 4),
        "complex-single-precision": (numbers("svd-c64", 3, 5) + 1j * numbers("svd-c64-imag", 3, 5)).astype(np.complex64),
        "stack": np.stack([numbers("svd-stack", 4, 3), np.zeros((4, 3)), np.ones((4, 3))]),
        "stack-of-none": np.zeros((0, 4, 3)),
    }


def cholesky_tables() -> dict[str, np.ndarray]:
    def square(a):
        return a @ a.conj().T
    r = numbers("cholesky-random", 12, 12)
    return {
        "no-rows": np.zeros((0, 0)),
        "one-number": np.array([[9.0]]),
        "two-by-two": np.array([[4.0, 2.0], [2.0, 3.0]]),
        "identity": np.eye(4),
        "hilbert": hilbert(10),
        "huge": square(numbers("cholesky-huge", 5, 5)) * 1e300,
        "tiny": square(numbers("cholesky-tiny", 5, 5)) * 1e-300,
        "random": square(r),
        "single-precision": square(numbers("cholesky-single", 8, 8)).astype(np.float32),
        "complex": square(numbers("cholesky-c", 5, 5) + 1j * numbers("cholesky-c-imag", 5, 5)),
        "stack": np.stack([np.eye(3), square(numbers("cholesky-stack", 3, 3)) + np.eye(3)]),
        "zeros": np.zeros((3, 3)),
        "a-negative-value": np.array([[1.0, 2.0], [2.0, 1.0]]),
        "one-bad-in-a-stack": np.stack([np.eye(2), -np.eye(2)]),
    }


def eig_tables() -> dict[str, np.ndarray]:
    return {
        "no-rows": np.zeros((0, 0)),
        "one-number": np.array([[-3.0]]),
        "quarter-turn": np.array([[0.0, -1.0], [1.0, 0.0]]),
        "zeros": np.zeros((3, 3)),
        "identity": np.eye(3),
        "triangle": np.triu(numbers("eig-triangle", 5, 5)),
        "one-direction-only": np.eye(5) + np.diag(np.ones(4), 1),
        "ring-of-moves": np.roll(np.eye(7), 1, axis=0),
        "badly-scaled": np.array([[1.0, 1e8, 1e16], [1e-8, 2.0, 1e8], [1e-16, 1e-8, 3.0]]),
        "huge": numbers("eig-huge", 5, 5) * 1e300,
        "tiny": numbers("eig-tiny", 5, 5) * 1e-300,
        "random": numbers("eig-random", 14, 14),
        "single-precision": numbers("eig-single", 6, 6).astype(np.float32),
        "complex": numbers("eig-complex", 5, 5) + 1j * numbers("eig-complex-imag", 5, 5),
        "stack": np.stack([numbers("eig-stack", 3, 3), np.eye(3), np.array([[0.0, -1, 0], [1, 0, 0], [0, 0, 1]])]),
    }


# ---------------------------------------------------------------------------------------------
# the cases: function, label, arguments, the names of the answers, and the call

def not_finite(a: np.ndarray, x: float) -> np.ndarray:
    a = a.copy()
    a[1, 0] = x
    return a


def calls():
    la = np.linalg
    for label, a in eigh_tables().items():
        yield "eigh", label, {"x": a}, ("eigenvalues", "eigenvectors"), la.eigh
    for label, a in rectangles().items():
        for full in (False, True):
            yield "svd", label + ("-full" if full else ""), {"x": a, "full_matrices": full}, ("U", "S", "Vh"), la.svd
    for label, a in rectangles().items():
        for mode in ("reduced", "complete"):
            yield "qr", f"{label}-{mode}", {"x": a, "mode": mode}, ("Q", "R"), la.qr
    # these two have one right answer, and are compared with NumPy's: only tables whose values are well apart from
    # the limit under which a value counts as zero, where a rounding would decide
    for label, a in rectangles().items():
        if label not in ("hilbert", "falling-to-eps", "lauchli"):
            yield "matrix_rank", label, {"x": a}, ("out",), lambda x: (la.matrix_rank(x),)
            yield "pinv", label, {"x": a}, ("out",), lambda x: (la.pinv(x, rtol=None),)
    yield "matrix_rank", "a-looser-limit", {"x": np.diag([1.0, 1e-3, 1e-9]), "rtol": 1e-6}, ("out",), lambda x, rtol: (la.matrix_rank(x, rtol=rtol),)
    yield "pinv", "a-looser-limit", {"x": np.diag([1.0, 1e-3, 1e-9]), "rtol": 1e-6}, ("out",), lambda x, rtol: (la.pinv(x, rtol=rtol),)
    for label, a in cholesky_tables().items():
        for upper in (False, True):
            yield "cholesky", label + ("-upper" if upper else ""), {"x": a, "upper": upper}, ("L",), la.cholesky
    for label, a in eig_tables().items():
        yield "eig", label, {"x": a}, ("eigenvalues", "eigenvectors"), la.eig
    for x in (np.inf, np.nan):      # NumPy fails for two of them and answers NaN for the others
        broken = not_finite(np.eye(3), x)
        yield "eigh", f"holds-{x}", {"x": broken}, ("eigenvalues", "eigenvectors"), la.eigh
        yield "svd", f"holds-{x}", {"x": broken, "full_matrices": False}, ("U", "S", "Vh"), la.svd
        yield "qr", f"holds-{x}", {"x": broken, "mode": "reduced"}, ("Q", "R"), la.qr
        yield "cholesky", f"holds-{x}", {"x": broken, "upper": False}, ("L",), la.cholesky
        yield "eig", f"holds-{x}", {"x": broken}, ("eigenvalues", "eigenvectors"), la.eig


def answered(names, call, given: dict) -> dict:
    """NumPy's parts by name, or `raises` when it gives none."""
    x, rest = given["x"], {k: v for k, v in given.items() if k != "x"}
    try:
        got = call(x, **rest)
    except np.linalg.LinAlgError:
        return {"raises": "LinAlgError"}
    parts = dict(zip(names, got if isinstance(got, tuple) else (got,)))
    if call is np.linalg.eig:       # NumPy gives real numbers when it can, the standard always complex
        kind = np.result_type(x.dtype, np.complex64)
        parts = {k: v.astype(kind) for k, v in parts.items()}
    return parts


def case(label: str, given: dict, answers: dict) -> list[str]:
    return ([f"case {label}"] + [argument_text(k, v) for k, v in given.items()]
            + [f"answer {k} str {v}" if isinstance(v, str) else f"answer {k} {array_text(v)}" for k, v in answers.items()]
            + ["end"])


def build() -> dict[str, str]:
    lines: dict[str, list[str]] = {}
    for function, label, given, names, call in calls():
        lines.setdefault(function, []).extend(case(label, given, answered(names, call, given)))
    return {function: "\n".join([
        f"## Tables that are hard for {function.replace('_', ' ')}, with NumPy's answers: written by tools/decompositions.py, do not edit.",
        "## The text is in the referee's format (tools/referee.nim); tools/decompositions.nim judges an answer.",
        f'const {camel(function)}Cases* = """', f"nimarray-reference {FORMAT}", f"numpy {np.__version__}",
        f"function {function}", *body, '"""', ""]) for function, body in lines.items()}


def camel(name: str) -> str:
    first, *rest = name.split("_")
    return first + "".join(word.capitalize() for word in rest)


def tables_of(text: str) -> list[str]:
    return [line for line in text.splitlines() if line.startswith(("case ", "in ", "arg ", "function ", "numpy "))]


def main() -> int:
    if np.__version__ != pinned_numpy():
        print(f"ERROR reference/PIN says NumPy {pinned_numpy()}, this is {np.__version__}")
        return 1
    files, wrong = build(), 0
    for function, text in files.items():
        path = OUT / f"{function}.nim"
        if "--check" in sys.argv:
            if not path.exists() or tables_of(path.read_text()) != tables_of(text):
                wrong += 1
                print(f"ERROR the tables of {path.relative_to(ROOT)} are not the ones of this script")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)
    n = sum(text.count("\ncase ") for text in files.values())
    print(f"decompositions: NumPy {np.__version__}, {n} cases in {len(files)} files, "
          + (f"{wrong} files differ" if "--check" in sys.argv else "written"))
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main())
