# Times the builds of small.nim, the numbers of the post *What a first build costs*, and writes builds.json beside itself:
#
#   python3 measure.py BEFORE NOW     two checkouts of nimarray: v0.1.2, and the one with the library
#   python3 measure.py BEFORE NOW files      only the C files, one by one, kept beside what builds.json has
#
# Each build is run three times and the middle one is kept. Nothing else should be running. About ten minutes.
import json, os, platform, re, shutil, statistics, subprocess, sys, tempfile, time
from pathlib import Path

here = Path(__file__).resolve().parent
before, now = (Path(p).resolve() for p in sys.argv[1:3])
work = Path(tempfile.mkdtemp())
TIMES = 3


def run(command, **more):
    start = time.perf_counter()
    done = subprocess.run(command, shell=isinstance(command, str), capture_output=True, text=True, **more)
    if done.returncode:
        sys.exit(f"ERROR {command}\n{done.stdout}{done.stderr}")
    return time.perf_counter() - start


def middle(xs):
    return round(statistics.median(xs), 2)


def nim(root, name, *flags):
    """A first build, then one after an edit; and the size of the program without its symbols."""
    first, edit = [], []
    program = work / "small.nim"
    out = work / name
    command = ["nim", "c", "--hints:off", "--warnings:off", "--skipParentCfg:on", f"--path:{root}/src",
               f"--nimcache:{work}/cache-{name}", f"-o:{out}", *flags, str(program)]
    for k in range(TIMES):
        shutil.rmtree(work / f"cache-{name}", ignore_errors=True)
        shutil.copy(here / "small.nim", program)
        first.append(run(command))
        with program.open("a") as f:
            f.write(f"echo {k}\n")
        edit.append(run(command))
    run(["strip", str(out)])
    run([str(out)])
    answer = dict(first=middle(first), edit=middle(edit), size=out.stat().st_size)
    print(name, answer, flush=True)
    return answer


def nimony(root, name, *flags):
    """The same on Nimony. With nimarrayStop a program needs no `try` around what can fail."""
    first, edit = [], []
    folder = work / f"nimony-{name}"
    for k in range(TIMES):
        shutil.rmtree(folder, ignore_errors=True)
        folder.mkdir()
        shutil.copy(here / "small.nim", folder / "small.nim")
        command = ["nimony", "c", "-d:nimarrayStop", *flags, f"--path:{root}/src", "small.nim"]
        first.append(run(command, cwd=folder))
        with (folder / "small.nim").open("a") as f:
            f.write(f"echo {k}\n")
        edit.append(run(command, cwd=folder))
    answer = dict(first=middle(first), edit=middle(edit))
    print("nimony", name, answer, flush=True)
    return answer


def written(root):
    """Nim's own part of a first build: it writes the C and stops."""
    shutil.rmtree(work / "only", ignore_errors=True)
    shutil.copy(here / "small.nim", work / "small.nim")
    return run(["nim", "c", "--compileOnly", "--hints:off", "--warnings:off", "--skipParentCfg:on", "-d:release", f"--path:{root}/src",
                f"--nimcache:{work}/only", str(work / "small.nim")])


def files(root, *others):
    """The C compiler alone, a file at a time: its time and its machine code. `others` replace the level -O3."""
    written(root)
    cache = work / "only"
    steps = json.loads(next(cache.glob("*.json")).read_text())["compile"]
    answer = {}
    for path, command in steps:
        file = Path(path).name.removesuffix(".nim.c").replace("@s", "/").replace("@p", "")
        file = re.sub(r"^@m|^.*nimarray/|@@", "", file)
        times = {}
        for level in ("-O3", *others) if "backends/cpu" == file or not others else ("-O3",):
            if level != "-O3" and file != "backends/cpu":
                continue
            c = command.replace(" -O3 ", f" {level} ")
            times[level] = middle([run(c) for _ in range(1 if others else TIMES)])
        obj = path + ".o"
        text = int(subprocess.run(["size", obj], capture_output=True, text=True).stdout.splitlines()[1].split()[0])
        answer[file] = dict(seconds=times["-O3"], text=text, source=os.path.getsize(path), levels=times)
    return dict(sorted(answer.items(), key=lambda x: -x[1]["seconds"]))


def library(*flags):
    took, out = [], work / ("library" + "".join(flags))
    tool = work / "tool"
    run(["nim", "c", "--hints:off", f"-o:{tool}", str(now / "tools/library.nim")])
    for _ in range(TIMES):
        shutil.rmtree(out, ignore_errors=True)
        took.append(run([str(tool), f"--out:{out}", *flags]))
    lib = out / "libnimarray.a"
    zipped = len(subprocess.run(["gzip", "-c", str(lib)], capture_output=True).stdout)
    answer = dict(seconds=middle(took), size=lib.stat().st_size, zipped=zipped)
    print("library", *flags, answer, flush=True)
    return lib, answer


if sys.argv[3:] == ["files"]:
    result = json.loads((here / "builds.json").read_text())
    result["files before"] = files(before, "-O3 -fno-tree-vectorize", "-O2", "-O1", "-O0")
    result["files now"] = files(now)
    (here / "builds.json").write_text(json.dumps(result, indent=1) + "\n")
    sys.exit()


def version(command):
    return subprocess.run(command, capture_output=True, text=True).stdout.splitlines()[0]


result = dict(
    about="Written by measure.py: seconds, the middle one of three, and sizes in bytes. first: with an empty cache. edit: one line of the program changed.",
    machine=dict(cores=os.cpu_count(), system=platform.system(), cc=version(["gcc", "--version"]), nim=version(["nim", "--version"]),
                 cpu=next((l.split(":")[1].strip() for l in open("/proc/cpuinfo") if "model name" in l), "")))
builds = result["builds"] = {}
builds["nimony before"] = nimony(before, "before")
builds["nimony now"] = nimony(now, "now")
builds["before release"] = nim(before, "before-release", "-d:release")
builds["before debug"] = nim(before, "before-debug")
builds["now release"] = nim(now, "now-release", "-d:release")
builds["now debug"] = nim(now, "now-debug")
builds["nim alone"] = dict(first=middle([written(now) for _ in range(TIMES)]))
result["files before"] = files(before, "-O3 -fno-tree-vectorize", "-O2", "-O1", "-O0")
result["files now"] = files(now)
lib, result["library release"] = library()
quick, result["library debug"] = library("--debug")
builds["linked release"] = nim(now, "linked-release", "-d:release", f"-d:nimarrayLibrary={lib}")
builds["linked debug"] = nim(now, "linked-debug", f"-d:nimarrayLibrary={quick}")
builds["nimony linked"] = nimony(now, "linked", f"-d:nimarrayLibrary={lib}")
(here / "builds.json").write_text(json.dumps(result, indent=1) + "\n")
shutil.rmtree(work)
