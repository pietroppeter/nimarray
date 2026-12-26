# What sparse tables cost scikit-learn: files written a second time for them, places that ask whether a table is sparse, tests about them, and entries of its
# list of changes. Run as cost.py <a checkout of scikit-learn 1.10.0>. Writes cost.json.
import json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = sys.argv[1]
# these are about answers that are mostly zeros (SparsePCA, SparseCoder, a list of losses), not about tables that come in sparse
other = re.compile(r"sparse_?pca|sparse_?coder|sparse_encode|sparse_?coding|sparse_categorical|sparsef|sparse_cg|make_sparse", re.I)
def files(folder, ends):
    for d, _, names in os.walk(os.path.join(ROOT, folder)):
        for n in sorted(names):
            if n.endswith(ends): yield os.path.join(d, n)
code = [f for f in files("sklearn", (".py", ".pyx", ".pyx.tp", ".pxd", ".pxd.tp")) if "/tests/" not in f and "/externals/" not in f]
word = re.compile(r"sparse|\bcs[rc]\b|csr_|csc_|_cs[rc]", re.I)
asks, asking_files = 0, set()
for f in code:
    s = open(f).read()
    n = len(re.findall(r"\b(?:issparse|isspmatrix\w*)\(", s))
    if n: asks += n; asking_files.add(f)
second, second_lines = [], 0
for f in code:
    if re.search(r"sparse|csr", os.path.basename(f)) and f.endswith((".pyx", ".pyx.tp", ".py")) and "_pca" not in f:
        n = sum(1 for l in open(f) if l.strip()); second.append([os.path.relpath(f, ROOT), n]); second_lines += n
compiled = [f for f in code if f.endswith((".pyx", ".pyx.tp"))]
kernels = lambda f: re.findall(r"^\s*(?:def|cdef|cpdef)\b[^\n=]*?(\w+)\(", open(f).read(), re.M)
sparse_functions = sorted({k for f in compiled for k in kernels(f) if word.search(k)})
tests = [f for f in files("sklearn", ".py") if "/tests/" in f]
all_tests = about = 0
for f in tests:
    for part in re.split(r"(?m)^(?=(?:@|def )\S)", open(f).read()):
        if re.search(r"(?m)^def test_", part):
            all_tests += 1; about += bool(re.search(r"sparse|CSR_CONTAINERS|CSC_CONTAINERS|csr_container|csc_container", other.sub("", part)))
entries = mention = fixes = sparse_fixes = 0
for f in files("doc/whats_new", ".rst"):
    if not re.search(r"v\d+\.\d+\.rst$", f): continue
    for e in re.split(r"(?m)^- (?=\|)", open(f).read())[1:]:
        e = e.split("\n\n")[0]; entries += 1; m = "sparse" in other.sub("", e).lower(); mention += m
        if e.startswith("|Fix|"): fixes += 1; sparse_fixes += m
out = {"about": "What sparse tables cost scikit-learn 1.10.0; written by cost.py", "files_of_code": len(code), "asks": asks, "files_that_ask": len(asking_files),
       "files_for_sparse": sorted(second, key=lambda x: -x[1]), "lines_for_sparse": second_lines, "compiled_functions_for_sparse": len(sparse_functions),
       "tests": all_tests, "tests_about_sparse": about, "changes": entries, "changes_about_sparse": mention, "fixes": fixes, "fixes_about_sparse": sparse_fixes}
json.dump(out, open(os.path.join(HERE, "cost.json"), "w"), indent=1); print({k: v for k, v in out.items() if k != "files_for_sparse"}); print(second)
