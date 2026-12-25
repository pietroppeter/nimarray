# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy==2.5.5"]
# ///
"""The coverage map: every function of the Array API standard, and where nimarray stands on it.

    uv run tools/coverage.py            write docs/data/coverage.json
    uv run tools/coverage.py --check    fail if the committed file lacks a function of the standard

The list is not typed by hand. The standard ships it as Python stubs, one file per section
(https://github.com/data-apis/array-api, src/array_api_stubs/, MIT): this script reads the stubs
of the version of reference/PIN with Python's ast module. It fetches them into
reference/array-api (not committed), or reads $ARRAY_API_REF.

What a person writes is `status` (planned, started, done, left out) and `note`: they are kept when the
script runs again. The page Coverage map (docs/coverage.nim) shows the file, with the number of
reference cases each function has in reference/values/.
"""
from __future__ import annotations

import ast
import json
import os
import pathlib
import subprocess
import sys

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "data" / "coverage.json"
REPO = "https://github.com/data-apis/array-api"

# the stub files, in the order of the standard's table of contents
SECTIONS = [
    ("array_object", "The array object", ""),
    ("constants", "Constants", ""),
    ("creation_functions", "Creation", ""),
    ("data_type_functions", "Data types", ""),
    ("elementwise_functions", "Elementwise", ""),
    ("indexing_functions", "Indexing", ""),
    ("info", "Inspection", ""),
    ("linear_algebra_functions", "Linear algebra", ""),
    ("manipulation_functions", "Manipulation", ""),
    ("searching_functions", "Searching", ""),
    ("set_functions", "Sets", ""),
    ("sorting_functions", "Sorting", ""),
    ("statistical_functions", "Statistics", ""),
    ("utility_functions", "Utility", ""),
    ("linalg", "The linalg extension", "linalg"),
    ("fft", "The fft extension", "fft"),
]

# The standard asks for a correctly rounded result only of these (design_topics/accuracy.rst);
# every other function on floats is "implementation-dependent" there.
EXACT = {"add", "subtract", "multiply", "divide", "remainder", "reciprocal", "sqrt",
         "__add__", "__sub__", "__mul__", "__truediv__", "__mod__"}


def pin(key: str) -> str:
    for line in (ROOT / "reference" / "PIN").read_text().splitlines():
        if line.startswith(key + "="):
            return line.split("=", 1)[1].strip()
    raise SystemExit(f"ERROR reference/PIN has no {key} line")


def stubs_dir(version: str) -> tuple[pathlib.Path, str]:
    ref = pathlib.Path(os.environ.get("ARRAY_API_REF", ROOT / "reference" / "array-api"))
    if not (ref / ".git").exists():
        subprocess.run(["git", "clone", "-q", "--depth", "1", "--branch", version, REPO, str(ref)], check=True)
    commit = subprocess.run(["git", "-C", str(ref), "rev-parse", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
    tag = subprocess.run(["git", "-C", str(ref), "rev-parse", f"{version}^{{}}"], capture_output=True, text=True).stdout.strip()
    if tag != commit:
        raise SystemExit(f"ERROR {ref} is at {commit[:12]}, not at the tag {version}")
    folder = ref / "src" / "array_api_stubs" / ("_" + version.replace(".", "_"))
    if not folder.is_dir():
        raise SystemExit(f"ERROR no stubs for {version} in {ref}")
    return folder, commit


# How nimarray writes the operators it has (the step Operators and brackets). `!=`, `>` and
# `>=` are not names of their own in Nim: they come with `==`, `<` and `<=`.
OPERATORS = {
    "__add__": "+", "__sub__": "-", "__mul__": "*", "__truediv__": "/", "__floordiv__": "//",
    "__mod__": "%", "__neg__": "-", "__abs__": "abs", "__matmul__": "∙",
    "__eq__": "==", "__ne__": "==", "__lt__": "<", "__le__": "<=", "__gt__": "<", "__ge__": "<=",
    "__and__": "and", "__or__": "or", "__xor__": "xor", "__invert__": "not",
    "__getitem__": "[]", "__setitem__": "[]=",
    "__float__": "toFloat", "__int__": "toInt", "__bool__": "toBool",
}


# `var` is a word of Nim's (decision 0045); a device is a backend here (decisions 0015 and 0063).
RENAMED = {"var": "variance", "device": "backend", "to_device": "to"}


def nim_name(name: str) -> str:
    """The standard's snake_case in camelCase, or the name it has instead; a double-underscore method
    keeps its name."""
    if name.startswith("__"):
        return OPERATORS.get(name, name)
    if name in RENAMED:
        return RENAMED[name]
    head, *rest = name.split("_")
    return head + "".join(w.capitalize() for w in rest)


def signature(node: ast.FunctionDef) -> str:
    text = ast.unparse(node.args)
    returns = f" -> {ast.unparse(node.returns)}" if node.returns else ""
    return f"({text}){returns}"


def read_section(folder: pathlib.Path, module: str) -> list[dict]:
    tree = ast.parse((folder / f"{module}.py").read_text())
    items = []
    for node in tree.body:
        # every definition counts: linalg.py defines eig and eigvals and leaves them out of __all__
        if isinstance(node, ast.FunctionDef) and not (node.name.startswith("_") and not node.name.startswith("__")):
            items.append({"name": node.name, "kind": "function", "signature": signature(node)})
        elif isinstance(node, ast.Assign) and module == "constants":
            for t in node.targets:
                if isinstance(t, ast.Name) and t.id != "__all__":
                    items.append({"name": t.id, "kind": "constant", "signature": ""})
        elif isinstance(node, ast.ClassDef) and module == "array_object":
            for member in node.body:
                if not isinstance(member, ast.FunctionDef) or member.name == "__init__":
                    continue
                is_property = any(isinstance(d, ast.Name) and d.id == "property" for d in member.decorator_list)
                kind = "attribute" if is_property else ("operator" if member.name.startswith("__") else "method")
                items.append({"name": member.name, "kind": kind, "signature": "" if is_property else signature(member)})
    return items


def in_numpy(name: str, kind: str, extension: str) -> bool:
    if kind in ("attribute", "operator", "method"):
        return hasattr(np.ndarray, name)
    space = getattr(np, extension) if extension else np
    if hasattr(space, name):
        return True
    return hasattr(np.__array_namespace_info__(), name)


def main() -> int:
    check = "--check" in sys.argv[1:]
    version = pin("ARRAY_API")
    folder, commit = stubs_dir(version)
    old = json.loads(OUT.read_text()) if OUT.exists() else {"functions": []}
    kept = {(f["section"], f["name"]): f for f in old["functions"]}

    functions = []
    for module, title, extension in SECTIONS:
        for item in read_section(folder, module):
            before = kept.get((title, item["name"]), {})
            functions.append({
                "name": item["name"],
                "nim": nim_name(item["name"]),
                "section": title,
                "extension": extension,
                "kind": item["kind"],
                "signature": item["signature"],
                "accuracy": ("" if item["kind"] in ("constant", "attribute") else
                             "exact" if item["name"] in EXACT else ""),
                "numpy": in_numpy(item["name"], item["kind"], extension),
                "status": before.get("status", "planned"),
                "note": before.get("note", ""),
            })
    result = {
        "about": "Every function, method and constant of the Array API standard, and where nimarray stands on it. "
                 "Written by tools/coverage.py from the standard's stubs; `status` (planned, started, done, left out) and "
                 "`note` are written by hand and kept. Shown by docs/coverage.nim.",
        "standard": version,
        "source": f"{REPO}/tree/{commit}/src/array_api_stubs/{folder.name}",
        "numpy": np.__version__,
        "functions": functions,
    }
    text = json.dumps(result, indent=1, ensure_ascii=False) + "\n"
    missing = [f for f in functions if (f["section"], f["name"]) not in kept]
    gone = [k for k in kept if k not in {(f["section"], f["name"]) for f in functions}]
    if check:
        for f in missing:
            print(f"ERROR docs/data/coverage.json lacks {f['name']} ({f['section']})")
        for section, name in gone:
            print(f"ERROR docs/data/coverage.json has {name} ({section}), which the standard {version} has not")
    else:
        OUT.write_text(text)
    by_kind: dict[str, int] = {}
    for f in functions:
        by_kind[f["kind"]] = by_kind.get(f["kind"], 0) + 1
    counts = ", ".join(f"{n} {k}s" for k, n in sorted(by_kind.items()))
    print(f"coverage: standard {version}, {len(functions)} entries ({counts}), "
          f"{sum(1 for f in functions if not f['numpy'])} not in NumPy {np.__version__}, {len(missing)} new, {len(gone)} gone")
    return 1 if check and (missing or gone) else 0


if __name__ == "__main__":
    sys.exit(main())
