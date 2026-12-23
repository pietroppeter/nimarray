"""Counts what each version of the Array API standard specifies, from the standard's own stub
files, and writes counts.json beside this script.

    git clone https://github.com/data-apis/array-api
    python3 collect.py array-api

The stubs (src/array_api_stubs/_YYYY_MM/*.py, MIT) hold one Python function per function of the
standard, so Python's own parser can list them. Nothing here is typed by hand.
"""
import ast, json, os, subprocess, sys

repo = sys.argv[1]
SECTIONS = {  # stub file -> (group, title)
    "creation_functions": ("core", "Creation"),
    "data_type_functions": ("core", "Data types"),
    "elementwise_functions": ("core", "Elementwise"),
    "indexing_functions": ("core", "Indexing"),
    "linear_algebra_functions": ("core", "Linear algebra (core)"),
    "manipulation_functions": ("core", "Manipulation"),
    "searching_functions": ("core", "Searching"),
    "set_functions": ("core", "Sets"),
    "sorting_functions": ("core", "Sorting"),
    "statistical_functions": ("core", "Statistics"),
    "utility_functions": ("core", "Utility"),
    "info": ("inspection", "Inspection"),
    "linalg": ("extension", "linalg extension"),
    "fft": ("extension", "fft extension"),
    "array_object": ("array", "Array object"),
    "constants": ("constants", "Constants"),
}

def names(path, section):
    tree = ast.parse(open(path).read())
    out = []
    for node in tree.body:
        if isinstance(node, ast.FunctionDef) and not node.name.startswith("_"):
            out.append(node.name)
        elif isinstance(node, ast.FunctionDef) and section == "info":
            out.append(node.name)
        elif isinstance(node, ast.ClassDef) and section == "array_object":
            out += [m.name for m in node.body
                    if isinstance(m, ast.FunctionDef) and m.name != "__init__"]
        elif isinstance(node, ast.Assign) and section == "constants":
            out += [t.id for t in node.targets if isinstance(t, ast.Name) and t.id != "__all__"]
    return sorted(set(out))

def git(*args):
    return subprocess.check_output(["git", "-C", repo, *args], text=True).strip()

versions = []
for folder in sorted(os.listdir(os.path.join(repo, "src", "array_api_stubs"))):
    if not folder.startswith("_20"):
        continue
    version = folder[1:].replace("_", ".")
    sections = {}
    for stub, (group, title) in SECTIONS.items():
        path = os.path.join(repo, "src", "array_api_stubs", folder, stub + ".py")
        if os.path.exists(path):
            sections[stub] = {"group": group, "title": title, "names": names(path, stub)}
    versions.append({"version": version,
                     "tagged": git("log", "-1", "--format=%cs", version),
                     "sections": sections})

def public(version):
    out = set()
    for stub, sec in version["sections"].items():
        if sec["group"] in ("array", "constants"):
            continue
        prefix = {"linalg": "linalg.", "fft": "fft."}.get(stub, "")
        out |= {prefix + n for n in sec["names"]}
    return out

for prev, cur in zip([None] + versions, versions):
    cur["added"] = sorted(public(cur) - public(prev)) if prev else []

commits = git("shortlog", "-sn", "HEAD").splitlines()
json.dump({"source": "https://github.com/data-apis/array-api",
           "commit": git("rev-parse", "HEAD"),
           "commit_date": git("log", "-1", "--format=%cs"),
           "first_commit": git("log", "--reverse", "--format=%cs").splitlines()[0],
           "first_draft_tagged": git("log", "-1", "--format=%cs", "first-published-draft"),
           "commits": len(git("log", "--format=%h").splitlines()),
           "authors": len(commits),
           "versions": versions},
          open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "counts.json"), "w"), indent=1)
