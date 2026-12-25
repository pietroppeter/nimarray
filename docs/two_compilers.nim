## Nim 2 and Nimony, docs/two-compilers/index.html: what we found that differs between the two
## compilers, from docs/data/two_compilers.json. Kept up to date: the pull request that finds a
## difference, or finds one gone, changes its row (AGENTS.md, Writing for two compilers).
import std/[json, os, strformat, strutils, tables]
import nimib
import tabelline, tabelline/nimib
import blocks

let findings = parseFile(docsDir / "data" / "two_compilers.json")["findings"]

const programs = "reference/differences"
var asked = 0                    # the findings that have a program
for f in findings:
  if f.hasKey("programs"): inc asked

proc program(name: string): string =
  ## A link to a program, which must hold what the two compilers answered (tools/differences.nim).
  let lines = readFile(docsDir.parentDir / programs / name & ".nim").splitLines
  doAssert lines[0].startsWith("## nim 2: ") and lines[1].startsWith("## nimony: "), name & ": no answers"
  let link = "https://github.com/pietroppeter/nimarray/blob/main/" & programs & "/" & name & ".nim"
  &"[{name}.nim]({link})"

nbInit
nb.doc.filename = docsDir / "two-compilers" / "index.html"
nb.usePage(section = "Nim 2 and Nimony", cadence = "kept up to date", title = "Nim 2 and Nimony · nimarray", homeHref = "../",
           description = "What nimarray found that differs between Nim 2 and Nimony, and what it does about each.")

nbTitle "Nim 2 and Nimony · kept up to date", "Nim 2 and Nimony", """
nimarray is one source for two compilers. This page keeps every difference we met between
them, what the library does about it, and how it was checked. Both compilers move, Nimony
every day: a finding is true for the pin in the footer, and is checked again when the pin moves.
Most have a small program that asks both compilers, so checking them again takes a minute.
"""

nbToc

nbText: &"""
## The findings

{findings.len} so far. Each says how it was checked, and in which step: *here, at the pin* is the pin
of that day. {asked} of them name a program of
`{programs}/`: a few lines that show the one thing, with what each compiler answered written
at their top. `nim r tools/differences.nim` asks both again and says what changed: they hold for the
versions in the footer. The others were not asked again since their date.
"""

block:
  var areas: seq[string]
  var byArea: Table[string, seq[JsonNode]]
  for f in findings:
    let a = f["area"].getStr
    if a notin byArea: areas.add a
    byArea.mgetOrPut(a, @[]).add f
  for a in areas:
    nbText: "### " & a & "\n"
    type Row = object
      what, how: string
    var rows: seq[Row]
    for f in byArea[a]:
      var how = "**Nim 2.** " & f["nim2"].getStr
      if f["nimony"].getStr.len > 0: how.add "<br>**Nimony.** " & f["nimony"].getStr
      how.add "<br>**What we do.** " & f["do"].getStr & "<br>*Checked:* " & f["checked"].getStr
      if f.hasKey("programs"):
        var links: seq[string]
        for name in f["programs"]: links.add program(name.getStr)
        how.add "<br>*Ask again:* " & links.join(", ")
      rows.add Row(what: f["title"].getStr, how: how)
    let t = tabella(rows):
      colsLabel {"what": "what", "how": "on each compiler, and what we do"}
      fmtMarkdown "what"
      fmtMarkdown "how"
      colsWidth {"what": "7.5em"}
      optCssTheme()
    nbTable t

nbText: """
## `concept of`, closer

A concept can inherit another: `Ring = concept of Addable` should ask for everything `Addable`
asks, plus its own requirements. Here `M` can multiply and cannot add, so it is not a `Ring`.
"""

nbText: """
```nim
type
  Addable = concept
    proc `+`(a, b: Self): Self
  Ring = concept of Addable
    proc `*`(a, b: Self): Self
  M = object
    v: int
proc `*`(a, b: M): M = M(v: a.v * b.v)
proc twice[T: Ring](x: T): T = x * x
echo twice(M(v: 3)).v
```
"""

nbNote("""
Nimony refuses it: *M does not match constraint Ring*. That is the right answer.
""", nkNim, "Nimony at the pin")

nbNote("""
Nim 2.4.4 compiles it and prints 9: it reads `of Addable` and does not check it. When `Ring`
lists both requirements itself, Nim 2.4.4 refuses `M` too. So on Nim 2 a concept written with
`concept of` is weaker than it looks, silently.
""", nkWarning, "Nim 2.4.4")

nbText: """
Using `concept of` on Nimony and the spelled-out form on Nim 2, under `when defined(nimony)`,
does compile on both. nimarray does not do it for now: it would be two definitions of each
concept that must stay equal, and the spelled-out one already works on both.

## Keeping this page

- A pull request that meets a difference adds a row to `docs/data/two_compilers.json`, with
  how it was checked, and a program to `reference/differences/` that shows it.
- When the pin moves, the programs are run again (decision 0081). A difference that is gone is
  removed, with its program and what the library did about it, and a line in the post of that step.
- What we find about the compilers stays here and in the devlog: nimarray opens no issues on
  other projects. The differences that cost us code, and could change there, are also on
  [Upstream debt](../upstream/).
"""

nbSave
