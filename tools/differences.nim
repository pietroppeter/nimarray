## Where Nim 2 and Nimony differ, asked of the two compilers themselves: every program of
## `reference/differences/` is compiled and run by both, and what each of them says is compared with
## what the program's first lines say it said the last time. A new pin is checked with it: what
## changed is printed, and the row of the page *Nim 2 and Nimony* that names the program follows.
##
##   nim r tools/differences.nim                 every program, on both compilers
##   nim r tools/differences.nim globals echo    only these
##   nim r tools/differences.nim --update        writes the answers into the programs
##
## Nimony is `$NIMONY_HOME/bin/nimony` (default ~/.local/nimony), so that a newer one can be asked
## before the pin moves. A program is small and shows one thing. `parts/` holds the modules and the
## plugins that some of them import.
import std/[algorithm, os, osproc, parseopt, strformat, strutils]

const root = currentSourcePath().parentDir.parentDir
let programs = root / "reference" / "differences"

type Compiler = enum cNim = "nim 2", cNimony = "nimony"

proc command(c: Compiler; file: string): string =
  case c
  of cNim: "nim c -r --hints:off --warnings:off --nimcache:cache_nim --out:program_nim " & file
  of cNimony:
    let home = getEnv("NIMONY_HOME", getHomeDir() / ".local" / "nimony")
    quoteShell(home / "bin" / "nimony") & " c -r " & file

proc said(c: Compiler; name, folder: string): string =
  ## What the program printed, or `refused: ` and the first error. One line.
  let (output, code) = execCmdEx("timeout 300 " & command(c, name & ".nim"), workingDir = folder)
  var lines: seq[string]
  for line in output.splitLines:
    if line.strip.len > 0: lines.add line.strip
  if code == 0: return "prints " & lines.join(" | ")
  for i, line in lines:
    let at = line.find("Error: ")
    if at >= 0:
      # the names of the generated files, and the paths of this machine, change from run to run
      var message = line[at + 7 .. ^1]
      message = message.split(" [pass --verbose")[0].split(" [in code expanded")[0]
      # Nimony says what did not match on a line of its own
      for more in lines[i + 1 .. ^1]:
        if message.startsWith("Type mismatch") and more.startsWith("[1] "):
          message = "Type mismatch: " & more[4 .. ^1].split(" (declared in ")[0]
      return "refused: " & message.multiReplace((folder & "/", ""), (getHomeDir(), "~/"))
  for line in lines:
    if "cannot open" in line: return "refused: " & line[line.find("cannot open") .. ^1]
  result = &"failed with code {code}"

proc recorded(text: string; c: Compiler): string =
  for line in text.splitLines:
    if line.startsWith(&"## {c}: "): return line[len(&"## {c}: ") .. ^1]

proc withAnswers(text: string; answers: array[Compiler, string]): string =
  var rest: seq[string]
  for line in text.splitLines:
    if not (line.startsWith("## nim 2: ") or line.startsWith("## nimony: ")): rest.add line
  &"## {cNim}: {answers[cNim]}\n## {cNimony}: {answers[cNimony]}\n" & rest.join("\n")

var
  wanted: seq[string]
  update = false
for kind, key, _ in getopt():
  case kind
  of cmdArgument: wanted.add key
  of cmdLongOption, cmdShortOption:
    if key == "update": update = true
    else: quit("ERROR unknown option " & key & ": --update, or the names of programs")
  of cmdEnd: discard

if wanted.len == 0:
  for path in walkFiles(programs / "*.nim"): wanted.add path.splitFile.name
wanted.sort

# a folder of its own: Nimony keeps its files beside the program
let folder = getTempDir() / &"nimarray_differences_{getCurrentProcessId()}"
copyDir(programs, folder)
var changed, same = 0
for name in wanted:
  let path = programs / name & ".nim"
  if not fileExists(path): quit("ERROR no program " & name & " in reference/differences")
  let text = readFile(path)
  var answers: array[Compiler, string]
  for c in Compiler:
    answers[c] = said(c, name, folder)
    let before = recorded(text, c)
    if before == answers[c]: inc same
    else:
      inc changed
      echo &"{(if update: \"CHANGED\" else: \"ERROR\")} {name}, {c}\n  was {before}\n  now {answers[c]}"
  if update: writeFile(path, withAnswers(text, answers))
removeDir(folder)
echo &"{wanted.len} programs: {same} answers as recorded, {changed} changed"
if changed > 0 and not update: quit(1)
