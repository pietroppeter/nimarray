# Reads the source of each library in libraries.json (a shallow clone of its repository) and
# writes survey.json: how much of it imports NumPy, which NumPy names it calls, whether it
# touches NumPy's C API, and whether it speaks the Array API standard or NumPy's older protocols.
"""
    python3 survey.py REPOS_DIR COUNTS_JSON

REPOS_DIR holds one shallow clone per library, named owner_repo (clone.sh makes them).
COUNTS_JSON is ../the_array_api_standard/counts.json, the names of the standard.

What is counted, per library, in its own code (tests, docs, examples and benchmarks left out):

- Python files, and how many of them import numpy;
- every use of a NumPy name through the module (`np.zeros`, `numpy.linalg.norm`,
  `from numpy import zeros`), found with Python's own parser, so comments and strings do not
  count. A name is counted once per place it is written, not per time it runs;
- compiled sources that use NumPy's C API (`cimport numpy` in Cython, `numpy/arrayobject.h`
  and friends in C and C++, `pybind11/numpy.h`, the `numpy` crate in Rust);
- lines that mention the standard (`__array_namespace__`, `array_namespace(`, `array_api_compat`,
  `array_api_extra`, and calls written as `xp.name(...)`, the convention for "whichever library
  made this array") or NumPy's own protocols (`__array_function__`, `__array_ufunc__`,
  `__array_interface__`, `__array__`, `__dlpack__`).

What this cannot see: calls on an array (`a.sum()`, `a.reshape(...)`, `a[1:]`), because the
parser does not know which variables are arrays; and code generated when the library is built.
"""
import ast, json, os, re, sys, subprocess

sys.setrecursionlimit(20000)

REPOS, COUNTS = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))
libraries = json.load(open(os.path.join(HERE, "libraries.json")))["libraries"]

SKIP_DIRS = {"tests", "test", "testing", "doc", "docs", "examples", "example", "benchmarks",
             "benchmark", "asv_bench", "tutorials", "galleries", "gallery", ".git", "node_modules",
             "third_party", "vendor", "_vendor", "externals", "extern", "caffe2", "tools", "ci",
             "scripts", "build_tools", "conftest"}

def own_files(root):
    for base, dirs, files in os.walk(root):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS and not d.startswith(".")]
        for f in files:
            if f.startswith("test_") or f.endswith("_test.py") or f in ("conftest.py", "setup.py"):
                continue
            yield os.path.join(base, f)

# ---------------------------------------------------------------------------- the standard's names
counts = json.load(open(COUNTS))
latest = counts["versions"][-1]
STANDARD = set()
for stub, sec in latest["sections"].items():
    prefix = {"linalg": "linalg.", "fft": "fft."}.get(stub, "")
    if sec["group"] in ("core", "extension", "inspection", "constants"):
        STANDARD |= {prefix + n for n in sec["names"]}
DTYPES = {"bool", "int8", "int16", "int32", "int64", "uint8", "uint16", "uint32", "uint64",
          "float32", "float64", "complex64", "complex128"}
# NumPy's older spelling -> the standard's name for the same function.
OLD_NAMES = {
    "arccos": "acos", "arccosh": "acosh", "arcsin": "asin", "arcsinh": "asinh", "arctan": "atan",
    "arctan2": "atan2", "arctanh": "atanh", "absolute": "abs", "concatenate": "concat",
    "power": "pow", "invert": "bitwise_invert", "left_shift": "bitwise_left_shift",
    "right_shift": "bitwise_right_shift", "transpose": "permute_dims", "bool_": "bool",
    "true_divide": "divide", "mod": "remainder", "array": "asarray", "asanyarray": "asarray",
    "ascontiguousarray": "asarray", "amax": "max", "amin": "min", "unique": "unique_values",
    "float_": "float64", "complex_": "complex128", "double": "float64", "single": "float32",
    "intp": "int64", "ndim": "ndim", "shape": "shape", "size": "size", "round_": "round",
    "around": "round", "row_stack": "stack", "product": "prod", "alltrue": "all",
    "sometrue": "any", "cumsum": "cumulative_sum", "cumprod": "cumulative_prod",
    "newaxis": "newaxis", "ndarray": "array object", "inf": "inf", "nan": "nan", "pi": "pi",
    "e": "e", "dtype": "dtype object", "bool8": "bool", "linalg.inv": "linalg.inv",
    "dot": "matmul / vecdot / tensordot", "swapaxes": "permute_dims", "ravel": "reshape",
    "atleast_1d": "reshape", "atleast_2d": "reshape", "vstack": "concat / stack",
    "hstack": "concat", "column_stack": "stack", "isin": "isin", "integer": "isdtype",
    "floating": "isdtype", "number": "isdtype", "issubdtype": "isdtype",
    "complexfloating": "isdtype", "signedinteger": "isdtype", "unsignedinteger": "isdtype",
    "inexact": "isdtype", "errstate": None, "nonzero": "nonzero", "float16": None,
    "linalg.norm": "linalg.vector_norm / linalg.matrix_norm", "copy": "asarray", "identity": "eye",
    "outer": "linalg.outer", "trace": "linalg.trace", "cross": "linalg.cross",
    "diagonal": "linalg.diagonal", "matrix_transpose": "matrix_transpose", "negative": "negative",
    "fabs": "abs", "fmax": "maximum", "fmin": "minimum", "float_power": "pow", "rint": "round",
    "fix": "trunc", "msort": "sort", "ptp": "max, min", "dstack": "stack", "bitwise_not": "bitwise_invert",
}

def classify(name):
    """Where a NumPy name stands against the standard."""
    if name in DTYPES:
        return "standard"                       # the thirteen dtypes are in the standard
    if name in STANDARD:
        return "standard"
    if OLD_NAMES.get(name):
        return "renamed"                        # same thing, another name, or a near equivalent
    if name.startswith("random."):
        return "random"
    return "outside"

# ------------------------------------------------------------------------------- one Python file
class Uses(ast.NodeVisitor):
    def __init__(self):
        self.modules = {}      # local alias -> dotted numpy module ("", "linalg", "random"...)
        self.direct = {}       # local name -> dotted numpy name, from `from numpy import x`
        self.names = {}        # dotted numpy name -> count
        self.imports_numpy = False

    def visit_Import(self, node):
        for a in node.names:
            if a.name == "numpy" or a.name.startswith("numpy."):
                self.imports_numpy = True
                if a.asname:
                    self.modules[a.asname] = a.name[6:]
                else:
                    self.modules["numpy"] = ""

    def visit_ImportFrom(self, node):
        # Polars imports NumPy lazily: `from polars._dependencies import numpy as np`.
        if node.module and node.module.endswith("dependencies"):
            for a in node.names:
                if a.name == "numpy":
                    self.imports_numpy = True
                    self.modules[a.asname or "numpy"] = ""
        if node.level == 0 and node.module and (node.module == "numpy" or node.module.startswith("numpy.")):
            self.imports_numpy = True
            sub = node.module[6:]
            if sub.startswith("typing"):         # annotations, not uses
                return
            for a in node.names:
                full = (sub + "." if sub else "") + a.name
                if a.name in ("linalg", "fft", "random", "ma", "testing", "lib", "typing", "polynomial", "char"):
                    self.modules[a.asname or a.name] = full
                else:
                    self.direct[a.asname or a.name] = full

    def dotted(self, node):
        parts = []
        while isinstance(node, ast.Attribute):
            parts.append(node.attr)
            node = node.value
        if isinstance(node, ast.Name):
            return node.id, parts[::-1]
        return None, None

    def visit_Attribute(self, node):
        base, parts = self.dotted(node)
        if base in self.modules:
            sub = self.modules[base]
            full = ([sub] if sub else []) + parts
            # keep "linalg.norm", "random.default_rng"; cut "zeros.__doc__" to "zeros"
            if full[0] in ("linalg", "fft", "random", "ma", "testing", "lib", "typing", "polynomial", "char"):
                name = ".".join(full[:2])
            else:
                name = full[0]
            if not (name.startswith("typing.") or name.startswith("_")):   # annotations, __version__
                self.names[name] = self.names.get(name, 0) + 1
            return                               # do not count the inner attribute again
        self.generic_visit(node)

    def visit_Name(self, node):
        if isinstance(node.ctx, ast.Load) and node.id in self.direct:
            name = self.direct[node.id]
            self.names[name] = self.names.get(name, 0) + 1

C_API = re.compile(r"cimport\s+numpy|from\s+numpy\s+cimport|numpy/(arrayobject|ndarrayobject|ndarraytypes|npy_\w+|ufuncobject)\.h"
                   r"|pybind11/numpy\.h|nanobind/ndarray\.h|use\s+numpy::|PyReadonlyArray|PyArray_")
XP_CALL = re.compile(r"\bxp\.\w+\(")
PROTOCOLS = ["__array_namespace__", "array_namespace(", "get_namespace(", "array_api_compat", "array_api_extra",
             "array_api_strict", "__array_function__", "__array_ufunc__", "__array_interface__",
             "__array__", "__dlpack__", "__cuda_array_interface__"]

def survey(lib):
    root = os.path.join(REPOS, lib["repo"].replace("/", "_"))
    if not os.path.isdir(root):
        return None
    out = {"commit": subprocess.check_output(["git", "-C", root, "log", "-1", "--format=%H %cs"], text=True).strip(),
           "py_files": 0, "py_numpy": 0, "lines": 0, "names": {}, "c_api_files": 0,
           "compiled_files": 0, "xp_calls": 0, "xp_files": 0, "protocols": {p: 0 for p in PROTOCOLS}}
    src = os.path.join(root, lib["path"]) if lib.get("path") else root
    for path in own_files(src):
        ext = os.path.splitext(path)[1]
        if ext not in (".py", ".pyx", ".pxd", ".pxi", ".c", ".h", ".cc", ".cpp", ".cxx", ".hpp", ".rs", ".tp", ".in"):
            continue
        try:
            text = open(path, encoding="utf-8", errors="replace").read()
        except OSError:
            continue
        for p in PROTOCOLS:
            out["protocols"][p] += text.count(p)
        n_xp = len(XP_CALL.findall(text))
        out["xp_calls"] += n_xp
        out["xp_files"] += n_xp > 0
        if ext == ".py":
            out["py_files"] += 1
            out["lines"] += text.count("\n")
            try:
                tree = ast.parse(text)
            except (SyntaxError, ValueError, RecursionError):
                continue
            u = Uses()
            try:
                u.visit(tree)
            except RecursionError:              # a generated file with a very deep expression
                continue
            out["py_numpy"] += u.imports_numpy
            for k, v in u.names.items():
                out["names"][k] = out["names"].get(k, 0) + v
        else:
            out["compiled_files"] += 1
            out["c_api_files"] += bool(C_API.search(text))
    by = {"standard": 0, "renamed": 0, "random": 0, "outside": 0}
    distinct = dict(by)
    for name, n in out["names"].items():
        c = classify(name)
        by[c] += n
        distinct[c] += 1
    out["uses"] = sum(out["names"].values())
    out["by_class"], out["distinct_by_class"] = by, distinct
    out["distinct_names"] = len(out["names"])
    out["names"] = dict(sorted(out["names"].items(), key=lambda kv: -kv[1]))
    return out

result = {"about": "What each library's own source does with NumPy. Written by survey.py from "
                   "shallow clones; `names` counts each place a NumPy name is written.",
          "standard": latest["version"], "libraries": {}}
for lib in libraries:
    s = survey(lib)
    if s is None:
        print("ERROR no clone of", lib["repo"])
        continue
    result["libraries"][lib["name"]] = s
    print(f'{lib["name"]:16} {s["py_numpy"]:5}/{s["py_files"]:<5} files  {s["uses"]:6} uses  '
          f'{s["distinct_names"]:4} names  C API in {s["c_api_files"]:4}  xp. {s["xp_calls"]:5} in {s["xp_files"]}')

# ------------------------------------------------------------- the names, across all libraries
# NumPy itself and the array libraries that reimplement it are left out: the question is what
# the libraries that *use* arrays ask for.
users = [l["name"] for l in libraries if l.get("role") == "user" and l["name"] in result["libraries"]]
table = {}
for name in users:
    for k, v in result["libraries"][name]["names"].items():
        t = table.setdefault(k, {"libraries": 0, "uses": 0})
        t["libraries"] += 1
        t["uses"] += v
rows = sorted(table.items(), key=lambda kv: (-kv[1]["libraries"], -kv[1]["uses"]))
result["users"] = users
result["distinct_names"] = len(rows)
result["uses_by_class"] = {c: sum(result["libraries"][u]["by_class"][c] for u in users)
                           for c in ("standard", "renamed", "random", "outside")}
# How many names are used by at least a quarter, a half, three quarters of the libraries.
result["spread"] = {}
for label, share in (("quarter", 0.25), ("half", 0.5), ("three_quarters", 0.75)):
    sel = [k for k, v in rows if v["libraries"] >= share * len(users)]
    result["spread"][label] = {"names": len(sel), **{c: sum(classify(k) == c for k in sel)
                                                      for c in ("standard", "renamed", "random", "outside")}}
# The file keeps every name used by five libraries or more, and each library's first 25.
result["names"] = [{"name": k, "libraries": v["libraries"], "uses": v["uses"], "class": classify(k),
                    "standard_name": (k if classify(k) == "standard" else OLD_NAMES.get(k))}
                   for k, v in rows if v["libraries"] >= 5]
for lib in result["libraries"].values():
    lib["names"] = dict(list(lib["names"].items())[:25])
text = json.dumps(result, indent=1)
# one line per name and per small object, so the file stays readable
text = re.sub(r"\{\n\s+([^{}\[\]]*?)\n\s+\}", lambda m: "{" + re.sub(r"\n\s+", " ", m.group(1)) + "}", text)
open(os.path.join(HERE, "survey.json"), "w").write(text)
print(len(users), "user libraries;", len(rows), "distinct names;",
      sum(1 for _, v in rows if v["libraries"] * 2 >= len(users)), "used by half or more")
