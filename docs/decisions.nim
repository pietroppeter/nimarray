## The decision records, docs/decisions/index.html: every choice a later session could make
## another way, one Markdown file each in docs/decisions/ (`NNNN-slug.md`: a front matter with
## title, domain, status and date, then Context, Decision, Consequences), grouped by domain. The page finds them itself.
## Kept up to date: a record is added in the pull request that makes the decision.
import std/[os, strutils, algorithm]
import nimib
import blocks

const domains = ["The design of the library", "The reference", "How we work", "The examples"]
  ## What a decision is about, in the order the page shows them. A new domain is added here. "The examples" is last: what
  ## the programs of examples/ do, which changes nothing in the library.

const touched = ["what a user types", "what stays inside", "how we work"]
  ## What a proposed record changes, in the order the page lists them.

type Record = object
  number, title, domain, status, date, body: string
  touches, look: string    ## of a proposed record: what it changes, and the one thing to look at

proc readRecord(path: string): Record =
  result.number = path.extractFilename[0 .. 3]
  let parts = readFile(path).split("---\n", maxsplit = 2)
  doAssert parts.len == 3, path & ": a record starts with a front matter between two lines of ---"
  for line in parts[1].splitLines:
    let pair = line.split(": ", maxsplit = 1)
    if pair.len == 2:
      case pair[0]
      of "title": result.title = pair[1]
      of "status": result.status = pair[1]
      of "domain": result.domain = pair[1]
      of "date": result.date = pair[1]
      of "touches": result.touches = pair[1]
      of "look": result.look = pair[1]
      else: discard
  doAssert result.title.len > 0 and result.status.len > 0 and result.date.len > 0,
    path & ": the front matter needs title, status and date"
  doAssert result.domain in domains, path & ": domain must be one of " & domains.join(", ")
  doAssert result.touches.len == 0 or result.touches in touched,
    path & ": touches must be one of " & touched.join(", ")
  # The sections of a record sit one level below its title on the page.
  result.body = parts[2].strip.replace("\n## ", "\n##### ")
  if result.body.startsWith("## "): result.body = "###" & result.body

proc records(): seq[Record] =
  for path in walkFiles(docsDir / "decisions" / "*.md"):
    result.add readRecord(path)
  result.sort(proc (a, b: Record): int = cmp(a.number, b.number))

func heading*(r: Record): string = r.number & " " & r.title

nbInit
nb.doc.filename = docsDir / "decisions" / "index.html"
nb.usePage(section = "Decisions", cadence = "kept up to date", title = "Decisions · narry",
           homeHref = "../", description = "The decision records of narry.")

nbTitle "Decisions · kept up to date", "The decisions", """
Every choice that a later session could reasonably make another way is written down once, short
and dated: the context, the decision, what follows from it. They are grouped by what they are
about. A record is *accepted* when Pietro decided it in his own words, and *proposed* until
then; a record on `main` is not rewritten: a new one replaces it. The reasoning at length is in
the [devlog](../devlog/). Records up to 0112 were written when the library was called nimarray: the name
changed in them too, and nothing else ([0113](#0113-nimarray-is-renamed-narry)).
"""

let all = records()

block:
  var accepted = 0
  for r in all:
    if r.status == "accepted": inc accepted
  if accepted == all.len:
    nbText: $all.len & " decisions, all accepted.\n"
  else:
    nbText: $all.len & " decisions: " & $accepted & " accepted, " & $(all.len - accepted) & " proposed and waiting for Pietro.\n"

nbToc

block:
  # the proposed records in one list, with what to look at in each: `touches` and `look` of their
  # own front matter, so that a record and its line are written together
  var open: seq[Record]
  for r in all:
    if r.status == "proposed": open.add r
  if open.len > 0:
    nbText: """
## Waiting for Pietro

The proposed records in one list, with the one thing to look at in each and the other way it
could have gone. The library already works as each record says, and every one can still be changed.
"""
    proc entry(r: Record): string =
      result = "- **[" & r.number & "](#" & slugify(r.heading) & ") · " & r.title & ".** " & r.look & "\n"
    for t in touched:
      var list = ""
      for r in open:
        if r.touches == t: list.add entry(r)
      if list.len > 0: nbText: "### " & t[0].toUpperAscii & t[1 .. ^1] & "\n\n" & list
    var rest = ""
    for r in open:
      if r.touches.len == 0: rest.add entry(r)
    if rest.len > 0: nbText: "### Not sorted yet\n\n" & rest

for domain in domains:
  var list = "## " & domain & "\n\n| | Decision | Status |\n| --- | --- | --- |\n"
  var some = false
  for r in all:
    if r.domain == domain:
      some = true
      list.add "| " & r.number & " | [" & r.title & "](#" & slugify(r.heading) & ") | " &
        status(if r.status == "accepted": stDone else: stStarted).replace(">done<", ">accepted<").replace(">started<", ">proposed<") & " |\n"
  if not some: continue
  if domain == "The examples":
    list = list.replace("## The examples\n", "## The examples\n\nHow the programs written with narry are made. Nothing here changes the library. Only what the next example has to follow is written down.\n")
  nbText: list
  for r in all:
    if r.domain == domain:
      nbText: "### " & r.heading & "\n\n*" & r.status & ", " & r.date & "*\n\n" & r.body

nbSave
