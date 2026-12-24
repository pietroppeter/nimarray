## Reference, docs/api/index.html: every name nimarray exports, with its signature, its doc
## comment and its examples, read from the source by tools/apidoc.nim when the page is built.
## Kept up to date by construction: nothing here is typed by hand, and
## `nim r tools/apidoc.nim --check` (in CI) fails when a name has no doc comment, a function has
## no example, or an example does not print what it says.
import std/[json, os, strformat, strutils, tables]
import nimib
import tabelline, tabelline/nimib
import blocks
import ../tools/apidoc

let api = apiReference()
let coverage = parseFile(docsDir / "data" / "coverage.json")

# the standard's names, as nimarray writes them, and the section each is in
var inStandard: Table[string, string]
for f in coverage["functions"]: inStandard[f["nim"].getStr] = f["section"].getStr

var nSymbols, nExamples, nStandard = 0
for m in api:
  nSymbols += m.symbols.len
  for s in m.symbols:
    nExamples += s.examples.len
    if s.name in inStandard: inc nStandard

func plural(n: int, one, many: string): string = $n & " " & (if n == 1: one else: many)

nbInit
nb.doc.filename = docsDir / "api" / "index.html"
nb.usePage(section = "Reference", cadence = "kept up to date", title = "Reference · nimarray", homeHref = "../",
           description = "Every name nimarray exports: its signature, what it does, and a small example that is run on every push.",
           markdown = "index.md")

nbTitle "Reference · kept up to date", "Reference", """
Every name nimarray exports, module by module: its signature, what it does, and a small
example with what it prints. The page is made from the source when the site is built, so it
says what the code says.
"""

nbToc

nbText: &"""
## What is here

{plural(api.len, "module", "modules")}, {plural(nSymbols, "exported name", "exported names")},
{plural(nExamples, "example", "examples")}. {nStandard} of the {coverage["functions"].len} names of the
Array API standard are exported so far; the [coverage map](../coverage/) follows the standard
name by name, this page follows the code.
"""

block:
  type Row = object
    module: string
    names, examples: int
  var rows: seq[Row]
  for m in api:
    var ex = 0
    for s in m.symbols: ex += s.examples.len
    # one column for the name and what it is: four columns do not fit a phone
    rows.add Row(module: "**" & m.name & "**: " & m.doc.splitLines[0], names: m.symbols.len, examples: ex)
  let t = tabella(rows):
    colsLabel {"module": "Module", "names": "Names", "examples": "Examples"}
    fmtMarkdown "module"
    optCssTheme()
  nbTable t

nbNote("""
Nothing on this page is typed by hand. `tools/apidoc.nim` asks the compiler for every exported
name (`nim jsondoc`) and takes the doc comment from the source. `nim r tools/apidoc.nim --check`
runs on every push and fails when a name has no doc comment, when a proc, func, template, macro
or iterator has no example, when an example does not print what it says, or when the coverage
map calls a function done and no module exports it.
""", nkDone, "How it stays true")

nbNote("""
The same Reference is served as plain files, for a coding agent or a program: an
[index in Markdown](index.md) with one line per name, a Markdown file per module (such as
[nimarray/functions](nimarray-functions.md)), and the same as JSON ([index.json](index.json)).
Each is short enough for an agent to read whole, and [llms.txt](../llms.txt) is the map that
leads to them.
""", nkInfo, "For agents: Markdown and JSON")

for m in api:
  var text = &"## `{m.name}`\n\n{m.doc}\n\n"
  text.add &"`import {m.name}`, from [{m.path}]({repoUrl}/blob/main/{m.path}).\n\n"
  if m.reexports.len > 0:
    text.add "It also exports " & m.reexports.join(", ") & ", so importing it is enough.\n\n"
  if m.symbols.len == 0:
    text.add "It declares no name of its own.\n"
  var section = ""
  for s in m.symbols:
    if s.section != section and s.section.len > 0:
      section = s.section
      text.add &"### {section}\n\n"
    text.add &"#### `{s.name}`\n\n"
    text.add "```nim\n" & s.signatures.join("\n") & "\n```\n\n"
    text.add s.doc & "\n\n"
    if s.name in inStandard:
      text.add &"In the Array API standard: *{inStandard[s.name]}* ([coverage map](../coverage/)).\n\n"
  nbText: text

nbSave
