## port-of: tools/apidoc.nim of tabelline (https://github.com/pietroppeter/tabelline, MIT, the same author)
## The API of nimarray as data, for the reference page (docs/api.nim), for agents, and for the
## check that keeps it honest.
##
## `nim jsondoc` gives every exported symbol of a module: its kind, its signature as Nim prints
## it, its line. The doc comments come from the source instead, as they are written (Markdown),
## because jsondoc renders them as reStructuredText. The source also gives each symbol its
## section: the `# ---- name` line above it. A ```nim fence in a doc comment is an example, and
## the ```text fence after it is what the example prints.
##
##   nim r tools/apidoc.nim            # prints the API as JSON
##   nim r tools/apidoc.nim --summary  # one line per module: symbols, documented, examples
##   nim r tools/apidoc.nim --check    # fails when the reference would lie (see `problems`)
##
## Each module is compiled once by `nim jsondoc`, and the JSON is kept in nimcache/apidoc/ until
## a source file changes. Nim 2 runs this tool and the examples; the library itself is tested on
## Nimony and on JavaScript by tests/.

import std/[os, osproc, json, strutils, sequtils, hashes, tables, algorithm]

type
  ApiExample* = object
    code*: string               ## the Nim of a ```nim fence in a doc comment
    output*: string             ## what it prints: the ```text fence right after it, or ""
    hasOutput*: bool            ## whether a ```text fence follows
  ApiSymbol* = object
    name*, kind*: string        ## kind: proc, func, template, macro, type, const, converter, iterator
    signatures*: seq[string]    ## one per overload, as Nim prints it, without the effect pragmas
    doc*: string                ## the doc comment of the first overload that has one, Markdown
    lines*: seq[int]            ## line of each overload in the module's source
    section*: string            ## the `# ---- name` line above the first overload
    examples*: seq[ApiExample]  ## the ```nim fences of the doc comment, each with the ```text after it
  ApiModule* = object
    name*, path*: string        ## path: relative to the repository root
    doc*: string                ## the module's doc comment, Markdown
    imports*: seq[string]       ## what it imports: `std/strutils`, `pkg/nimib`, `nimarray/version`
    reexports*: seq[string]     ## the modules it exports again (`export core`), written the same way
    symbols*: seq[ApiSymbol]

let root* = currentSourcePath().parentDir.parentDir

proc modules*(): seq[string] =
  ## Every module of the library: `nimarray` and what is under src/nimarray/, sorted.
  result = @["nimarray"]
  var rest: seq[string]
  for f in walkDirRec(root / "src" / "nimarray"):
    if f.endsWith(".nim"):
      rest.add f.relativePath(root / "src").changeFileExt("").replace('\\', '/')
  rest.sort()
  result.add rest

func importsOf(lines: seq[string], module: string): seq[string] =
  ## The modules named by the `import` and `from ... import` lines at the top level, written
  ## in full: `import version` in nimarray/x is `nimarray/version`.
  var stmts: seq[string]
  var i = 0
  while i < lines.len:
    let l = lines[i]
    if l.startsWith("import ") or l.startsWith("from "):
      var st = l
      while st.strip.endsWith(",") and i + 1 < lines.len:
        inc i
        st.add " " & lines[i].strip
      stmts.add st
    inc i
  let dir = if "/" in module: module.parentDir else: "nimarray"
  for st in stmts:
    var body = if st.startsWith("from "): st[5 .. ^1].split(" import ")[0] else: st[7 .. ^1]
    body = body.split(" except ")[0]
    var items: seq[string]
    let br = body.find('[')
    if br >= 0:
      let prefix = body[0 ..< br].strip
      for x in body[br + 1 ..< body.rfind(']')].split(","):
        items.add prefix & x.strip
    else:
      for x in body.split(","): items.add x.strip
    for it in items:
      let it = it.strip
      if it.len == 0: continue
      let full =
        if it.startsWith("std/") or it.startsWith("pkg/"): it
        elif it == "../nimarray": "nimarray"
        elif it.startsWith("nimarray/"): it
        elif "/" notin it: dir & "/" & it
        else: it
      if full notin result: result.add full

func reexportsOf(lines: seq[string], module: string, imports: seq[string]): seq[string] =
  ## The modules of the `export` lines at the top level, written as in `imports`.
  for l in lines:
    if l.startsWith("export "):
      for x in l[7 .. ^1].split(","):
        let x = x.strip
        if x.len == 0: continue
        var full = x
        for imp in imports:
          if imp.lastPathPart == x: full = imp
        if full notin result: result.add full

proc kindName(k: string): string = k.replace("sk", "").toLowerAscii

let cacheDir = root / "nimcache" / "apidoc"

proc sourceHash(): string =
  ## A module's JSON also depends on the modules it imports: the key is the whole of src/.
  var files: seq[string]
  for f in walkDirRec(root / "src"):
    if f.endsWith(".nim"): files.add f
  files.sort()
  var h: Hash = 0
  for f in files: h = h !& hash(readFile(f))
  $(!$h).uint64

proc cacheFile(module, key: string): string =
  cacheDir / module.replace("/", "_") & "-" & key & ".json"

proc jsondocCommand(module: string): string =
  # each module writes to a folder of its own, so several can run at once
  "nim jsondoc --hints:off --warnings:off --outdir:" & quoteShell(cacheDir / "out" / module.replace("/", "_")) &
    " " & quoteShell(root / "src" / module & ".nim")

proc fetchJsondoc(modules: seq[string], key: string) =
  ## Runs `nim jsondoc` on the modules that are not in the cache, as many at once as the
  ## machine has cores: one compilation per module is most of what this tool costs.
  var missing: seq[string]
  for m in modules:
    if not fileExists(cacheFile(m, key)): missing.add m
  if missing.len == 0: return
  createDir(cacheDir)
  discard execProcesses(missing.mapIt("cd " & quoteShell(root) & " && " & jsondocCommand(it) & " > /dev/null 2>&1"),
                        {poEvalCommand}, n = osproc.countProcessors())
  for m in missing:
    let made = cacheDir / "out" / m.replace("/", "_") / m.lastPathPart & ".json"
    if fileExists(made): moveFile(made, cacheFile(m, key))
    else:
      # run it again alone, to show what the compiler said
      let (output, code) = execCmdEx(jsondocCommand(m), workingDir = root)
      quit "nim jsondoc failed on src/" & m & ".nim (" & $code & "):\n" & output

proc jsondoc(module: string, key = sourceHash()): JsonNode =
  fetchJsondoc(@[module], key)
  parseJson(readFile(cacheFile(module, key)))

func docBlock(lines: seq[string], start: int): string =
  ## The `##` lines after line `start` (0-based): the doc comment of the declaration there. It
  ## skips the rest of the declaration (a signature can take several lines) up to the first `##`.
  var i = start
  var found: seq[string]
  # the comment starts within 12 lines of the declaration, and is as long as it is
  while i < lines.len and (found.len > 0 or i < start + 12):
    let s = lines[i].strip
    if s.startsWith("##"):
      found.add s
    elif found.len > 0:
      break
    inc i
  result = found.mapIt(if it.startsWith("## "): it[3 .. ^1] elif it == "##": "" else: it[2 .. ^1]).join("\n")

func examplesOf*(doc: string): seq[ApiExample] =
  ## The examples of a doc comment: each ```nim fence, with the ```text fence that follows it.
  let ls = doc.splitLines
  var i = 0
  while i < ls.len:
    if ls[i].strip == "```nim":
      var ex: ApiExample
      var code: seq[string]
      inc i
      while i < ls.len and ls[i].strip != "```": code.add ls[i]; inc i
      ex.code = code.join("\n")
      var k = i + 1
      while k < ls.len and ls[k].strip.len == 0: inc k
      if k < ls.len and ls[k].strip == "```text":
        var outp: seq[string]
        inc k
        while k < ls.len and ls[k].strip != "```": outp.add ls[k]; inc k
        ex.output = outp.join("\n")
        ex.hasOutput = true
        i = k
      result.add ex
    inc i

func moduleDoc(lines: seq[string]): string =
  var found: seq[string]
  for l in lines:
    if l.startsWith("##"): found.add(if l.startsWith("## "): l[3 .. ^1] elif l == "##": "" else: l[2 .. ^1])
    elif l.strip.len == 0 and found.len > 0: break
    elif l.strip.len > 0: break
  found.join("\n")

func sectionAt(lines: seq[string], line: int): string =
  ## The section of line `line` (1-based): the last `# ---- name` line above it.
  for i in countdown(min(line - 1, lines.high), 0):
    let s = lines[i]
    if s.startsWith("# ---"):
      return s.strip(chars = {'#', ' ', '-'})
  ""

func cleanSignature(code: string): string =
  ## Nim's signature without the effects it inferred (`raises`, `tags`, `forbids`, `gcsafe`):
  ## a reader needs the arguments; the effects are in the source.
  result = code
  let a = result.find("{.")
  if a < 0: return
  let b = result.find(".}", a)
  if b < 0: return
  var kept: seq[string]
  for p in result[a + 2 ..< b].split(", "):
    let p = p.strip
    if p.len == 0: continue
    if p.startsWith("raises:") or p.startsWith("tags:") or p.startsWith("forbids:") or p in ["gcsafe", "noSideEffect"]:
      continue
    kept.add p
  # a list inside a pragma (`raises: [A, B]`) was split too: only keep the pragma when no part of
  # a list is left over
  let rest = if kept.len == 0 or kept.anyIt(it.endsWith("]") or it.contains("[")): "" else: " {." & kept.join(", ") & ".}"
  result = (result[0 ..< a].strip(leading = false) & rest).strip(leading = false)
  # Nim wraps a long signature before the pragma: a lone indented line may be left empty
  result = result.splitLines.filterIt(it.strip.len > 0).join("\n")

proc apiModule*(module: string): ApiModule =
  let j = jsondoc(module)
  let path = "src" / module & ".nim"
  let lines = readFile(root / path).splitLines
  let imports = importsOf(lines, module)
  result = ApiModule(name: module, path: path, doc: moduleDoc(lines), imports: imports,
                     reexports: reexportsOf(lines, module, imports))
  var byName = initOrderedTable[string, int]()
  for e in j["entries"]:
    # an operator comes quoted and HTML-escaped: `&lt;`
    let name = e["name"].getStr.strip(chars = {'`'}).multiReplace(("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""), ("&amp;", "&"))
    let code = e["code"].getStr
    # jsondoc calls a func a proc: the signature's first word says which it is
    let first = code.split({' ', '[', '('}, 1)[0]
    let kind = if first in ["proc", "func", "template", "macro", "iterator", "converter", "method"]: first
               else: kindName(e["type"].getStr)
    let line = e["line"].getInt
    let key = kind & " " & name
    if key notin byName:
      byName[key] = result.symbols.len
      result.symbols.add ApiSymbol(name: name, kind: kind, section: sectionAt(lines, line))
    let k = byName[key]
    result.symbols[k].signatures.add cleanSignature(e["code"].getStr)
    result.symbols[k].lines.add line
    if result.symbols[k].doc.len == 0 and e{"description"}.getStr.len > 0:
      result.symbols[k].doc = docBlock(lines, line - 1)
      result.symbols[k].examples = examplesOf(result.symbols[k].doc)

proc apiReference*(): seq[ApiModule] =
  let all = modules()
  fetchJsondoc(all, sourceHash())
  for m in all: result.add apiModule(m)


# ------------------------------------------------------------------------------------ the check

const callable = ["proc", "func", "template", "macro", "iterator", "converter", "method"]

proc runExamples*(api: seq[ApiModule]): seq[string] =
  ## Runs every example of the API in one program (each in a `block`, after `import nimarray`)
  ## and returns what is wrong: an example that does not compile, or one whose output is not
  ## its ```text fence. One compilation for all of them, so the check stays cheap.
  type Where = tuple[module, name: string, ex: ApiExample]
  var all: seq[Where]
  for m in api:
    for s in m.symbols:
      for ex in s.examples: all.add (m.name, s.name, ex)
  if all.len == 0: return
  const mark = "<<<apidoc example "
  # an example of a module the entry point leaves out (nimarray/draw) starts with its own
  # `import` line: an import cannot be in a block, so those lines go to the top, once each
  var imports = @["import nimarray"]
  var body = ""
  for i, w in all:
    body.add "echo \"" & mark & $i & ">>>\"\nblock:\n"
    for l in w.ex.code.splitLines:
      if l.startsWith("import "):
        if l.strip notin imports: imports.add l.strip
      else: body.add "  " & l & "\n"
  let prog = imports.join("\n") & "\n" & body
  let dir = root / "nimcache" / "apidoc"
  createDir(dir)
  let file = dir / "examples.nim"
  writeFile(file, prog)
  let (output, code) = execCmdEx("nim r --hints:off --warnings:off --path:" & quoteShell(root / "src") &
                                 " --nimcache:" & quoteShell(dir / "examples_cache") & " " & quoteShell(file),
                                 workingDir = root)
  if code != 0:
    return @["the examples do not compile or run (" & file & "):\n" & output.strip]
  var got = newSeq[string](all.len)
  var cur = -1
  for l in output.splitLines:
    if l.startsWith(mark): cur = parseInt(l[mark.len ..< l.len - 3])
    elif cur >= 0: got[cur].add l & "\n"
  for i, w in all:
    if w.ex.hasOutput and got[i].strip != w.ex.output.strip:
      result.add w.module & ": the example of `" & w.name & "` prints\n" & got[i].strip.indent(4) &
                 "\n  and its ```text fence says\n" & w.ex.output.strip.indent(4)

proc problems*(api: seq[ApiModule]): seq[string] =
  ## What would make the reference lie or leave a reader without help:
  ## - a module without a doc comment;
  ## - an exported name without a doc comment;
  ## - a proc, func, template, macro or iterator without an example (a ```nim fence);
  ## - an example with no ```text fence after it, or one that does not print what the fence says;
  ## - a function the coverage map calls `done` that no module exports.
  var exported: seq[string]
  for m in api:
    if m.doc.strip.len == 0: result.add m.name & ": the module has no doc comment"
    for s in m.symbols:
      exported.add s.name
      if s.doc.strip.len == 0:
        result.add m.name & ": `" & s.name & "` (" & s.kind & ") has no doc comment"
      elif s.kind in callable and s.examples.len == 0:
        result.add m.name & ": `" & s.name & "` (" & s.kind & ") has no example (a ```nim fence in its doc comment)"
      for ex in s.examples:
        if not ex.hasOutput:
          result.add m.name & ": an example of `" & s.name & "` has no ```text fence after it"
  let coverage = root / "docs" / "data" / "coverage.json"
  if fileExists(coverage):
    for f in parseFile(coverage)["functions"]:
      if f["status"].getStr == "done" and f["nim"].getStr notin exported:
        result.add "the coverage map says `" & f["nim"].getStr & "` is done, and no module exports it"
  result.add runExamples(api)

when isMainModule:
  let api = apiReference()
  if "--summary" in commandLineParams():
    for m in api:
      echo m.name.alignLeft(28), ($m.symbols.len).align(4), " symbols, ",
           ($m.symbols.countIt(it.doc.len > 0)).align(3), " documented, ",
           ($m.symbols.mapIt(it.examples.len).foldl(a + b, 0)).align(3), " examples"
  elif "--check" in commandLineParams():
    let ps = problems(api)
    for p in ps: echo "ERROR ", p
    var symbols, examples = 0
    for m in api:
      symbols += m.symbols.len
      for s in m.symbols: examples += s.examples.len
    echo api.len, " modules, ", symbols, " exported names, ", examples, " examples run, ", ps.len, " problems"
    if ps.len > 0: quit 1
  else:
    echo pretty(%api)
