"""Bugs planted in a copy of narry, and which tool sees each. Run: python3 planted.py <repository> <lengi> <results.json>
Each bug is one small change of a source file, made alone. The same tests (three files of narry's own, or a program of PROGRAMS) then run on Nim 2 as they
are, under valgrind, with AddressSanitizer, and under lengi with --array-bounds. A tool sees
a bug when it reports an error of memory. A test that fails is not the tool's doing, and what is lost because the program then stopped is
no leak: both are written down as `test`."""
import json, os, re, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

repo, lengi, out = (os.path.abspath(p) for p in sys.argv[1:4])
buffers, numbers, cpu = "backends/cpu/buffers.nim", "compat/numbers.nim", "backends/cpu.nim"
allocate = "place = (if zeros: cast[int](allocShared0(bytes)) else: cast[int](allocShared(bytes)))"
BUGS = [
    ("none", "Nothing is changed", None, None, None),
    ("one-too-many", "A loop does one item more than there are", buffers, "      let last = k + w.n\n", "      let last = k + w.n + 1\n"),
    ("not-zeros", "New memory that should be zeros is not", numbers, allocate, "place = cast[int](allocShared(bytes))"),
    ("never-given-back", "Numbers of 8 bytes or less are never given back", numbers, "elif x.count > 0:", "elif x.count * sizeof(T) > 8:"),
    ("too-early", "A diagonal does not say that it uses the array's numbers", cpu, "  strides[n - 2] = down + across\n  result = CpuArray(buf: a.buf,",
     "  strides[n - 2] = down + across\n  proc nobody(owner: pointer) {.cdecl, raises: [].} = discard\n  var lent = a.buf\n"
     "  if a.dt == dtInt64 and not a.buf.frozen: lent = borrowedBuffer(dtInt64, cast[pointer](rowOf(a.buf.i64)), a.buf.i64.len, nobody, nil)\n  result = CpuArray(buf: lent,"),
    ("neighbour", "A diagonal starts one number too far", cpu, "a.offset + row * down + column * across", "a.offset + row * down + column * across + 1"),
]
LOST = re.compile("lost|LeakSan|error: leak")   # a report of a leak
# A bug that a test of ours names outright is shown by a program instead, as a user might write it
PROGRAMS = {"too-early": """import narry
proc corners(): Array =
  let table = reshape(arange(9), [3, 3])
  result = diagonal(table)                         # the table has no name out there, and only the diagonal needs it
proc run() =
  let d = corners()
  let other = arange(9) * 100
  echo d, " ", other[0]
run()
"""}
TESTS = ["test_shapes", "test_functions", "test_linalg"]

def run(command, folder, limit=400):
    began = time.time()
    p = subprocess.run(command, cwd=folder, shell=True, capture_output=True, text=True, errors="replace", timeout=limit)
    return p.returncode, p.stdout + p.stderr, round(time.time() - began, 1)

def first(text, *patterns):
    for p in patterns:
        m = re.search(p, text, re.M)
        if m: return m.group(0).strip()[:200]
    return text.strip().splitlines()[-1][:200] if text.strip() else ""

def ask(bug):
    name, what, file, old, new = bug
    work = tempfile.mkdtemp(prefix="planted-")
    for part in ("src", "tests", "tools", "reference", "formulas", "examples"): shutil.copytree(f"{repo}/{part}", f"{work}/{part}", ignore=shutil.ignore_patterns("nimcache", "decompositions", "differences"))
    if file:
        path = f"{work}/src/narry/{file}"
        text = open(path).read()
        assert text.count(old) >= 1, name
        open(path, "w").write(text.replace(old, new))
    with open(f"{work}/tests/three.nim", "w") as f: f.write(PROGRAMS.get(name) or "".join(f"import {t}\n" for t in TESTS))
    nim = "nim c --hints:off --warnings:off --path:src"
    answer = {"name": name, "what": what, "tools": {}}
    def built(kind, options):
        code, text, _ = run(f"{nim} --nimcache:c-{kind} {options} -o:{work}/{kind} tests/three.nim", work)
        assert code == 0, name + kind + text[-2000:]
    def say(tool, command, *patterns):
        code, text, took = run(command, work)
        stopped = re.search(r"Error: unhandled.*", text)
        memory = next((m.group(0).strip()[:200] for p in patterns if (m := re.search(p, text, re.M)) and not (stopped and LOST.search(m.group(0)))), "")
        kind = "nothing" if code == 0 else "memory" if memory else "test" if stopped else "crash"
        answer["tools"][tool] = {"kind": kind, "says": memory or (re.sub(r"/tmp/planted-\w+/", "", stopped.group(0))[:200] if stopped else first(text, r"SIGSEGV.*") if code else text.strip()[-200:] if name in PROGRAMS else ""), "seconds": took}
    built("plain", "")
    say("the tests alone", "./plain")
    built("malloc", "-d:useMalloc --debugger:native")
    say("valgrind", "valgrind -q --leak-check=full --error-exitcode=9 ./malloc", r"Invalid (read|write|free).*", r"Conditional jump.*", r"Use of uninit.*", r"[\d,]+ bytes in .* definitely lost")
    built("asan", "-d:useMalloc --debugger:native --passC:-fsanitize=address --passL:-fsanitize=address")
    say("AddressSanitizer", "./asan", r"ERROR: \w+Sanitizer: .*?( on|$)")
    say("lengi", f"{lengi} nim --leaks --array-bounds --path:src tests/three.nim", r"lengi: error: .*")
    shutil.rmtree(work)
    print(name, json.dumps(answer["tools"], indent=1), flush=True)
    return answer

only = sys.argv[4:]
with ThreadPoolExecutor(3) as pool: answers = list(pool.map(ask, [b for b in BUGS if not only or b[0] in only]))
json.dump({"about": "Bugs planted in narry's CPU backend, and what each tool said on the same three test files. Written by planted.py.",
           "bugs": answers}, open(out, "w"), indent=1)
