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
## A module whose doc comment starts with `Internal:` is left out. A name of it that a program
## may use is exported again by name (`export dispatch.Backend`) by a module that is in, with
## its doc comment under that line: so a name that a macro writes is documented too.
##
##   nim r tools/apidoc.nim            # prints the API as JSON
##   nim r tools/apidoc.nim --summary  # one line per module: symbols, documented, examples
##   nim r tools/apidoc.nim --check    # fails when the reference would lie (see `problems`)
##   nim r tools/apidoc.nim --write    # writes the Reference for agents under docs/api/
##
## The Reference for agents (decision 0031) is the same data as Markdown and as JSON: an index
## of one line per name (`index.md`, `index.json`) and a file per module
## (`nimarray-functions.md`, `nimarray-functions.json`), so that a reader that is a program
## takes each file whole in one fetch. The page docs/api.nim writes them when the site is built.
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

const needsAPackage = ["nimarray/backends/arraymancer"]
  ## Modules that compile only beside a package nimarray does not depend on (decision 0084): left out here, and told
  ## by hand on the page *Backends*.

proc modules*(): seq[string] =
  ## Every module of the library: `nimarray` and what is under src/nimarray/, sorted.
  result = @["nimarray"]
  var rest: seq[string]
  for f in walkDirRec(root / "src" / "nimarray"):
    if f.endsWith(".nim"):
      let module = f.relativePath(root / "src").changeFileExt("").replace('\\', '/')
      if module notin needsAPackage: rest.add module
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

func isInternal*(m: ApiModule): bool =
  ## Whether the module is not for a program: its doc comment starts with `Internal:`. Such a
  ## module is left out of the Reference. What a program may use of it is exported again, by
  ## name, by a module that is in the Reference, and documented there (`adopt`).
  for line in m.doc.splitLines:
    if line.startsWith("port-") or line.strip.len == 0: continue      # where the code comes from
    return line.startsWith("Internal:")

proc adopt(m: var ApiModule, internal: seq[ApiModule]) =
  ## A line `export module.Name` that names an internal module makes `Name` a name of this
  ## module: the signatures are the internal module's, and the doc comment is the `##` lines
  ## under the `export` line. It is how a name that a macro writes (`Backend`, `Array`) is
  ## documented where a reader looks for it. When the module already has the name (another
  ## overload, written here), the signatures are added to it.
  let lines = readFile(root / m.path).splitLines
  for i, l in lines:
    if not l.startsWith("export "): continue
    for x in l[7 .. ^1].split(","):
      let parts = x.strip.split(".")
      if parts.len != 2: continue
      for im in internal:
        if im.name.lastPathPart != parts[0]: continue
        for s in im.symbols:
          if s.name != parts[1]: continue
          var k = -1
          for n, own in m.symbols:
            if own.name == s.name and own.kind == s.kind: k = n
          if k < 0:
            m.symbols.add ApiSymbol(name: s.name, kind: s.kind, section: sectionAt(lines, i + 1))
            k = m.symbols.high
          m.symbols[k].signatures.add s.signatures
          for _ in s.signatures: m.symbols[k].lines.add i + 1
          if m.symbols[k].doc.len == 0:
            m.symbols[k].doc = docBlock(lines, i + 1)
            m.symbols[k].examples = examplesOf(m.symbols[k].doc)

proc apiReference*(): seq[ApiModule] =
  let all = modules()
  fetchJsondoc(all, sourceHash())
  var internal: seq[ApiModule]
  for name in all:
    let m = apiModule(name)
    if m.isInternal: internal.add m
    else: result.add m
  for m in result.mitems: adopt(m, internal)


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

# ------------------------------------------------------------------- the Reference for agents

func firstSentence*(doc: string): string =
  ## The first sentence of a doc comment, on one line: what an index says of a name.
  var words: seq[string]
  for line in doc.splitLines:
    # a header line (`port-of: file`, `upstream: where`) says where the code comes from, not what it is
    if words.len == 0 and (line.startsWith("port-") or line.startsWith("upstream:")): continue
    if line.strip.len == 0 or line.strip.startsWith("```"):
      if words.len == 0: continue
      break
    words.add line.strip
  let para = words.join(" ")
  for i, c in para:
    if c == '.' and (i == para.high or para[i + 1] == ' '):
      return para[0 ..< i]
  para.strip(leading = false, chars = {':', '.'})

func fileName*(module: string): string =
  ## The name of a module's files for agents, without the extension: `nimarray/backends/cpu`
  ## is `nimarray-backends-cpu`.
  module.replace('/', '-')

func moduleMarkdown*(m: ApiModule, standard: Table[string, string]): string =
  ## A module of the Reference as Markdown: its doc comment, then every exported name under its
  ## section, with its signatures and its doc comment (the examples are in it). `standard`
  ## gives, for a name of the Array API standard, the section of the standard it is in.
  result = "# " & m.name & "\n\n" & m.doc.strip & "\n\n"
  result.add "`import " & m.name & "`. Source: " & m.path & ". Part of the Reference of nimarray: [index](index.md), [llms.txt](../llms.txt).\n"
  if m.reexports.len > 0:
    result.add "\nIt also exports " & m.reexports.join(", ") & ", so importing it is enough.\n"
  if m.symbols.len == 0:
    result.add "\nIt declares no name of its own.\n"
  var section = ""
  for s in m.symbols:
    if s.section != section and s.section.len > 0:
      section = s.section
      result.add "\n## " & section & "\n"
    result.add "\n### `" & s.name & "` (" & s.kind & ")\n\n```nim\n" & s.signatures.join("\n") & "\n```\n\n" & s.doc.strip & "\n"
    if s.name in standard:
      result.add "\nIn the Array API standard: " & standard[s.name] & ".\n"

func indexMarkdown*(api: seq[ApiModule], intro: string): string =
  ## The index of the Reference as Markdown: every module with what it is, and one line per
  ## exported name, its kind and the first sentence of its doc comment.
  result = "# nimarray: Reference\n\n" & intro.strip & "\n"
  for m in api:
    result.add "\n## [" & m.name & "](" & m.name.fileName & ".md)\n\n" & m.doc.firstSentence & ".\n"
    if m.reexports.len > 0: result.add "\nIt exports " & m.reexports.join(", ") & ".\n"
    if m.symbols.len > 0: result.add "\n"
    for s in m.symbols:
      result.add "- `" & s.name & "` (" & s.kind & "): " & s.doc.firstSentence & "\n"

func indexJson*(api: seq[ApiModule]): JsonNode =
  ## The index of the Reference as data: every module, where its files are, and its names.
  result = newJArray()
  for m in api:
    var names = newJArray()
    for s in m.symbols:
      names.add %*{"name": s.name, "kind": s.kind, "summary": s.doc.firstSentence}
    result.add %*{"name": m.name, "path": m.path, "summary": m.doc.firstSentence,
                  "markdown": m.name.fileName & ".md", "json": m.name.fileName & ".json", "symbols": names}

proc writeAgentFiles*(api: seq[ApiModule], dir, intro: string, standard: Table[string, string]): seq[string] =
  ## Writes the Reference for agents into `dir` and returns the files it wrote: `index.md`,
  ## `index.json`, and a `.md` and a `.json` per module.
  createDir(dir)
  proc put(name, text: string): string =
    writeFile(dir / name, text)
    dir / name
  result.add put("index.md", indexMarkdown(api, intro))
  result.add put("index.json", $indexJson(api) & "\n")
  for m in api:
    result.add put(m.name.fileName & ".md", moduleMarkdown(m, standard))
    result.add put(m.name.fileName & ".json", $(%m) & "\n")

proc standardSections*(): Table[string, string] =
  ## The names of the Array API standard, as nimarray writes them, and the section each is in
  ## (from docs/data/coverage.json).
  let coverage = root / "docs" / "data" / "coverage.json"
  if fileExists(coverage):
    for f in parseFile(coverage)["functions"]: result[f["nim"].getStr] = f["section"].getStr

const agentIntro* = """
Every name nimarray exports, read from the source when the site is built. This file is the
index: each module with what it is, then one line per exported name. A module's own file has,
for every name, its signatures, its doc comment and a small example with what it prints; the
examples are run on every push. The same as data: [index.json](index.json), and a `.json` file
beside each module's `.md`. A program starts from `import nimarray`, which exports what a user
needs; the other modules are how the library is made.
"""

when isMainModule:
  let api = apiReference()
  if "--summary" in commandLineParams():
    for m in api:
      echo m.name.alignLeft(28), ($m.symbols.len).align(4), " symbols, ",
           ($m.symbols.countIt(it.doc.len > 0)).align(3), " documented, ",
           ($m.symbols.mapIt(it.examples.len).foldl(a + b, 0)).align(3), " examples"
  elif "--write" in commandLineParams():
    for f in writeAgentFiles(api, root / "docs" / "api", agentIntro, standardSections()):
      echo f.relativePath(root), " ", readFile(f).len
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
