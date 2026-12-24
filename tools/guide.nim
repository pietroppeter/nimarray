## The examples of the user guide (`guide/*.nim`), run on the three targets.
##
##   nim r tools/guide.nim                 runs every example on Nim, on JavaScript and on Nimony
##   nim r tools/guide.nim --target:nim    on one target (`nim`, `js`, `nimony`; may be repeated)
##   nim r tools/guide.nim --update        rewrites what each example prints (`guide/*.txt`), from Nim
##
## A file of `guide/` is a program a user could type: `import nimarray`, then code. A line
## `# ---- name` starts an example, which ends at the next such line; what comes before the
## first is shared by the examples of the file. Beside it, `<file>.txt` holds what each
## example prints, under the same lines. A file whose first line is `## whole program` is one
## example, compiled exactly as it is.
##
## The check puts every file in one program, each file a procedure, compiles it for a target,
## runs it and compares what each example printed with the `.txt`. The page *User guide*
## (`docs/guide.nim`) shows the same examples and the same texts, and carries the same
## program compiled for a browser (`browserProgram`), so a reader can run them where they read.
import std/[os, osproc, strutils, algorithm, tables, sequtils]

const root = currentSourcePath().parentDir.parentDir
const guideDir = root / "guide"
const mark = "# ---- "
const wholeMark = "## whole program"
const printedMark = "#### "   # what the check's program prints before each example

type
  Example* = object
    ## One example of the guide: its code as the page shows it, and what it prints.
    file*, name*: string
    code*: string
    printed*: string
  GuideFile* = object
    ## A file of `guide/`: what it says of itself, what its examples share, and the examples.
    name*, about*: string
    whole*: bool
    imports*: seq[string]
    shared*: string
    examples*: seq[Example]

func id*(e: Example): string = e.file & "/" & e.name
  ## An example's name in the guide: `brackets/ranges`.

func trimmed(lines: seq[string]): string =
  ## The lines without the empty ones at either end.
  var a = 0
  var b = lines.high
  while a <= b and lines[a].strip.len == 0: inc a
  while b >= a and lines[b].strip.len == 0: dec b
  if a > b: "" else: lines[a .. b].join("\n")

proc readPrinted(path: string): Table[string, string] =
  ## What each example of a file prints, from its `.txt`.
  if not fileExists(path): return
  var name = ""
  var lines: seq[string]
  for line in readFile(path).splitLines:
    if line.startsWith(mark):
      if name.len > 0: result[name] = lines.join("\n").strip(leading = false)
      name = line[mark.len .. ^1].strip
      lines = @[]
    else: lines.add line
  if name.len > 0: result[name] = lines.join("\n").strip(leading = false)

proc readGuideFile(path: string): GuideFile =
  result.name = path.extractFilename.changeFileExt("")
  let lines = readFile(path).splitLines
  let printed = readPrinted(path.changeFileExt("txt"))
  result.whole = lines.len > 0 and lines[0].strip == wholeMark
  var about: seq[string]
  var i = if result.whole: 1 else: 0
  while i < lines.len and lines[i].startsWith("##"):
    about.add lines[i][2 .. ^1].strip
    inc i
  result.about = about.join(" ")
  if result.whole:
    result.examples.add Example(file: result.name, name: "program", code: trimmed(lines[i .. ^1]),
                                printed: printed.getOrDefault("program"))
    return
  var shared: seq[string]
  var current: seq[string]
  var name = ""
  template close() =
    if name.len > 0:
      result.examples.add Example(file: result.name, name: name, code: trimmed(current),
                                  printed: printed.getOrDefault(name))
  for line in lines[i .. ^1]:
    if line.startsWith(mark):
      close()
      name = line[mark.len .. ^1].strip
      current = @[]
    elif name.len == 0:
      if line.startsWith("import "): result.imports.add line.strip
      else: shared.add line
    else: current.add line
  close()
  result.shared = trimmed(shared)

proc guideFiles*(): seq[GuideFile] =
  ## Every file of `guide/`, sorted by name.
  var paths: seq[string]
  for kind, path in walkDir(guideDir):
    if kind == pcFile and path.endsWith(".nim"): paths.add path
  paths.sort()
  for p in paths: result.add readGuideFile(p)

proc guideExamples*(): OrderedTable[string, Example] =
  ## Every example of the guide, by its name (`brackets/ranges`).
  for f in guideFiles():
    for e in f.examples: result[e.id] = e

func indented(text: string, by = 2): string =
  text.splitLines.mapIt(if it.strip.len == 0: "" else: repeat(' ', by) & it).join("\n")

func procName(file: string): string = "guide_" & file.replace('-', '_')

func fileProcs(files: seq[GuideFile], announce: string): string =
  ## The imports of every file, then each file as a procedure that announces each example
  ## before running it (`announce` is the call that does it, given the example's name).
  var imports = @["import nimarray"]
  for f in files:
    if f.whole: continue
    for line in f.imports:
      if line notin imports: imports.add line
  result = "when defined(nimony):\n  import std/syncio\n" & imports.join("\n") &
    "\ninclude nimarray/compat/canfail\n"
  for f in files:
    if f.whole: continue
    result.add "\nproc " & procName(f.name) & "() {.canFail.} =\n"
    if f.shared.len > 0: result.add indented(f.shared) & "\n"
    for e in f.examples:
      result.add "  " & announce & "(\"" & e.id & "\")\n" & indented(e.code) & "\n"

proc checkProgram*(files: seq[GuideFile]): string =
  ## The program the check compiles: every file a procedure, each example announced by a line.
  result = fileProcs(files, "announce")
  result = result.replace("include nimarray/compat/canfail\n",
    "include nimarray/compat/canfail\n\nproc announce(name: string) =\n  echo \"" & printedMark & "\", name\n")
  for f in files:
    if f.whole: continue
    result.add "\ntry:\n  " & procName(f.name) & "()\nexcept ArrayError as e:\n  echo \"FAILED: \", e.msg\n"

func nimText(s: string): string =
  ## `s` as a Nim string literal.
  result = "\""
  for c in s:
    case c
    of '"': result.add "\\\""
    of '\\': result.add "\\\\"
    of '\n': result.add "\\n"
    else: result.add c
  result.add "\""

proc browserProgram*(files: seq[GuideFile]): string =
  ## The same examples as a program for a web page, to compile with `nim js`: it fills
  ## `<div class="app" data-app="guide">` with a button that runs every example in the
  ## reader's browser and says, for each, whether it printed there what the page shows.
  ## In a browser Nim's `echo` is `console.log`, which the program listens to while it runs.
  result = "import std/dom\n" & fileProcs(files.filterIt(not it.whole), "announce")
  var expected = "const expected = [\n"
  var runs = ""
  for f in files:
    if f.whole: continue
    for e in f.examples: expected.add "  (" & nimText(e.id) & ", " & nimText(e.printed) & "),\n"
    runs.add "  try:\n    " & procName(f.name) & "()\n  except ArrayError as e:\n    heard.add \"FAILED: \" & e.msg\n"
  expected.add "]\n"
  result = result.replace("include nimarray/compat/canfail\n", "include nimarray/compat/canfail\n" & """

var heard: seq[string]   # every line the examples printed, and the names between them

proc announce(name: string) =
  heard.add """ & nimText(printedMark) & """ & name

proc listen() {.importjs: "(function(){ if (!window.guideLog) { window.guideLog = console.log; } console.log = function(){ window.guideHeard(Array.prototype.join.call(arguments, '')); }; })()".}
proc stopListening() {.importjs: "(function(){ console.log = window.guideLog; })()".}
proc setHeard(f: proc (line: cstring)) {.importjs: "window.guideHeard = #".}
""")
  result.add "\n" & expected & """

proc esc(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"))

proc runAll(root: Element) =
  heard = @[]
  setHeard(proc (line: cstring) = heard.add $line)
  listen()
""" & runs & """
  stopListening()
  # what each example printed here
  var printed: seq[(string, string)]
  for line in heard:
    if line.startsWith(""" & nimText(printedMark) & """): printed.add (line[""" & $printedMark.len & """ .. ^1], "")
    elif printed.len > 0:
      if printed[^1][1].len > 0: printed[^1][1].add "\n"
      printed[^1][1].add line
  var same = 0
  var rows = ""
  for (name, text) in expected:
    var here = "(it did not run)"
    for (n, t) in printed:
      if n == name: here = t
    let ok = here == text
    if ok: inc same
    rows.add "<li class=\"" & (if ok: "same" else: "differs") & "\"><b>" & esc(name) & "</b> " &
      (if ok: "printed the same " & $text.countLines & (if text.countLines == 1: " line" else: " lines")
       else: "differs here") & "<pre>" & esc(here) & "</pre></li>"
  let verdict = if same == expected.len: "All " & $same & " examples printed in this browser what this page shows."
                else: $same & " of " & $expected.len & " examples printed in this browser what this page shows."
  root.querySelector(".app-note").innerHTML = cstring("<b>" & verdict & "</b>")
  root.querySelector(".app-legend").innerHTML = cstring(rows)

proc start() =
  for root in document.querySelectorAll(".app[data-app='guide']"):
    let r = root
    r.innerHTML = cstring("<div class=\"app-buttons\"><button type=\"button\">Run the " & $expected.len &
      " examples in this browser</button></div><p class=\"app-note\">Nothing has run yet.</p><ul class=\"app-legend guide-run\"></ul>")
    r.querySelector("button").addEventListener("click", proc (ev: Event) = runAll(r))

start()
"""
  result = result.replace("import std/dom\n", "import std/[dom, strutils]\n")

proc browserJs*(): string =
  ## `browserProgram`, compiled now with `nim js -d:release`: the script the page carries.
  let dir = getTempDir() / "nimarray_guide_browser"
  createDir dir
  writeFile(dir / "guide_browser.nim", browserProgram(guideFiles()))
  let (output, code) = execCmdEx("nim js -d:release --hints:off --warnings:off --path:" & quoteShell(root / "src") &
                                 " --out:" & quoteShell(dir / "guide_browser.js") & " guide_browser.nim", workingDir = dir)
  doAssert code == 0, "the guide's examples do not compile for a browser:\n" & output
  readFile(dir / "guide_browser.js")

# ------------------------------------------------------------------------------ running

type Target* = enum
  ## Where the examples run: Nim 2 compiled to C, Nim 2 compiled to JavaScript, Nimony.
  tNim = "nim", tJs = "js", tNimony = "nimony"

proc command(t: Target, file: string): string =
  let src = quoteShell(root / "src")
  case t
  of tNim: "nim r --hints:off --warnings:off --path:" & src & " " & file
  of tJs: "nim js -d:nodejs --hints:off --warnings:off --path:" & src & " -r " & file
  of tNimony:
    "PATH=\"${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH\" nimony c -r --path:" & src & " " & file

proc run(t: Target, dir, file: string): tuple[output: string, exitCode: int] =
  execCmdEx(command(t, file), workingDir = dir)

proc printedBy(output: string): OrderedTable[string, string] =
  ## What each example printed, from the output of the check's program.
  var name = ""
  for line in output.splitLines:
    if line.startsWith(printedMark):
      name = line[printedMark.len .. ^1]
      result[name] = ""
    elif name.len > 0:
      result[name].add line & "\n"
  for k in result.keys.toSeq: result[k] = result[k].strip(leading = false)

proc runOn*(t: Target, files: seq[GuideFile]): OrderedTable[string, string] =
  ## Runs every example on a target and gives what each printed. A file that does not
  ## compile or stops gives, for its examples, the compiler's or the program's last lines.
  let dir = getTempDir() / ("nimarray_guide_" & $t)
  createDir dir
  writeFile(dir / "guide_examples.nim", checkProgram(files))
  let (output, code) = run(t, dir, "guide_examples.nim")
  if code != 0:
    let tail = output.strip.splitLines
    let last = tail[max(0, tail.len - 12) .. ^1].join("\n")
    for f in files:
      if not f.whole:
        for e in f.examples: result[e.id] = "DID NOT RUN\n" & last
  else:
    result = printedBy(output)
  for f in files:
    if not f.whole: continue
    copyFile(guideDir / (f.name & ".nim"), dir / ("guide_whole_" & f.name & ".nim"))
    let (o, c) = run(t, dir, "guide_whole_" & f.name & ".nim")
    var lines = o.strip.splitLines
    if c == 0 and t == tNimony:
      # Nimony's compiler writes its progress before the program's own lines
      lines = lines.filterIt(not (it.startsWith("[") and "]" in it and ("nim" in it or "nif" in it)))
    result[f.examples[0].id] = (if c == 0: "" else: "DID NOT RUN\n") & lines.join("\n")

proc update(files: seq[GuideFile]) =
  let printed = runOn(tNim, files)
  for f in files:
    var text = ""
    for e in f.examples:
      text.add mark & e.name & "\n" & printed.getOrDefault(e.id) & "\n\n"
    writeFile(guideDir / (f.name & ".txt"), text.strip & "\n")
  echo "wrote what ", printed.len, " examples print, from Nim: guide/*.txt"

when isMainModule:
  var targets: seq[Target]
  var doUpdate = false
  for a in commandLineParams():
    if a == "--update": doUpdate = true
    elif a.startsWith("--target:"): targets.add parseEnum[Target](a["--target:".len .. ^1])
    else: quit("ERROR unknown option " & a & ": --update, --target:nim, --target:js, --target:nimony")
  if targets.len == 0: targets = @[tNim, tJs, tNimony]
  var files = guideFiles()
  if doUpdate:
    update(files)
    files = guideFiles()
  var problems = 0
  var count = 0
  for f in files: count += f.examples.len
  for t in targets:
    let printed = runOn(t, files)
    var notRun = false
    for f in files:
      for e in f.examples:
        let here = printed.getOrDefault(e.id, "DID NOT RUN")
        if here != e.printed:
          inc problems
          if here.startsWith("DID NOT RUN"):
            # one program holds every example: say once why it did not run
            if not notRun: echo "ERROR on ", t, ", the examples did not compile or stopped:\n", here.indent(4)
            notRun = true
            continue
          echo "ERROR on ", t, ", example ", e.id, " prints\n", here.indent(4), "\n  and guide/", f.name, ".txt says\n",
            e.printed.indent(4)
    echo "guide: ", count, " examples ran on ", t
  if problems > 0: quit("guide: " & $problems & " problems")
  echo "guide: ", count, " examples in ", files.len, " files print what guide/*.txt says, on ", targets.mapIt($it).join(", ")
