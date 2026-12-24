"""How SciPy and scikit-learn write complex numbers: every Python file but the tests, benchmarks
and documentation, read as a syntax tree. Writes usage.json beside this file.

    python3 docs/devlog/data/complex_numbers/usage.py SCIPY SCIKIT_LEARN    (two checkouts)"""
import ast
import collections
import json
import pathlib
import subprocess
import sys


def last(node):
    return node.attr if isinstance(node, ast.Attribute) else node.id if isinstance(node, ast.Name) else ""


def count(root):
    found = collections.Counter()
    spelled = collections.Counter()
    files = set()
    for path in sorted(root.rglob("*.py")):
        parts = path.relative_to(root).parts
        if any(p in ("tests", "benchmarks", "doc", "examples", "_examples", "tools") or p.startswith("test") for p in parts):
            continue
        try:
            tree = ast.parse(path.read_text())
        except SyntaxError:
            continue
        for node in ast.walk(tree):
            what = ""
            if isinstance(node, ast.Constant) and isinstance(node.value, complex):
                what = "a literal, `1j`"
                spelled[ast.unparse(node)] += 1
            elif isinstance(node, ast.Call):
                name = last(node.func)
                if name in ("conj", "conjugate"):
                    what = "the conjugate, `conj(z)` or `z.conj()`"
                elif name in ("real", "imag"):
                    what = "a part, `z.real` or `real(z)`"
                elif name == "angle":
                    what = "the phase, `angle(z)`"
                elif name == "iscomplexobj":
                    what = "a question, `iscomplexobj(z)`"
                elif name in ("complex", "complex128", "complex64") and node.args:
                    what = "a call, `complex(re, im)`"
            elif isinstance(node, ast.Attribute) and node.attr in ("real", "imag"):
                stored = isinstance(node.ctx, ast.Store)
                what = "a part written, `z.real = x`" if stored else "a part, `z.real` or `real(z)`"
                if last(node.value) in ("np", "xp", "numpy"):
                    what = ""   # np.real: counted as a call
            if what:
                found[what] += 1
                files.add(path)
    commit = subprocess.run(["git", "-C", str(root), "rev-parse", "--short", "HEAD"], capture_output=True, text=True).stdout.strip()
    return {"commit": commit, "files": len(files), "uses": dict(found.most_common()), "literals": dict(spelled.most_common(8))}


result = {"about": "Uses of complex numbers in the Python files of two libraries (tests, benchmarks and docs left out), counted by usage.py.",
          "SciPy": count(pathlib.Path(sys.argv[1]) / "scipy"), "scikit-learn": count(pathlib.Path(sys.argv[2]) / "sklearn")}
pathlib.Path(__file__).with_name("usage.json").write_text(json.dumps(result, indent=1) + "\n")
print(json.dumps(result, indent=1))
