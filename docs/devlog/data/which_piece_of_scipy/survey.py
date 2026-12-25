#!/usr/bin/env python3
"""Reads a checkout of SciPy 1.18.1 and counts what the choice stands on: survey.json.

    git clone --depth 1 --branch v1.18.1 https://github.com/scipy/scipy
    git clone https://github.com/scipy/xsf && git -C xsf checkout f7b85f5
    python3 survey.py SCIPY XSF SCIKIT_LEARN > survey.json      (scikit-learn at d7914e8)

Lines of code leave out blank lines, comments and docstrings (Python: by its own parser; C++: comments).
"""
import ast
import io
import json
import pathlib
import re
import sys
import tokenize

scipy, xsf, sklearn = map(pathlib.Path, sys.argv[1:4])
here = pathlib.Path(__file__).resolve().parent


def python_lines(path, names=None):
    """Lines of code of a file, or of some of its functions and classes."""
    text = path.read_text()
    tree = ast.parse(text)
    keep = set()
    for t in tokenize.generate_tokens(io.StringIO(text).readline):
        if t.type not in (tokenize.COMMENT, tokenize.NL, tokenize.NEWLINE, tokenize.INDENT, tokenize.DEDENT, tokenize.ENDMARKER):
            keep.update(range(t.start[0], t.end[0] + 1))
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.ClassDef, ast.Module)) and ast.get_docstring(node) is not None:
            keep -= set(range(node.body[0].lineno, node.body[0].end_lineno + 1))
    if names is None:
        return len(keep)
    return sum(len([n for n in keep if node.lineno <= n <= node.end_lineno]) for node in tree.body if getattr(node, "name", None) in names)


def c_lines(path):
    text = re.sub(r"/\*.*?\*/", "", path.read_text(), flags=re.S)
    return sum(1 for line in text.split("\n") if re.sub(r"//.*", "", line).strip())


def nim_lines(name):
    return sum(1 for line in (here / name).read_text().split("\n") if line.strip() and not line.strip().startswith("#"))


def sources(root):
    return [p for p in root.rglob("*.py") if "tests" not in p.parts]


opt, ivp, lib = scipy / "scipy/optimize", scipy / "scipy/integrate/_ivp", scipy / "scipy/_lib"
cephes = xsf / "include/xsf/cephes"
stats = "\n".join(p.read_text() for p in sources(scipy / "scipy/stats"))
roots = (here / "roots.nim").read_text()
result = {
    "about": "Counts for the post Which piece of SciPy: written by survey.py. Lines of code, without comments and docstrings.",
    "scipy": {
        "elementwise": {
            "the loop": python_lines(lib / "_elementwise_iterative_method.py"),
            "find_root and find_minimum": python_lines(opt / "_chandrupatla.py"),
            "bracket_root and bracket_minimum": python_lines(opt / "_bracket.py"),
            "the names a user sees": python_lines(opt / "_elementwise.py")},
        "solve_ivp": {
            "Runge-Kutta methods": python_lines(ivp / "rk.py"),
            "steps and solutions": python_lines(ivp / "common.py") + python_lines(ivp / "base.py") + python_lines(ivp / "ivp.py"),
            "implicit methods": python_lines(ivp / "radau.py") + python_lines(ivp / "bdf.py") + python_lines(ivp / "lsoda.py")},
        "gamma": {
            "gamma_gen": python_lines(scipy / "scipy/stats/_continuous_distns.py", {"gamma_gen"}),
            "every distribution's base": python_lines(scipy / "scipy/stats/_distn_infrastructure.py"),
            "igam, gamma, lanczos in C++": sum(c_lines(cephes / f) for f in ("igam.h", "gamma.h", "lanczos.h")),
            "the table of igam": c_lines(cephes / "igam_asymp_coeff.h")}},
    "nimarray": {n: nim_lines(n + ".nim") for n in ("roots", "orbits", "gamma")},
    "uses_the_loop": sorted(p.relative_to(scipy / "scipy").as_posix() for p in sources(scipy / "scipy")
                            if re.search(r"^import scipy\._lib\._elementwise_iterative_method", p.read_text(), re.M)),
    "masked_writes_in_roots": len(re.findall(r"\[(?:stop|sameSign|lost|near|j|nj|at)\] = ", roots)),
    "masked_reads_in_roots": len(re.findall(r"\[(?:still|leave|j|nj)\](?! = )", roots)),
    "nan_policy": {
        "functions wrapped": len(re.findall(r"^@_axis_nan_policy_factory\(", stats, re.M)),
        "lines of the wrapper": python_lines(scipy / "scipy/stats/_axis_nan_policy.py"),
        "in the elementwise files": sum((d / f).read_text().count("nan_policy") for d, f in ((opt, "_chandrupatla.py"), (opt, "_bracket.py"), (opt, "_elementwise.py"), (lib, "_elementwise_iterative_method.py"))),
        "in solve_ivp": sum(p.read_text().count("nan_policy") for p in ivp.glob("*.py"))},
    "scikit_learn": {
        "calls that skip NaN": sum(len(re.findall(r"\bnp\.nan(?:arg)?(?:max|min|mean|median|percentile|quantile|std|var|sum)\(", p.read_text())) for p in sources(sklearn / "sklearn")),
        "files that name the candidates": {name: sum(1 for p in sources(sklearn / "sklearn") if re.search(rf"\b{name}\b", p.read_text()))
                                           for name in ("find_root", "solve_ivp", "gammaln", "gammainc")}},
}
print(json.dumps(result, indent=1))
