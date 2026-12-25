"""How long Nimony takes to compile a program, with the plugin and without, for the post *A plugin that
knows arrays*: from nothing, and again after a change to the program. Called by measure.sh with the folder
of build.sh; prints JSON, in seconds, the fastest of two (of five for the second)."""
import json, pathlib, re, shutil, subprocess, sys, time

work = pathlib.Path(sys.argv[1])
SMALL = """import nimarray
include nimarray/compat/canfail
proc line(a, b, c: Array): Array {.canFail.} = a + b * c
try: discard line(ones(@[3]), ones(@[3]), ones(@[3]))
except ArrayError as e: discard e.msg
"""
FORMULAS = "import nimarray\nimport formulas\nvar known = false\ntry: discard compute(\"none\", @[], known)\nexcept ArrayError as e: discard e.msg\n"

def compile(folder, name):
    start = time.perf_counter()
    done = subprocess.run(["nimony", "c", "-d:release", "--path:src", f"-o:{name}_out", f"{name}.nim"], cwd=folder, capture_output=True, text=True)
    if done.returncode: sys.exit("ERROR compile " + str(folder) + "\n" + done.stdout[-600:] + done.stderr[-600:])
    return time.perf_counter() - start

result = {}
for which in ("now", "asked", "always"):
    result[which] = {}
    for name, text, changed in (("small", SMALL, "small.nim"), ("everything", FORMULAS, "formulas.nim")):
        folder = work / f"compile_{which}_{name}"
        folder.mkdir()
        shutil.copytree(work / which / "src", folder / "src")
        shutil.copy(work / which / "formulas.nim", folder)
        if which == "asked": text = text.replace("import nimarray\n", "import nimarray, nimarray/oneloop\noneLoop()\n", 1)
        (folder / f"{name}.nim").write_text(text)
        first = []
        for turn in range(2):
            shutil.rmtree(folder / "nimcache", ignore_errors=True)
            first.append(compile(folder, name))
        again = []
        for turn in range(5):
            file = folder / changed
            file.write_text(re.sub(r"\nproc turn\d+\(\) = discard\n$", "", file.read_text()) + f"\nproc turn{turn}() = discard\n")
            again.append(compile(folder, name))
        result[which][name] = {"first": round(min(first), 2), "again": round(min(again), 2)}
print(json.dumps(result))
