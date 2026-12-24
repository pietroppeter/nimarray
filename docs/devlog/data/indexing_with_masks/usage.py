# Counts how scikit-learn and SciPy index with arrays: masks, arrays of integers, the ellipsis.
#
#   python3 usage.py SKLEARN_CHECKOUT SCIPY_CHECKOUT > usage.json
#
# It reads every .py file outside the tests that imports numpy or an array namespace, with
# Python's own parser (ast). Python has no types to read, so inside each function a name is
# taken for a mask when everything assigned to it there makes one (a comparison, `~`, `&`,
# `isnan(...)`, `isin(...)`), and for an array of integers when everything assigned to it does
# (`argsort`, `nonzero`, `flatnonzero`, `arange`, `permutation`, `searchsorted`, ...). A name
# whose origin is not seen in the function (an argument, a value from a helper) is a mask
# only if its name says so ("mask"). So masks and arrays are undercounted, and a comparison of
# two plain numbers between the brackets of a list is counted by mistake.
import ast, json, os, subprocess, sys
from collections import Counter

MASK_CALLS = {"isnan", "isfinite", "isinf", "isneginf", "isposinf", "logical_and", "logical_or",
              "logical_not", "logical_xor", "isclose", "isin", "in1d", "equal", "not_equal", "less",
              "greater", "less_equal", "greater_equal", "signbit", "is_scalar_nan", "_get_mask"}
INT_CALLS = {"argsort", "nonzero", "flatnonzero", "argpartition", "permutation", "searchsorted",
             "arange", "randint", "lexsort", "argwhere", "triu_indices", "tril_indices",
             "diag_indices", "unravel_index", "sample_without_replacement", "digitize", "ix_",
             "triu_indices_from", "tril_indices_from"}
REDUCTIONS = {"sum", "mean", "max", "min", "any", "all", "prod", "std", "var", "median", "average",
              "nansum", "nanmean", "amax", "amin", "count_nonzero", "len", "logsumexp"}


def called(node):
    if isinstance(node, ast.Call):
        f = node.func
        return f.attr if isinstance(f, ast.Attribute) else f.id if isinstance(f, ast.Name) else ""
    return ""


class Scope:
    """What the names of one function are, from what is assigned to them."""

    def __init__(self, function):
        self.values = {}
        self.arguments = set()
        for node in walk_scope(function):
            if isinstance(node, ast.Assign):
                for target in node.targets:
                    if isinstance(target, ast.Name):
                        self.values.setdefault(target.id, []).append(node.value)
                    elif isinstance(target, ast.Tuple):
                        same = called(node.value) in INT_CALLS
                        for name in target.elts:
                            if isinstance(name, ast.Name):
                                self.values.setdefault(name.id, []).append(node.value if same else None)
            elif isinstance(node, (ast.For, ast.comprehension)):
                for name in ast.walk(node.target):
                    if isinstance(name, ast.Name):
                        self.values.setdefault(name.id, []).append(None)

    def kind(self, node, depth=0):
        """'mask', 'ints', or None."""
        if node is None or depth > 6:
            return None
        again = lambda n: self.kind(n, depth + 1)
        if isinstance(node, ast.Compare):
            plain = all(isinstance(op, (ast.Eq, ast.NotEq, ast.Lt, ast.LtE, ast.Gt, ast.GtE)) for op in node.ops)
            return "mask" if plain else None
        if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.Invert):
            return "mask"
        if isinstance(node, ast.BinOp) and isinstance(node.op, (ast.BitAnd, ast.BitOr, ast.BitXor)):
            return "mask" if "mask" in (again(node.left), again(node.right)) else None
        if isinstance(node, ast.List):
            return "ints" if node.elts else None
        name = called(node)
        if name in MASK_CALLS:
            return "mask"
        if name in INT_CALLS or (name == "where" and len(node.args) == 1):
            return "ints"
        if name in ("argmax", "argmin") and any(k.arg == "axis" for k in node.keywords):
            return "ints"
        if name in ("zeros", "ones", "full", "asarray", "array", "astype", "zeros_like", "ones_like", "full_like"):
            text = [ast.unparse(k.value) for k in node.keywords if k.arg == "dtype"] + [ast.unparse(a) for a in node.args[-1:]]
            return "mask" if any(t in ("bool", "np.bool_", "xp.bool", "np.bool") for t in text) else None
        if isinstance(node, ast.Subscript):
            inner = again(node.value)
            if inner == "ints" and isinstance(node.slice, ast.Constant) and called(node.value) not in ("where", "nonzero"):
                return None  # one item of a list of integers is a number
            return inner
        if isinstance(node, ast.Name):
            seen = self.values.get(node.id)
            if seen:
                kinds = {again(v) for v in seen}
                if len(kinds) == 1 and None not in kinds:
                    return kinds.pop()
            if "mask" in node.id.lower() and not seen:
                return "mask"
        if isinstance(node, ast.Attribute) and "mask" in node.attr.lower():
            return "mask"
        return None


def walk_scope(function):
    """Every node of a function, without the functions inside it."""
    todo = list(ast.iter_child_nodes(function))
    while todo:
        node = todo.pop()
        yield node
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.Lambda)):
            todo.extend(ast.iter_child_nodes(node))


def is_number(node):
    if isinstance(node, ast.UnaryOp):
        return is_number(node.operand)
    if isinstance(node, ast.Constant):
        return isinstance(node.value, (int, float, complex, bool))
    return isinstance(node, ast.Attribute) and node.attr in ("nan", "inf", "pi", "eps", "tiny")


def survey(root):
    counts = {k: Counter() for k in ("mask", "mask_read", "mask_write", "mask_update", "ints", "ints_read",
                                     "ints_write", "two_arrays", "ellipsis", "functions")}
    examples = {}
    files = 0
    for folder, _, names in os.walk(root):
        if any(part in folder for part in ("/tests", "/_build", "/doc", "/benchmarks", "/externals", "/_lib/array_api", "/_external")):
            continue
        for name in sorted(names):
            path = os.path.join(folder, name)
            if not name.endswith(".py"):
                continue
            text = open(path, encoding="utf8", errors="replace").read()
            if "numpy" not in text and "array_namespace" not in text:
                continue
            tree = ast.parse(text)
            files += 1
            lines = text.split("\n")
            parents = {child: node for node in ast.walk(tree) for child in ast.iter_child_nodes(node)}

            def keep(group, key, node):
                counts[group][key] += 1
                found = examples.setdefault(group + ": " + key, [])
                statement = node
                while not isinstance(statement, ast.stmt):
                    statement = parents[statement]
                if len(found) < 8 and statement.lineno == statement.end_lineno:
                    found.append({"file": os.path.relpath(path, root), "line": node.lineno,
                                  "code": lines[node.lineno - 1].strip()})

            functions = [tree] + [n for n in ast.walk(tree) if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef, ast.Lambda))]
            for function in functions:
                scope = Scope(function)
                for node in walk_scope(function):
                    if isinstance(node, ast.Call):
                        what = called(node)
                        if what == "where":
                            keep("functions", f"where(...) with {len(node.args)} argument" + ("s" if len(node.args) > 1 else ""), node)
                        elif what in ("take", "take_along_axis", "compress", "putmask", "place", "ix_", "nonzero",
                                      "flatnonzero", "apply_where", "put_along_axis", "boolean_mask"):
                            keep("functions", what + "(...)", node)
                        elif what == "at" and isinstance(node.func, ast.Attribute) and isinstance(node.func.value, ast.Name) and node.func.value.id == "xpx":
                            up = parents.get(node)
                            index = up.slice if isinstance(up, ast.Subscript) else node.args[1] if len(node.args) > 1 else None
                            kind = scope.kind(index) if index is not None else None
                            keep("functions", "xpx.at(x)[...]", node)
                            if kind == "mask":
                                keep("functions", "xpx.at(x)[mask]", node)
                    if not isinstance(node, ast.Subscript):
                        continue
                    index = node.slice
                    parts = index.elts if isinstance(index, ast.Tuple) else [index]
                    if any(isinstance(p, ast.Constant) and p.value is Ellipsis for p in parts):
                        dots = [isinstance(p, ast.Constant) and p.value is Ellipsis for p in parts].index(True)
                        where = ("alone, `a[...]`" if len(parts) == 1 else "first, `a[..., 0]`" if dots == 0
                                 else "last, `a[0, ...]`" if dots == len(parts) - 1 else "in the middle, `a[0, ..., 0]`")
                        keep("ellipsis", where, node)
                    kinds = [scope.kind(p) for p in parts]
                    if "mask" not in kinds and "ints" not in kinds:
                        continue
                    # a list of names or of strings indexes a table, a Name in a type hint is not an array
                    parent = parents.get(node)
                    write = isinstance(node.ctx, ast.Store)
                    update = write and isinstance(parent, ast.AugAssign)
                    # xpx.at(x)[m].set(v) is how SciPy writes `x[m] = v` for libraries whose
                    # arrays cannot be written to
                    at = called(node.value) == "at" and isinstance(parent, ast.Attribute)
                    if at:
                        write, update = True, parent.attr != "set"
                    arrays = sum(k is not None for k in kinds)
                    if arrays > 1:
                        spread = any(isinstance(p, ast.Slice) or (isinstance(p, ast.Constant) and p.value is Ellipsis) for p in parts)
                        both = "two masks" if kinds.count("mask") > 1 else "a mask and integers" if "mask" in kinds else "arrays of integers"
                        keep("two_arrays", both + (", and a slice" if spread else ""), node)
                    group = "mask" if "mask" in kinds else "ints"
                    others = [p for p, k in zip(parts, kinds) if k is None]
                    if len(parts) == 1:
                        place = "alone, `a[m]`"
                    elif arrays > 1:
                        place = "beside another array"
                    elif all(isinstance(p, ast.Slice) or (isinstance(p, ast.Constant) and p.value in (Ellipsis, None)) for p in others):
                        place = "first, before whole axes or ranges, `a[m, :]`" if kinds[0] else "after whole axes or ranges, `a[:, m]`"
                    elif any(isinstance(p, ast.Slice) or (isinstance(p, ast.Constant) and p.value is Ellipsis) for p in others):
                        place = "with a number and a slice"
                    else:
                        place = "with a number, `a[m, 0]`"
                    keep(group, place, node)
                    if group == "ints":
                        keep("ints", "read" if not write else "written", node)
                        if write:
                            keep("ints_write", "updated, `a[i] += x`" if update else "written, `a[i] = x`", node)
                        continue
                    this = ast.unparse(index)
                    if at:
                        call = parents.get(parent)
                        value = call.args[0] if isinstance(call, ast.Call) and call.args else None
                        keep("mask", "updated, `a[m] += x`" if update else "written, `a[m] = x`", node)
                        keep("mask", "... of which written as `xpx.at(a)[m]`", node)
                    elif update:
                        value = parent.value
                        keep("mask", "updated, `a[m] += x`", node)
                    elif write:
                        value = parent.value if isinstance(parent, ast.Assign) else None
                        keep("mask", "written, `a[m] = x`", node)
                    if write:
                        again = value is not None and any(isinstance(n, ast.Subscript) and ast.unparse(n.slice) == this for n in ast.walk(value))
                        key = ("a number, `a[m] = 0`" if value is not None and is_number(value)
                               else "something read through the same mask, `a[m] = f(b[m])`" if again
                               else "anything else")
                        keep("mask_update" if update else "mask_write", key, node)
                        continue
                    keep("mask", "read, `a[m]`", node)
                    # what becomes of the items read
                    up, below = parent, node
                    while isinstance(up, (ast.BinOp, ast.UnaryOp)):
                        up, below = parents.get(up), up
                    statement = node
                    while not isinstance(statement, ast.stmt):
                        statement = parents[statement]
                    target = statement.targets[0] if isinstance(statement, ast.Assign) else getattr(statement, "target", None)
                    back = isinstance(target, ast.Subscript) and ast.unparse(target.slice) == this
                    folded = (isinstance(up, ast.Attribute) and up.attr in REDUCTIONS) or (called(up) in REDUCTIONS and below in up.args)
                    key = ("written back through the same mask" if back
                           else "folded to a number at once, `sum(a[m])`" if folded
                           else "kept, as a shorter array")
                    keep("mask_read", key, node)
    return {"files": files, **{k: dict(v.most_common()) for k, v in counts.items()}, "examples": examples}


def commit(root):
    return subprocess.run(["git", "-C", root, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()


if __name__ == "__main__":
    out = {"about": "How scikit-learn and SciPy index with masks, arrays of integers and the ellipsis, counted from their source by usage.py."}
    for name, root, package in (("scikit-learn", sys.argv[1], "sklearn"), ("SciPy", sys.argv[2], "scipy")):
        out[name] = survey(os.path.join(root, package))
        out[name]["commit"] = commit(root)
    json.dump(out, sys.stdout, indent=1)
