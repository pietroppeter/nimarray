# Counts how scikit-learn and SciPy write operators and brackets, from their own source.
#
#   python3 usage.py SKLEARN_CHECKOUT SCIPY_CHECKOUT > usage.json
#
# It reads every .py file outside the tests that imports numpy, with Python's own parser (ast),
# and counts: each use of `@` and whether it stands beside another operator without
# parentheses; the other arithmetic operators; the other ways to write a product (`dot`,
# `einsum`) and a transpose (`.T`); and what is written between brackets (a
# negative index, a slice, a step, None, an ellipsis, a comparison). It does not know types:
# a subscript of a list or a dict is counted like one of an array, so only the forms that
# lists do not have (a tuple of indices, None, an ellipsis, a mask) are sure to be arrays.
import ast, json, os, subprocess, sys
from collections import Counter

OPERATORS = (ast.BinOp, ast.UnaryOp, ast.Compare, ast.BoolOp)
NAMES = {ast.Add: "+", ast.Sub: "-", ast.Mult: "*", ast.Div: "/", ast.FloorDiv: "//",
         ast.Mod: "%", ast.Pow: "**", ast.MatMult: "@", ast.BitAnd: "&", ast.BitOr: "|",
         ast.BitXor: "^", ast.LShift: "<<", ast.RShift: ">>"}


def parenthesised(node, lines):
    """True when the expression is written between its own parentheses."""
    line = lines[node.lineno - 1]
    before = line[:node.col_offset].rstrip()
    after = lines[node.end_lineno - 1][node.end_col_offset:].lstrip()
    return before.endswith("(") and after.startswith(")")


def is_negative(node):
    return (isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub)
            and isinstance(node.operand, ast.Constant))


def survey(root):
    binary, inplace, matmul, brackets, items = Counter(), Counter(), Counter(), Counter(), Counter()
    spellings = Counter()
    examples = {}
    files = 0
    for folder, _, names in os.walk(root):
        if "/tests" in folder or "/_build" in folder or "/doc" in folder or "/benchmarks" in folder:
            continue
        for name in names:
            if not name.endswith(".py"):
                continue
            path = os.path.join(folder, name)
            text = open(path, encoding="utf8", errors="replace").read()
            if "import numpy" not in text:
                continue
            try:
                tree = ast.parse(text)
            except SyntaxError:
                continue
            files += 1
            lines = text.split("\n")
            parents = {}
            for node in ast.walk(tree):
                for child in ast.iter_child_nodes(node):
                    parents[child] = node

            def keep(kind, node):
                found = examples.setdefault(kind, [])
                if len(found) < 6 and node.lineno == node.end_lineno:
                    found.append({"file": os.path.relpath(path, root), "line": node.lineno,
                                  "code": lines[node.lineno - 1].strip()})

            for node in ast.walk(tree):
                if isinstance(node, ast.BinOp):
                    op = NAMES[type(node.op)]
                    if op == "%" and isinstance(node.left, (ast.Constant, ast.JoinedStr)):
                        continue  # "text %d" % value is not arithmetic
                    binary[op] += 1
                    if op != "@":
                        continue
                    parent = parents.get(node)
                    outside = isinstance(parent, OPERATORS) and not parenthesised(node, lines)
                    chain = outside and isinstance(parent, ast.BinOp) and isinstance(parent.op, ast.MatMult)
                    inside = any(isinstance(side, OPERATORS) and not parenthesised(side, lines)
                                 and not (isinstance(side, ast.BinOp) and isinstance(side.op, ast.MatMult))
                                 for side in (node.left, node.right))
                    if chain and not inside:
                        kind = "in a chain of @ only"
                    elif outside or inside:
                        kind = "beside another operator, no parentheses"
                        if isinstance(parent, ast.BinOp) and outside:
                            matmul["... of which beside " + NAMES[type(parent.op)]] += 1
                        elif isinstance(parent, ast.UnaryOp) and outside:
                            matmul["... of which under a unary operator"] += 1
                        elif isinstance(parent, ast.Compare) and outside:
                            matmul["... of which beside a comparison"] += 1
                        else:
                            matmul["... of which with an operator as its own side"] += 1
                    else:
                        kind = "alone, or already in parentheses"
                    matmul[kind] += 1
                    keep("@ " + kind, node)
                elif isinstance(node, ast.Attribute) and node.attr in ("T", "mT"):
                    spellings["." + node.attr] += 1
                elif isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute) and node.func.attr in (
                        "dot", "matmul", "safe_sparse_dot", "einsum", "tensordot", "vecdot", "transpose"):
                    spellings[node.func.attr + "(...)"] += 1
                elif isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == "safe_sparse_dot":
                    spellings["safe_sparse_dot(...)"] += 1
                elif isinstance(node, ast.AugAssign):
                    inplace[NAMES[type(node.op)] + "="] += 1
                    if isinstance(node.target, ast.Subscript):
                        inplace["... onto a subscript"] += 1
                elif isinstance(node, ast.Subscript):
                    index = node.slice
                    parts = index.elts if isinstance(index, ast.Tuple) else [index]
                    brackets["subscripts"] += 1
                    if isinstance(index, ast.Tuple):
                        brackets["with several indices"] += 1
                    kinds = set()
                    for part in parts:
                        if isinstance(part, ast.Slice):
                            if part.lower is None and part.upper is None and part.step is None:
                                kinds.add("a whole axis, `:`")
                            else:
                                kinds.add("a slice with a bound")
                            if is_negative(part.lower) or is_negative(part.upper):
                                kinds.add("a slice bound counted from the end, `:-1`")
                            if part.step is not None:
                                kinds.add("a step")
                                if is_negative(part.step):
                                    kinds.add("a negative step, `::-1`")
                        elif is_negative(part):
                            kinds.add("an index counted from the end, `-1`")
                        elif isinstance(part, ast.Constant) and part.value is None:
                            kinds.add("a new axis, `None`")
                        elif isinstance(part, ast.Attribute) and part.attr == "newaxis":
                            kinds.add("a new axis, `np.newaxis`")
                        elif isinstance(part, ast.Constant) and part.value is Ellipsis:
                            kinds.add("an ellipsis, `...`")
                        elif isinstance(part, ast.Compare):
                            kinds.add("a comparison (a mask), `a[a > 0]`")
                        elif isinstance(part, ast.Constant) and isinstance(part.value, int):
                            kinds.add("a whole number")
                        elif isinstance(part, ast.Constant) and isinstance(part.value, str):
                            kinds.add("a string (a dict, not an array)")
                    for kind in kinds:
                        items[kind] += 1
                        keep(kind, node)
    return {"files": files, "binary": dict(binary.most_common()), "in_place": dict(inplace.most_common()),
            "matmul": dict(matmul.most_common()), "names": dict(spellings.most_common()), "brackets": dict(brackets), "between_brackets": dict(items.most_common()),
            "examples": examples}


def commit(root):
    return subprocess.run(["git", "-C", root, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()


out = {"about": "How scikit-learn and SciPy write operators and brackets, counted from their source by usage.py."}
for name, root, package in (("scikit-learn", sys.argv[1], "sklearn"), ("SciPy", sys.argv[2], "scipy")):
    out[name] = survey(os.path.join(root, package))
    out[name]["commit"] = commit(root)
json.dump(out, sys.stdout, indent=1)
