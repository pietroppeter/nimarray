# Which decompositions, products and Fourier transforms scikit-learn's own Python calls, module by
# module: reads a checkout of scikit-learn (without its tests) and writes calls.json beside this
# file. A call counts when its name comes from numpy.linalg, scipy.linalg, scipy.sparse.linalg,
# numpy.fft or scipy.fft, by an import or through the module, or is written xp.linalg or xp.fft (the
# namespace of an array of the standard). Calls through scikit-learn's own
# helpers (randomized_svd, for one) are counted where the helper is, not where it is used.
# Run: python3 -I calls.py <checkout of scikit-learn>
import ast, collections, json, os, subprocess, sys

root = sys.argv[1]
HOMES = ("numpy.linalg", "scipy.linalg", "scipy.sparse.linalg", "numpy.fft", "scipy.fft", "xp.linalg", "xp.fft")

def dotted(node):
    parts = []
    while isinstance(node, ast.Attribute):
        parts.append(node.attr); node = node.value
    return ".".join([node.id] + parts[::-1]) if isinstance(node, ast.Name) else ""

uses, modules = collections.defaultdict(collections.Counter), collections.defaultdict(set)
files = calling = 0
for folder, dirs, names in os.walk(os.path.join(root, "sklearn")):
    dirs[:] = [d for d in dirs if d not in ("tests", "externals")]
    for name in names:
        if not name.endswith(".py") or name == "conftest.py": continue
        files += 1
        tree = ast.parse(open(os.path.join(folder, name), encoding="utf-8").read())
        alias = {}                       # the name in the file -> the full name
        for n in ast.walk(tree):
            if isinstance(n, ast.Import):
                for a in n.names: alias[a.asname or a.name.split(".")[0]] = a.name if a.asname else a.name.split(".")[0]
            elif isinstance(n, ast.ImportFrom) and n.module and n.level == 0:
                for a in n.names: alias[a.asname or a.name] = n.module + "." + a.name
        module = os.path.relpath(folder, os.path.join(root, "sklearn")).split(os.sep)[0]
        found = False
        for n in ast.walk(tree):
            if not isinstance(n, ast.Call): continue
            name_ = dotted(n.func)
            if not name_: continue
            first, _, rest = name_.partition(".")
            full = alias.get(first, "xp" if first == "xp" else "") + ("." + rest if rest else "")
            for home in HOMES:
                if full.startswith(home + ".") and full.count(".") == home.count(".") + 1:
                    what = full.rsplit(".", 1)[1]
                    uses[home][what] += 1; modules[what].add(module); found = True
        calling += found
commit = subprocess.run(["git", "-C", root, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
json.dump({"about": "The linear algebra and the Fourier transforms scikit-learn's own Python calls, written by calls.py.",
           "commit": commit, "files": files, "files_that_call": calling,
           "calls": {h: dict(c.most_common()) for h, c in uses.items()},
           "modules": {w: sorted(m) for w, m in sorted(modules.items())}},
          open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "calls.json"), "w"), indent=1)
print(files, "files,", calling, "call one of", ", ".join(HOMES))
