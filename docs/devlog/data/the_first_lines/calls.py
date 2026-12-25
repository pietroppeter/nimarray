"""How scikit-learn and SciPy make a new array in code that runs on any library: every call of a
creation function on `xp` (the library they were given), by whether it names a dtype and a device.
Tests and vendored code are left out.

    python3 calls.py <scikit-learn 1.10.0>/sklearn <scipy 1.18.1>/scipy > calls.json
"""
import ast, collections, json, os, sys

MAKERS = ("asarray", "zeros", "ones", "empty", "full", "arange", "linspace", "eye")

def calls(root):
    for folder, _, files in os.walk(root):
        if any(part in folder for part in ("/tests", "externals", "array_api_compat", "array_api_extra")):
            continue
        for name in sorted(files):
            if not name.endswith(".py"):
                continue
            tree = ast.parse(open(os.path.join(folder, name), encoding="utf-8").read())
            for n in ast.walk(tree):
                if (isinstance(n, ast.Call) and isinstance(n.func, ast.Attribute) and n.func.attr in MAKERS
                        and isinstance(n.func.value, ast.Name) and n.func.value.id == "xp"):
                    yield n.func.attr, {k.arg: ast.unparse(k.value) for k in n.keywords}, ast.unparse(n)

out = {"about": "Calls of xp.asarray, xp.zeros and the like in scikit-learn 1.10.0 and SciPy 1.18.1, "
                "by whether they name a dtype and a device. Written by calls.py.", "libraries": {}}
for title, root in zip(("scikit-learn", "SciPy"), sys.argv[1:]):
    both, device, dtype, neither = (collections.Counter() for _ in range(4))
    for maker, k, _ in calls(root):
        (both if "dtype" in k and "device" in k else device if "device" in k
         else dtype if "dtype" in k else neither)[maker] += 1
    out["libraries"][title] = {"both": both, "device": device, "dtype": dtype, "neither": neither}
print(json.dumps(out, indent=1))
