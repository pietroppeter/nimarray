## Human decisions, docs/human-decisions/index.html: the short record of what Pietro decided,
## read from the YAML files of docs/data/human_decisions/ with yammy (decision 0044). Kept up
## to date: a thread that hears a decision adds its entry in its next pull request.
import std/[os, strformat, strutils, algorithm]
import nimib
import blocks
import ../tools/humandecisions

let classes = readClasses()
let decisions = readDecisions()
doAssert problems(decisions, classes).len == 0, "run nim r tools/humandecisions.nim --check"

const months = ["January", "February", "March", "April", "May", "June", "July", "August",
                "September", "October", "November", "December"]
func spoken(day: string): string =
  ## "2026-12-24" as "24 December 2026".
  $day[8 .. 9].parseInt & " " & months[day[5 .. 6].parseInt - 1] & " " & day[0 .. 3]

nbInit
nb.doc.filename = docsDir / "human-decisions" / "index.html"
nb.usePage(section = "Human decisions", cadence = "kept up to date", title = "Human decisions · nimarray", homeHref = "../",
           description = "What Pietro decided while agents built nimarray: each decision in two lines, with its kind and how much of it was his.")

nbTitle "Human decisions · kept up to date", "Human decisions", &"""
nimarray is built by coding agents, and one person decides. This page is the record of what he
decided: {decisions.len} decisions so far, each in a couple of lines, with what kind of decision
it was and how much of it was his own.
"""

nbToc

nbText: """
## What this page is

The [decision records](../decisions/) say what was chosen about the library and why; the
agents write most of them, and many are accepted with an ok. This page looks from the other
side: every time Pietro decides, reverses or sends something back, an entry says when, in which
context and what, in a summary and not in his words. Read together, the entries show where his
judgment pushes the project.

The entries are data: files of YAML in
[docs/data/human_decisions](https://github.com/pietroppeter/nimarray/tree/main/docs/data/human_decisions),
read with [yammy](https://github.com/pietroppeter/yammy). The post
[The human decisions](../devlog/the-human-decisions/) tells how the record started and looks
back at the first two phases.
"""

nbNote("""
Pietro chose the classes on 24 December 2026, and accepted the next day that each thread records
the decisions it hears ([decision 0044](../decisions/)). The post that ends a phase lists and
reviews the decisions of that phase.
""", nkDone, "How it is kept")

nbText: """
## The classes

Every entry has a **kind**, what sort of decision it is. In brackets, how many
entries have it; in italics, one of them.
"""

block:
  var list = ""
  for c in classes.kinds:
    list.add "- **" & $c.name & "** (" & $decisions.count(kind = c.name) & "). " & c.what & " *" & c.example & "*\n"
  nbText: list

nbText: """
And a **weight**, how much of the decision was his. An `ok` is a light decision: he accepted
what was recommended or already built.
"""

block:
  var list = ""
  for c in classes.weights:
    list.add "- **" & $c.name & "** (" & $decisions.count(weight = c.name) & "). " & c.what & " *" & c.example & "*\n"
  nbText: list

nbText: """
Some entries also say where the decision pushes (**toward**). This one is the reading of the
agent that recorded the entry, not something Pietro said.
"""

block:
  var towards = classes.towards
  towards.sort(proc (a, b: Class[Toward]): int = cmp(decisions.count(toward = b.name), decisions.count(toward = a.name)))
  var list = ""
  for c in towards:
    list.add "- **" & $c.name & "** (" & $decisions.count(toward = c.name) & "). " & c.what & "\n"
  nbText: list

nbText: """
What he asked to have made clear before deciding is part of an entry's context (*Asked
first*), and so is what the decision undoes: something of his own (*Reverses*) or something the
agents made or recommended (*Sent back*).

## Every decision

Newest day first; within a day, in the order they were taken. Times are UTC.
"""

block:
  var days: seq[string]
  for d in decisions:
    if d.day notin days: days.add d.day
  days.reverse()
  for day in days:
    var text = "### " & day.spoken & "\n\n"
    var n = 0
    for d in decisions:
      if d.day == day:
        text.add d.asMarkdown("../decisions/")
        inc n
    nbText: text.replace("\n\n- ", "\n\n" & $n & " decisions.\n\n- ")

nbSave
