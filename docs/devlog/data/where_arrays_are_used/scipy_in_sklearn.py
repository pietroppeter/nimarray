# Checks two numbers the project started from: how much of SciPy scikit-learn uses, and how
# much of NumPy's own namespace the standard covers. Writes scipy_in_sklearn.json.
"""
    python3 scipy_in_sklearn.py SKLEARN_SOURCE_DIR      (with numpy, scipy installed)

SciPy's public names are read from the installed SciPy: every name in `__all__` of each public
module (the ones its documentation lists). scikit-learn's use of them is read from its source
with Python's parser: imports from scipy, and attributes reached through them. Tests are left out.
"""
import ast, importlib, json, os, sys, types
import numpy, scipy

HERE = os.path.dirname(os.path.abspath(__file__))
MODULES = ["cluster.hierarchy", "cluster.vq", "constants", "datasets", "differentiate", "fft",
           "fftpack", "integrate", "interpolate", "io", "io.arff", "io.wavfile", "linalg",
           "linalg.blas", "linalg.lapack", "linalg.interpolative", "ndimage", "odr", "optimize",
           "signal", "signal.windows", "sparse", "sparse.csgraph", "sparse.linalg", "spatial",
           "spatial.distance", "spatial.transform", "special", "stats", "stats.contingency",
           "stats.mstats", "stats.qmc", "stats.sampling"]
public = {}
for m in MODULES:
    mod = importlib.import_module("scipy." + m)
    public[m] = sorted(n for n in getattr(mod, "__all__", [])
                       if not isinstance(getattr(mod, n, None), types.ModuleType))

class Uses(ast.NodeVisitor):
    def __init__(self):
        self.alias, self.found = {}, set()     # local name -> dotted path under scipy
    def visit_Import(self, node):
        for a in node.names:
            if a.name == "scipy" or a.name.startswith("scipy."):
                self.alias[a.asname or "scipy"] = a.name[6:] if a.asname else ""
    def visit_ImportFrom(self, node):
        if node.level == 0 and node.module and (node.module == "scipy" or node.module.startswith("scipy.")):
            base = node.module[6:]
            for a in node.names:
                full = (base + "." if base else "") + a.name
                self.alias[a.asname or a.name] = full
                self.note(full)
    def note(self, dotted):
        parts = dotted.split(".")
        for cut in range(len(parts) - 1, 0, -1):
            mod, name = ".".join(parts[:cut]), parts[cut]
            if mod.startswith("_") or "._" in mod:      # a private module: find the public home
                for m, names in public.items():
                    if m.split(".")[0] == mod.split(".")[0] and name in names:
                        self.found.add((m, name)); return
            if mod in public and name in public[mod]:
                self.found.add((mod, name)); return
    def visit_Attribute(self, node):
        parts, n = [], node
        while isinstance(n, ast.Attribute):
            parts.append(n.attr); n = n.value
        if isinstance(n, ast.Name) and n.id in self.alias:
            base = self.alias[n.id]
            self.note(".".join(([base] if base else []) + parts[::-1]))
            return
        self.generic_visit(node)

u = Uses()
for base, dirs, files in os.walk(sys.argv[1]):
    dirs[:] = [d for d in dirs if d not in ("tests", "externals")]
    for f in files:
        if f.endswith(".py") and not f.startswith("test_"):
            try:
                u.visit(ast.parse(open(os.path.join(base, f), encoding="utf-8").read()))
            except SyntaxError:
                pass
        u.alias = {}

total = sum(len(v) for v in public.values())
by_module = {m: {"public": len(public[m]), "used": sorted(n for mm, n in u.found if mm == m)} for m in MODULES}
top = {}
for m, v in by_module.items():
    t = top.setdefault(m.split(".")[0], {"public": 0, "used": 0})
    t["public"] += v["public"]; t["used"] += len(v["used"])
json.dump({"about": "How much of SciPy's public interface scikit-learn's own code uses, and the size "
                    "of NumPy's main namespace. Written by scipy_in_sklearn.py.",
           "numpy": numpy.__version__, "scipy": scipy.__version__,
           "numpy_main_namespace": len(numpy.__all__),
           "scipy_public_names": total, "used_by_sklearn": len(u.found),
           "by_package": top, "by_module": by_module},
          open(os.path.join(HERE, "scipy_in_sklearn.json"), "w"), indent=1)
print(f"scikit-learn uses {len(u.found)} of {total} public names of SciPy {scipy.__version__}:",
      ", ".join(f"{k} {v['used']}/{v['public']}" for k, v in top.items()))
