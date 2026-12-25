# What a part of nimarray brings with it when it is imported alone, and the drawing cut free of the arrays:
#   python parts.py FOLDER > ../parts.json
# Reads the import lines of src/nimarray, and writes in FOLDER a copy of the drawing that knows no Array,
# with a program that uses it (part.nim, compiled with --path:FOLDER).
import json, os, re, shutil, sys
from pathlib import Path

src = Path(__file__).resolve().parents[5] / "src/nimarray"
lines = lambda files: sum(len((src / f).read_text().splitlines()) for f in files)


def needs(file, seen):
    if file in seen: return seen
    seen.add(file)
    for found in re.finditer(r"^\s*(?:import|include|from)\s+(.+)$", (src / file).read_text(), re.M):
        # compat/[single, maths] is compat/single, compat/maths
        names = re.sub(r"([\w/]+)/\[([^\]]*)\]", lambda m: ",".join(f"{m[1]}/{n.strip()}" for n in m[2].split(",")),
                       found.group(1).split("#")[0])
        for name in re.split(r"[,\s]+", names):
            for folder in (os.path.dirname(file), ""):
                path = os.path.normpath(os.path.join(folder, name + ".nim"))
                if (src / path).exists(): needs(path, seen); break
    return seen


rows = [{"module": m, "files": len(s), "lines": lines(s)} for m in ("random.nim", "draw.nim", "dtypes.nim", "values.nim", "shapes.nim")
        for s in [needs(m, set())]]
every = [str(p.relative_to(src)) for p in src.rglob("*.nim")]

# the drawing, without the procedures that take an Array and without the backends
kept, skip = [], False
for line in (src / "draw.nim").read_text().replace("shapes, backend", "shapes").splitlines():
    if re.match(r"(proc|func|template|iterator|type|const|let|var)\b", line) or line.startswith("# ----"):
        skip = bool(re.search(r"\ba(, view)?: Array\b", line))
    if not skip: kept.append(line)
folder = Path(sys.argv[1]); files = needs("shapes.nim", set())
for f in files:
    (folder / "nimarray" / f).parent.mkdir(parents=True, exist_ok=True); shutil.copy(src / f, folder / "nimarray" / f)
(folder / "nimarray/draw.nim").write_text("\n".join(kept) + "\n")
(folder / "part.nim").write_text("""import nimarray/[draw, values]
echo drawText(Strided(memory: valuesOf(@[1, 2, 3, 4, 5, 6]), shape: @[2, 3], strides: @[3, 1], viewed: true))
""")
json.dump({"about": "What each part of nimarray brings with it, counted from its import lines by checks/parts.py. `cut` is the drawing without the procedures that take an Array.",
           "all": {"files": len(every), "lines": lines(every)}, "parts": rows,
           "cut": {"files": len(files) + 1, "lines": lines(files) + len(kept),
                   "left_out": lines(["draw.nim"]) - len(kept)}}, sys.stdout, indent=1)
print()
