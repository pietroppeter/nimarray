## Upstream debt, docs/upstream/index.html: what nimarray carries and another project could have,
## from docs/data/upstream.json. Kept up to date: a pull request that works around something, or
## copies a piece, adds its item (AGENTS.md, Writing for two compilers). The build fails when an
## item names a file or a finding that is not there, and when a file of src/ marked
## `## upstream:` is in no item.
import std/[json, os, sequtils, strformat, strutils]
import nimib
import tabelline, tabelline/nimib
import blocks

const repoUrl = "https://github.com/pietroppeter/nimarray/blob/main/"
let
  data = parseFile(docsDir / "data" / "upstream.json")
  findings = parseFile(docsDir / "data" / "two_compilers.json")["findings"]
  root = docsDir.parentDir

proc finding(id: string): JsonNode =
  for f in findings:
    if f["id"].getStr == id: return f
  doAssert false, "upstream.json: no finding " & id & " in two_compilers.json"

proc programs(item: JsonNode): seq[string] =
  ## The small programs that show an item: those of its findings.
  for id in item{"findings"}.getElems:
    for p in finding(id.getStr){"programs"}.getElems: result.add p.getStr

# ---- the checks
var listed: seq[string]
var total, ready = 0
for t in data["targets"]:
  for i in t["items"]:
    let name = "upstream.json: " & i["title"].getStr
    doAssert data["kinds"].hasKey(i["kind"].getStr), name & ": unknown kind"
    doAssert data["states"].hasKey(i["state"].getStr), name & ": unknown state"
    doAssert i["state"].getStr notin ["sent", "landed"] or i{"sent"}.getStr.len > 0, name & ": sent, without its link"
    for f in i["here"]:
      doAssert fileExists(root / f.getStr), name & ": no file " & f.getStr
      listed.add f.getStr
    for f in t{"fields"}.getElems:
      doAssert i{f.getStr}.getStr.len > 0, name & ": no `" & f.getStr & "`, which " & t["name"].getStr & " asks for"
    discard programs(i)
    inc total
    if i["state"].getStr == "ready": inc ready
for path in walkDirRec(root / "src"):
  if path.endsWith(".nim") and readFile(path).splitLines.anyIt(it.startsWith("## upstream:")):
    let file = path.relativePath(root).replace('\\', '/')
    doAssert file in listed, file & " is marked `## upstream:` and is in no item of docs/data/upstream.json"

nbInit
nb.doc.filename = docsDir / "upstream" / "index.html"
nb.usePage(section = "Upstream debt", cadence = "kept up to date", title = "Upstream debt · nimarray", homeHref = "../",
           description = "What nimarray carries and another project could have: pieces to move, gaps and faults, and where each stands.")

nbTitle "Upstream debt · kept up to date", "Upstream debt", """
Some of what nimarray carries would be better somewhere else: a block that every nimib page could use, a
workaround for something a compiler lacks, a copy of a copy. This page lists it by the project it
could go to, so that it can be paid back.
"""

nbToc

nbText: &"""
## Where it stands

{total} items, {ready} of them ready to send. The debt is ours: these projects owe us nothing, and nimarray
stands on all of them.
"""

block:
  type Row = object
    project: string
    items, noted, ready, sent: int
  var rows: seq[Row]
  for t in data["targets"]:
    let states = t["items"].mapIt(it["state"].getStr)
    rows.add Row(project: &"""[{t["name"].getStr}](#{slugify(t["name"].getStr)})""", items: states.len,
                 noted: states.count("noted"), ready: states.count("ready"),
                 sent: states.count("sent") + states.count("landed"))
  let t = tabella(rows):
    colsLabel {"project": "could go to"}
    fmtMarkdown "project"
    optCssTheme()
  nbTable t

block:
  var words = "An item is one of four things:\n\n"
  for k, v in data["kinds"]: words.add &"- **{k}**: {v.getStr}.\n"
  words.add "\nAnd it is in one of four states (a blue card is ready):\n\n"
  for k, v in data["states"]: words.add &"- **{k}**: {v.getStr}.\n"
  nbText: words

nbNote("""
Nothing is sent from here. nimarray opens no issue and no pull request on another project: what goes out, when and in
whose words is Pietro's choice, one item at a time.
""", nkInfo, "Who sends it")

for t in data["targets"]:
  nbText: &"""
## {t["name"].getStr}

{t["why"].getStr} ([{t["name"].getStr}]({t["url"].getStr}))
"""
  nbCards "Items for " & t["name"].getStr:
    for i in t["items"]:
      var how = i["what"].getStr & "\n\n"
      if i{"needed"}.getStr.len > 0: how.add "**Who needs it.** " & i["needed"].getStr & "\n\n"
      if i{"talk"}.getStr.len > 0: how.add "**In the standard.** " & i["talk"].getStr & "\n\n"
      how.add "**When it lands.** " & i["gives"].getStr & "\n"
      let files = i["here"].mapIt(it.getStr)
      if files.len > 0:
        how.add "\n*Here:* " & files.mapIt(&"[{it.extractFilename}]({repoUrl}{it})").join(", ") & "\n"
      let shown = programs(i)
      if shown.len > 0:
        how.add "\n*Shown by:* " & shown.mapIt(&"[{it}.nim]({repoUrl}reference/differences/{it}.nim)").join(", ") & "\n"
      if i{"sent"}.getStr.len > 0: how.add "\n*Sent:* " & i["sent"].getStr & "\n"
      let kind = case i["state"].getStr
        of "ready": nkNim
        of "sent": nkInfo
        of "landed": nkDone
        else: nkPlain
      nbCard(i["title"].getStr, "", i["kind"].getStr & ", " & i["state"].getStr, kind):
        nbText: how

nbText: """
## Paid back
"""
if data["paid"].len == 0:
  nbText: """
Nothing yet from nimarray. An item that has landed, and whose copy here is gone, moves to this list with its link.
"""
else:
  var paid = ""
  for p in data["paid"]: paid.add "- " & p.getStr & "\n"
  nbText: paid

nbText: &"""
## What is not here

The page [Nim 2 and Nimony](../two-compilers/) has {findings.len} differences, and most are not debts: two compilers may differ,
and a program can live with it. One comes here when it costs us code or a trap, and a change there would
remove it. Code ported from another project, such as NumPy's random numbers, is not a debt either: it is where it should be, with its licence.

## Keeping this page

- A pull request that works around another project, or copies a piece from a sister one, adds an item to `docs/data/upstream.json`.
- A step that builds a piece of SciPy or scikit-learn adds what the Array API standard was missing, with who needs it and where the standard's
  discussion is.
- A file of `src/` that starts with `## upstream:` must be in an item, or the page does not build.
- When a pin moves, the items of that project are looked at again. One that landed takes our copy with it.
- When Pietro sends one, its state becomes *sent*, with the link.
"""

nbSave
