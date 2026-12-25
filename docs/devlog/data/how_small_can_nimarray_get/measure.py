"""Builds the programs of this folder in every way the post shows, runs the crystal on the emulated processor, and writes
measured.json. Usage: python3 measure.py NIMARRAY, a checkout of nimarray. It takes about two minutes."""
import json, os, re, shutil, subprocess, sys, tempfile, pathlib
from concurrent.futures import ThreadPoolExecutor
from parts import parts
here = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[1]).resolve()
tmp = pathlib.Path(tempfile.mkdtemp())
few = tmp / "few"
shutil.copytree(root / "src", few)
subprocess.run([sys.executable, here / "few_dtypes.py", few], check=True)
size, fast, faster = ["--opt:size"], ["--opt:none", "--passC:-O2"], ["--opt:speed"]
def only(*names): return ["-d:nimarrayDtypes=" + ",".join(names)]
ints = ["int8", "int16", "int32", "int64", "uint8", "uint16", "uint32", "uint64"]
builds = {
    "nothing": ("nothing.nim", root / "src", size),
    "all": ("four_numbers.nim", root / "src", size),
    "all, -O2": ("four_numbers.nim", root / "src", fast),
    "all, -O3": ("four_numbers.nim", root / "src", faster),
    "no complex": ("four_numbers.nim", few, size + only("bool", *ints, "float32", "float64")),
    "bool, int64, floats": ("four_numbers.nim", few, size + only("bool", "int64", "float32", "float64")),
    "bool, int64, float32": ("four_numbers.nim", few, size + only("bool", "int64", "float32")),
    "float32": ("four_numbers.nim", few, size + only("float32")),
    "float32, -O2": ("four_numbers.nim", few, fast + only("float32")),
}
def build(item):
    name, (program, src, options) = item
    out = tmp / re.sub(r"\W+", "_", name)
    subprocess.run(["bash", here / "build.sh", src, here / program, out, "--parallelBuild:2", *options], check=True)
    text, data, bss = map(int, subprocess.run(["arm-none-eabi-size", out], capture_output=True, text=True).stdout.splitlines()[1].split()[:3])
    return name, {"program": text, "data": data + bss, "parts": parts(out)}
with ThreadPoolExecutor(2) as pool: sizes = dict(pool.map(build, builds.items()))
def crystal(option):
    out = tmp / ("crystal" + option.strip("-:"))
    subprocess.run(["bash", here / "build.sh", root / "src", here / "crystal_counted.nim", out, "--parallelBuild:2", *fast, option],
                   check=True, env={**os.environ, "BOARD": "board.ld"})
    said = subprocess.run(["qemu-system-arm", "-M", "mps2-an500", "-nographic", "-monitor", "none", "-serial", "none", "-semihosting-config",
        "enable=on,target=native", "-icount", "shift=0", "-kernel", out], capture_output=True, text=True, timeout=300).stdout
    return {k: float(v) for k, v in re.findall(r"(\w+) = ([\d.]+)", said)}
with ThreadPoolExecutor(2) as pool: runs = dict(zip(["float32", "float64"], pool.map(crystal, ["-d:narrow", "-d:wide"])))
def first(*command): return subprocess.run(command, capture_output=True, text=True).stdout.splitlines()[0]
commit = first("git", "-C", str(root), "rev-parse", "--short", "HEAD")
json.dump({"about": "Written by measure.py: bytes of each program on a Cortex-M7, and a crystal of 650 steps on QEMU's mps2-an500.",
           "commit": commit, "gcc": first("arm-none-eabi-gcc", "--version"), "nim": first("nim", "-v"), "qemu": first("qemu-system-arm", "--version"),
           "sizes": sizes, "crystal": runs}, open(here / "measured.json", "w"), indent=1)
print({k: v["program"] for k, v in sizes.items()}, runs)
