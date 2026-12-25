## installcheck: nimarray as another project gets it, compared with NumPy.
##
##   nim r tools/installcheck.nim [--target:nim] [--target:js] [--target:nimony]
##
## 1. `nimble install` puts this checkout into a nimble directory of its own, in the system's
##    temporary folder. nimarray asks for no other package, so nimble needs no network.
## 2. The referee (tools/difftest.nim, with the values of reference/) is copied to a folder outside the
##    repository and compiled there against the installed package alone: no nim.cfg of ours, no src/.
##    So a module that is not installed, or is found only because of our settings, fails here.
## 3. On Nimony it also runs a formula in a module that asks for one loop (`oneLoop()`, decision 0062) and counts the
##    loops: its plugin has to be found in the installed package too.
## 4. It runs on each target (all three when none is named) and compares every value with NumPy's.
##
## Prints a line for each target and a summary; `ERROR ...` lines and exit code 1 when something fails.
import std/[os, osproc, strutils, parseopt]

const repoDir = currentSourcePath().parentDir.parentDir
let work = getTempDir() / "nimarray-installcheck"

proc run(cmd, dir: string): tuple[ok: bool, output: string] =
  let (output, code) = execCmdEx(cmd, workingDir = dir)
  result = (code == 0 and "ERROR" notin output, output)
  if not result.ok:
    echo "ERROR failed: ", cmd
    let lines = output.strip.splitLines
    for line in lines[max(0, lines.len - 15) .. ^1]: echo "  ", line

var targets: seq[string]
for kind, key, val in getopt():
  if kind == cmdLongOption and key == "target" and val in ["nim", "js", "nimony"]: targets.add val
  else: quit "ERROR unknown option " & key & ":" & val, 2
if targets.len == 0: targets = @["nim", "js", "nimony"]

removeDir work
createDir work

# the version is written in three places: they must agree (decision 0077)
let version = block:
  var found = ""
  for line in lines(repoDir / "nimarray.nimble"):
    if line.startsWith("version"): found = line.split('"')[1]
  found
for (file, wanted) in [("src/nimarray/version.nim", "\"" & version & "\""), ("CHANGELOG.md", "\n## " & version & " (")]:
  if wanted notin readFile(repoDir / file): quit "ERROR nimarray.nimble says " & version & " and " & file & " does not", 1

let nimbleDir = work / "nimble"
createDir nimbleDir
writeFile(nimbleDir / "packages_official.json", "[]\n")   # nimble asks for a list of packages, even to use none
if not run("nimble -y --offline --nimbleDir:" & quoteShell(nimbleDir) & " install", repoDir).ok: quit 1
var installed = ""
for kind, path in walkDir(nimbleDir / "pkgs2"):
  if kind == pcDir and path.extractFilename.startsWith("nimarray-"): installed = path
if installed.len == 0: quit "ERROR nimble installed no nimarray", 1

let user = work / "user"
createDir user / "tools"
for file in ["difftest", "referee", "conformance"]: copyFile(repoDir / "tools" / file & ".nim", user / "tools" / file & ".nim")
copyDir(repoDir / "reference" / "values", user / "reference" / "values")

let flags = " --path:" & quoteShell(installed) & " "
let nim2 = " --hints:off --warnings:off --noNimblePath --skipParentCfg --skipUserCfg --nimcache:" 
const oneLoopProgram = """
import std/[syncio, assertions]
import nimarray, nimarray/oneloop
from nimarray/compat/onepass import joinedLoops
oneLoop()

proc main() {.raises: ArrayError.} =
  let x = asarray(@[-1.0, 0.0, 1.0, 2.0])
  let y = (x - 1.0) * 2.0 + x / 4.0
  assert values(y).f[3] == 2.5
  assert joinedLoops == 1
  echo "one loop"

try: main()
except ArrayError as e: echo "ERROR ", e.msg
"""
writeFile(user / "tools" / "oneloopcheck.nim", oneLoopProgram)

var failed = 0
for target in targets:
  let cmd = case target
    of "nim": "nim c -r" & nim2 & quoteShell(work / "cache-c") & flags & "difftest.nim"
    of "js": "nim js -d:nodejs -r" & nim2 & quoteShell(work / "cache-js") & flags & "difftest.nim"
    else: "nimony c -r" & flags & "difftest.nim"
  var (ok, output) = run(cmd, user / "tools")
  if ok: echo target, ": ", output.strip.splitLines[^1]
  if ok and target == "nimony":
    let (joined, said) = run("nimony c -r -d:nimarrayCountLoops" & flags & "oneloopcheck.nim", user / "tools")
    ok = joined and "one loop" in said
    if ok: echo target, ": a formula ran as one loop"
  if ok: discard
  else: inc failed
echo "installcheck: ", installed.extractFilename.rsplit('-', 1)[0], " installed by nimble, ",
  targets.len - failed, " of ", targets.len, " targets agree with NumPy", (if failed == 0: " (ok)" else: " (FAILED)")
quit(if failed == 0: 0 else: 1)
