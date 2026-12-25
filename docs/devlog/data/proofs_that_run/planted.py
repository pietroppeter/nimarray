"""Plants five bugs in copies of the library, one at a time, and asks three sets of tests to find each:
the tests as they were, the proofs of the lecture on small random arrays, and tests/test_identities.nim.
  python3 docs/devlog/data/proofs_that_run/planted.py      writes planted.json beside this file (two minutes)"""
import json, pathlib, shutil, subprocess, tempfile
from concurrent.futures import ThreadPoolExecutor

here = pathlib.Path(__file__).resolve().parent
root = here.parents[3]
cpu, tape, plain = "src/nimarray/backends/cpu.nim", "src/nimarray/backends/tape.nim", "src/nimarray/plain.nim"
bugs = [  # what goes wrong, from how many items on, the file, the line, and the line with the bug
    ("a matrix product takes the wrong rows", "a middle side over 64", cpu,
     "var j = p.ys[t] + start * p.yr", "var j = p.ys[t]"),
    ("a sum reads the same rows again", "8,192 numbers, in memory with gaps", cpu,
     "let start = w.i + (done + t) * g.rowStep", "let start = w.i + t * g.rowStep"),
    ("a sum reads the wrong second half", "over 128 numbers, not side by side", plain,
     "pairwiseSum(a, at + half * step, step, n - half, none)", "pairwiseSum(a, at + half, step, n - half, none)"),
    ("the largest misses the last few", "16 numbers", cpu,
     "    while k < n:\n      result = plain(theOp, result, x[i + k])", "    while k < n and n < 16:\n      result = plain(theOp, result, x[i + k])"),
    ("the tape reads its first block again", "over 1,024 numbers", tape,
     "x.add slice(given[q], 0, start, stop, 1)", "x.add slice(given[q], 0, 0, stop - start, 1)"),
]
proofs = """import ../docs/devlog/data/proofs_that_run/check
echo checkProofs(200)
"""

def finds(job):
    folder, program = job
    cache = f"--nimcache:{folder}/cache-{pathlib.Path(program).stem}"
    done = subprocess.run(["nim", "r", "--hints:off", "--warnings:off", cache, program], cwd=folder, capture_output=True, text=True)
    out = done.stdout + done.stderr
    # a bug is found by a check that fails; anything else that stops the program is a mistake here
    assert done.returncode == 0 or "AssertionDefect" in out or "ArrayError" in out, out[-2000:]
    return done.returncode != 0

with tempfile.TemporaryDirectory() as work:
    jobs = []
    for i, bug in enumerate([None] + bugs):
        folder = pathlib.Path(work) / str(i)
        for part in ["src", "tests", "reference", "tools", "formulas", "guide", "docs/data", "docs/devlog/data"]:
            shutil.copytree(root / part, folder / part, ignore=shutil.ignore_patterns("nimcache", "*.png", "*.jpg"))
        for config in [*root.glob("*.cfg"), *root.glob("*.nims")]: shutil.copy(config, folder)
        before = folder / "tests/all.nim"
        before.write_text(before.read_text().replace("import test_identities\n", ""))
        (folder / "tests/lecture.nim").write_text(proofs)
        if bug:
            text = (folder / bug[2]).read_text()
            assert bug[3] in text, bug
            (folder / bug[2]).write_text(text.replace(bug[3], bug[4], 1))
        jobs += [(folder, f"tests/{name}.nim") for name in ["all", "lecture", "test_identities"]]
    with ThreadPoolExecutor(4) as pool:
        found = list(pool.map(finds, jobs))

assert found[:3] == [False] * 3, "a test fails with no bug planted"
rows = [{"bug": b[0], "from": b[1], "before": found[3 * i + 3], "proofs": found[3 * i + 4], "identities": found[3 * i + 5]}
        for i, b in enumerate(bugs)]
about = "Which tests find a bug planted in the library. Written by planted.py."
(here / "planted.json").write_text(json.dumps({"about": about, "bugs": rows}, indent=1) + "\n")
for r in rows: print(r)
