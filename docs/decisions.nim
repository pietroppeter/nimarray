## The decision records, docs/decisions/index.html: every choice a later session could make
## another way, one Markdown file each in docs/decisions/ (`NNNN-slug.md`: a front matter with
## title, domain, status and date, then Context, Decision, Consequences), grouped by domain. The page finds them itself.
## Kept up to date: a record is added in the pull request that makes the decision.
import std/[os, strutils, algorithm]
import nimib
import blocks

const domains = ["The design of the library", "The reference", "How we work"]
  ## What a decision is about, in the order the page shows them. A new domain is added here.

type Record = object
  number, title, domain, status, date, body: string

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
      else: discard
  doAssert result.title.len > 0 and result.status.len > 0 and result.date.len > 0,
    path & ": the front matter needs title, status and date"
  doAssert result.domain in domains, path & ": domain must be one of " & domains.join(", ")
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
nb.usePage(section = "Decisions", cadence = "kept up to date", title = "Decisions · nimarray",
           homeHref = "../", description = "The decision records of nimarray.")

nbTitle "Decisions · kept up to date", "The decisions", """
Every choice that a later session could reasonably make another way is written down once, short
and dated: the context, the decision, what follows from it. They are grouped by what they are
about. A record is *accepted* when Pietro decided it in his own words, and *proposed* until
then; a record on `main` is not rewritten: a new one replaces it. The reasoning at length is in
the [devlog](../devlog/).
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

for domain in domains:
  var list = "## " & domain & "\n\n| | Decision | Status |\n| --- | --- | --- |\n"
  var some = false
  for r in all:
    if r.domain == domain:
      some = true
      list.add "| " & r.number & " | [" & r.title & "](#" & slugify(r.heading) & ") | " &
        status(if r.status == "accepted": stDone else: stStarted).replace(">done<", ">accepted<").replace(">started<", ">proposed<") & " |\n"
  if not some: continue
  nbText: list
  for r in all:
    if r.domain == domain:
      nbText: "### " & r.heading & "\n\n*" & r.status & ", " & r.date & "*\n\n" & r.body

nbSave
