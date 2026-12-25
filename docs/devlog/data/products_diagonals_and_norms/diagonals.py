# /// script
# requires-python = ">=3.11"
# dependencies = ["scikit-learn==1.10.0"]
# ///
# How scikit-learn (at the version of reference/PIN) reads and writes the diagonal of a table: every line of its
# source, tests left out, that does. Writes diagonals.txt beside this file: `kind | file | line | the code`.
#   uv run docs/devlog/data/products_diagonals_and_norms/diagonals.py
import pathlib
import re

import sklearn

KINDS = [("write through flat", r"\.flat\[::[^\]]*\]\s*(\+|-|\*)?="), ("fill_diagonal", r"fill_diagonal\(|_add_to_diagonal\("),
         ("read", r"linalg\.diagonal\(|\.diagonal\(|np\.diag\(|\.flat\[::")]
root = pathlib.Path(sklearn.__file__).parent
lines = []
for path in sorted(root.rglob("*.py")):
    if "tests" in path.parts:
        continue
    for n, line in enumerate(path.read_text().splitlines(), 1):
        code = line.strip()
        if code.startswith(("#", "def ", "\"", "_fill_diagonal,", "_add_to_diagonal,")) or '"""' in code or "identical to" in code:
            continue
        for kind, pattern in KINDS:
            if re.search(pattern, code):
                lines.append(f"{kind} | {path.relative_to(root)} | {n} | {code}")
                break
out = pathlib.Path(__file__).with_name("diagonals.txt")
out.write_text(f"# scikit-learn {sklearn.__version__}: lines that read or write a diagonal, by diagonals.py\n" + "\n".join(lines) + "\n")
print(len(lines), "lines written to", out.name)
