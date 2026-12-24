# Counts the lines of code of the projects cloned by clone.sh, part by part, and the words of
# the Zarr specifications and the data types they name, and writes sizes.json. A line counts when it is not blank and not
# only a comment; tests and documentation folders are left out. Run: python3 sizes.py ../ref
import json, os, subprocess, sys

ref = sys.argv[1] if len(sys.argv) > 1 else "../ref"
here = os.path.dirname(os.path.abspath(__file__))
COMMENT = {".py": "#", ".jl": "#", ".rs": "//"}


def lines(path, ext):
    """Lines of code under `path` (a file or a folder) in files ending with `ext`."""
    files = []
    if os.path.isfile(path):
        files = [path]
    for root, dirs, names in os.walk(path):
        dirs[:] = [d for d in dirs if d not in ("tests", "test", "testing", "benches", "examples", "docs", "doc")]
        files += [os.path.join(root, n) for n in names if n.endswith(ext)]
    total = 0
    for f in files:
        with open(f, encoding="utf-8", errors="replace") as fh:
            for line in fh:
                s = line.strip()
                if s and not s.startswith(COMMENT[ext]):
                    total += 1
    return total


def words(path):
    total = 0
    for root, _, names in os.walk(path) if os.path.isdir(path) else [(os.path.dirname(path), [], [os.path.basename(path)])]:
        for n in names:
            if n.endswith(".rst"):
                with open(os.path.join(root, n), encoding="utf-8") as fh:
                    total += len(fh.read().split())
    return total


def commit(name):
    out = subprocess.run(["git", "-C", os.path.join(ref, name), "log", "-1", "--format=%H %cs"],
                         capture_output=True, text=True, check=True).stdout.split()
    return {"commit": out[0], "date": out[1]}


def parts(name, base, ext, top_files_as="(top level)"):
    """One entry per folder of `base`, and one for the files directly in it."""
    root = os.path.join(ref, name, base)
    result = {}
    top = 0
    for entry in sorted(os.listdir(root)):
        p = os.path.join(root, entry)
        if os.path.isdir(p):
            if entry in ("tests", "test", "testing"):
                continue
            n = lines(p, ext)
            if n:
                result[entry] = n
        elif entry.endswith(ext):
            top += lines(p, ext)
    if top:
        result[top_files_as] = top
    return result


out = {"about": "Lines of code (not blank, not only a comment; tests left out) of the projects "
                "the post Labels and chunks measures, and words of the Zarr specifications. "
                "Written by sizes.py.",
       "projects": {}}

x = parts("xarray", "xarray", ".py")
out["projects"]["xarray"] = dict(commit("xarray"), language="Python", parts=x, total=sum(x.values()),
                                 variable=lines(os.path.join(ref, "xarray/xarray/core/variable.py"), ".py"))
z = parts("zarr-python", "src/zarr", ".py")
out["projects"]["zarr-python"] = dict(commit("zarr-python"), language="Python", parts=z, total=sum(z.values()))
n = lines(os.path.join(ref, "NamedDims.jl/src"), ".jl")
out["projects"]["NamedDims.jl"] = dict(commit("NamedDims.jl"), language="Julia", total=n)
d = parts("DimensionalData.jl", "src", ".jl")
out["projects"]["DimensionalData.jl"] = dict(commit("DimensionalData.jl"), language="Julia", parts=d, total=sum(d.values()))
zj = {}
for entry in sorted(os.listdir(os.path.join(ref, "Zarr.jl"))):
    src = os.path.join(ref, "Zarr.jl", entry, "src")
    if os.path.isdir(src):
        zj[entry] = lines(src, ".jl")
zj = {name: n for name, n in zj.items() if n}
out["projects"]["Zarr.jl"] = dict(commit("Zarr.jl"), language="Julia", parts=zj, total=sum(zj.values()))
zr = {}
for entry in sorted(os.listdir(os.path.join(ref, "zarrs"))):
    src = os.path.join(ref, "zarrs", entry, "src")
    if os.path.isdir(src):
        zr[entry] = lines(src, ".rs")
out["projects"]["zarrs"] = dict(commit("zarrs"), language="Rust", parts=zr, total=sum(zr.values()),
                                note="Rust keeps unit tests inside the source files, so they are counted.")

spec = os.path.join(ref, "zarr-specs/docs")
codecs = {c: words(os.path.join(spec, "v3/codecs", c)) for c in sorted(os.listdir(os.path.join(spec, "v3/codecs")))
          if os.path.isdir(os.path.join(spec, "v3/codecs", c))}
out["spec"] = dict(commit("zarr-specs"), v2=words(os.path.join(spec, "v2/v2.0.rst")),
                   v3_core=words(os.path.join(spec, "v3/core/index.rst")), v3_codecs=codecs)
import re
with open(os.path.join(spec, "v3/data-types/index.rst"), encoding="utf-8") as fh:
    out["spec"]["v3_data_types"] = re.findall(r"^   \* - ``([a-z0-9*]+)``", fh.read(), flags=re.M)
out["standard"] = commit("array-api")

with open(os.path.join(here, "sizes.json"), "w") as fh:
    json.dump(out, fh, indent=1)
    fh.write("\n")
