## Side quests, docs/side-quests/index.html: the guidelines for side quests, and the ones that
## are planned (`along` in docs/data/roadmap.json). Kept up to date: the guidelines are a
## proposal that changes as side quests are done, in the pull request that learns something.
import std/[strformat, strutils, tables, algorithm]
import nimib
import tabelline, tabelline/nimib
import blocks, site

let along = loadAlong()
let posts = devlogPosts()

proc hasPost(slug: string): bool =
  for p in posts:
    if p.slug == slug: return true

nbInit
nb.doc.filename = docsDir / "side-quests" / "index.html"
nb.usePage(section = "Side quests", cadence = "kept up to date", title = "Side quests · narry", homeHref = "../",
           description = "Side quests of narry: playful and historical detours beside the roadmap, their guidelines and the planned ones.")

nbTitle "Side quests · kept up to date", "Side quests", """
A side quest is a detour beside the [roadmap](../roadmap/): a post that uses the library for
something interesting and playful, or that tells a piece of the history of arrays. This page
proposes guidelines for them and lists the ones that are planned. Both change as we go.
"""

nbToc

nbText: """
## Why side quests

- **Using the library is a way to review it.** A test checks what we thought of. A game, a
  drawing or a simulation uses the library as a stranger would, and finds what is awkward.
- **History explains the design.** Words such as *shape*, *axis* and *broadcast* were chosen
  by people, for reasons. Knowing them makes our own choices better, and gives credit.
- **They are fun**, and a long project needs that.

## Guidelines

These are a proposal. A side quest that finds one of them wrong changes it here, in its own
pull request.

1. **When.** Once building has started: after a milestone, or about every five build steps.
   One at a time. Before the library has what a quest needs, a historical quest makes sense,
   or one that brings a toy of its own (guideline 7).
2. **Never in the way.** A side quest does not hold up a step of a phase, and no step waits for
   one.
3. **Claimed like a step.** It is a step in *Along the way* (`along` in
   `docs/data/roadmap.json`), added and claimed there before it starts.
4. **Two kinds.** *Playful*: it uses what is built so far for something it was not tested for,
   and prefers the parts no side quest has used yet. *Historical*: it tells where an idea, a
   word or a library comes from, from primary sources, and names the people.
5. **Small.** One post, readable on a phone in ten to fifteen minutes. If it grows, it becomes a
   research step on the roadmap.
6. **It runs.** In a playful quest, the code runs when the page is built, on Nim; and the same
   code is checked on Nimony. What does not work is said, not hidden. A timing is not taken
   when the page is built: a script measures once and writes a file with the machine it ran
   on, and the page reads the file, as [Why arrays?](../devlog/why-arrays/) does.
   A historical quest counts what can be counted (a repository's commits, the dates of
   releases) the same way, with the script kept in its folder, and keeps its dated facts in a
   file with the source of each, as [How NumPy started](../devlog/how-numpy-started/) does.
   A timing of a walk over an array takes sizes that are not powers of two, and some that
   are: a side of 1024 can cost ten times a side of 1000
   ([Are smaller strides faster?](../devlog/are-smaller-strides-faster/)).
   A timing of something short reads the clock once for many runs, and takes a handful of
   items as well as a million: on ten items the clock, or the array itself, can be all that
   is timed ([What does `a + b * c` cost?](../devlog/what-does-a-plus-b-times-c-cost/)).
   On a machine that is not quiet, a count goes beside the time: pieces of memory, or the
   instructions of the processor. A slow spell can outlast a short program and turn a gain into
   a loss, and the count shows it ([The price of a small array](../devlog/the-price-of-a-small-array/)).
   When the work depends on the numbers, every size is timed on the same picture: a wider
   window on the Mandelbrot set looked slow only because it showed more of the set
   ([A Mandelbrot set, broadcast](../devlog/a-mandelbrot-set-broadcast/)).
   A check that a model keeps a symmetry compares what the model decides (which tiles are ice),
   not its floats: a sum of six neighbours in a fixed order differs in its last bit from the
   same six in another order ([How snow crystals grow](../devlog/how-snow-crystals-grow/)).
   A quest whose code runs in a loop, each turn feeding the next, runs that loop on every
   backend: the tape took a game no test had played, and could not finish it
   ([Game of Life on an array](../devlog/game-of-life-on-an-array/)).
   A quest that runs a printed text again, a paper or a book, uses the answers printed there as its
   referee, and a disagreement is looked at from both sides: three slips turned out to be in
   web copies, and the scan of a printed page settled two
   ([Iverson's examples, run again](../devlog/iversons-examples-run-again/)).
   Two programs that agree can still be wrong together: when a text says what a program is for,
   check that too, with a picture or a count
   ([Fortran 90](../devlog/fortran-90-in-plain-sight/)).
   Best of all is a case whose answer is nothing: a ball of glass that does not bend light must be invisible, and asking for
   that found two mistakes on which two programs agreed ([Rays through a glass ball](../devlog/rays-through-a-glass-ball/)).
   A quest that makes a sound plays it only when its button is pressed, and a line on its picture
   says where the sound is ([A sound as a picture](../devlog/a-sound-as-a-picture/)).
   Every sound goes through `playSamples` of that post's `loudspeaker.nim`, an audio element: Web Audio stayed silent on an iPhone, with no error.
   A quest that repeats a step until nothing moves says how far it still is from its rest, not only how
   small the last step was: a slow walk looks finished long before it is
   ([Heal a picture](../devlog/heal-a-picture/)).
   A figure that moves by itself writes again only what changed, and never its buttons: one drawn anew between
   the finger's down and up is never pressed ([Watch a line learn](../devlog/watch-a-line-learn/)).
   A quest that says why something is slow changes one thing at a time and keeps the rest: a matrix product built the
   whole recommended way looked like a gift of the cache, and most of it came from wider registers
   ([A matrix product that fits the cache](../devlog/a-product-that-fits-the-cache/)).
   Where two things must be equal, a quest tests that they are, to the last digits, before it compares either
   with a published value: a wrong edge moved two lists of tones by 1%, which looks like the error of a
   grid, and only their difference gave it away
   ([Two drums that sound the same](../devlog/two-drums-that-sound-the-same/)).
7. **Nothing new in the library for it.** A side quest uses the library as it is. What it
   misses becomes a step of the roadmap, not a quick addition. A quest that needs an array the
   library does not have yet writes a toy in its own data folder
   (`docs/devlog/data/<slug>/`), never in `src/`, checks it against NumPy where it claims to
   do what NumPy does, and says in the post that it is a toy.
   [Pictures of an array](../devlog/pictures-of-an-array/) was the first to do so. A later
   quest that needs the same toy imports it from that folder and adds to it in its own, as
   [Why so many dimensions?](../devlog/why-many-dimensions/) does, instead of copying it.
8. **It teaches.** It ends with `## What this taught narry`, before the sources. Each lesson
   is carried out in the same pull request or filed: a rule in `AGENTS.md`, a decision record,
   a step of the roadmap that says which post found it, or a tool. "Nothing to change" is a fine
   answer, said plainly.
9. **It may propose one more.** At most one side quest, added to the list below as planned, and only if it is better
   than one that already waits there. Proposing none is a fine end.
10. **How the next one is picked.** Five are *next up*, in order (`next` in the
    roadmap); the others wait in the pool. A quest says which steps of the phases it needs
    (`needs`), and this page says whether it can start. The order prefers, in this order: a
    quest whose answer a coming build step needs; one that uses the library as a stranger
    would; one Pietro asked for; then variety, a historical one after two playful ones. The
    plan that opens a phase (decision 0050) picks the ones that run beside its steps. The
    short list is looked at again when a milestone is reached and when a quest is finished:
    the pull request that finishes one moves the next from the pool, and may drop a quest
    that no longer teaches anything.
11. **The list is cleaned up at the plan and at the milestone of each phase** (Pietro, 26 December 2026). Quests that
    share their data, their method or their idea become one, and the ones that a post, a test or a page has answered since
    are dropped. A quest that the clean-ups of two different phases have passed over leaves the list too. What leaves goes to
    `docs/data/side_quests_gone.json` with its reason, and stays on this page. Before this rule each finished quest
    proposed two or three, and the planned ones went from 28 to 81 in two days.
12. **Kind to people.** History names real people: credit them, link what they wrote, and say
    what could not be checked.

## Planned, and done
"""

# the status of every step of the phases, to say what a quest still waits for
var stepStatus: Table[string, Status]
for phase in loadRoadmap():
  for s in phase.steps: stepStatus[s.id] = s.status

proc waits(s: Step): string =
  ## What the quest still waits for, or that it can start.
  var open: seq[string]
  for n in s.needs:
    doAssert n in stepStatus, "roadmap.json: " & s.id & " needs " & n & ", which is not a step of a phase"
    if stepStatus[n] != stDone: open.add "`" & n & "`"
  if open.len == 0: "can start now" else: "waits for " & open.join(", ")

proc questTable(steps: seq[Step], numbered = false) =
  type Row = object
    quest, status: string
  var rows: seq[Row]
  for i, s in steps:
    let title = if s.post.len > 0 and hasPost(s.post): &"[**{s.title}**](../devlog/{s.post}/)" else: &"**{s.title}**"
    let owner = if s.owner.len > 0: &"<br>*Thread:* {s.owner}" else: ""
    let place = if numbered: $(i + 1) & ". " else: ""
    let wait = if s.status == stPlanned: &"<br>*{waits(s)}*" else: ""
    rows.add Row(quest: &"{place}{title} · `{s.id}`<br>{s.what}{wait}{owner}", status: status(s.status))
  let t = tabella(rows):
    colsLabel {"quest": "side quest, and what it does"}
    fmtMarkdown "quest"
    fmtPassthrough "status", escape = false
    colsWidth {"status": "5.5em"}
    optCssTheme()
  nbTable t

var nextUp, pool, finished: seq[Step]
for s in along.steps:
  if s.status == stPlanned and s.next > 0: nextUp.add s
  elif s.status == stPlanned: pool.add s
  else: finished.add s
nextUp.sort(proc (a, b: Step): int = cmp(a.next, b.next))

nbText: &"""
{along.steps.len} side quests: {finished.len} done or under way, {nextUp.len} next, {pool.len} in the pool.

### Next up

The short list, in the order they will be taken. A quest that waits for a step of a phase is
passed over until that step is done.
"""
questTable(nextUp, numbered = true)

nbText: """
### The pool

Proposed and not yet chosen, in no order. Most will not be done: the pool is where ideas wait,
and where the next list is picked from.
"""
questTable(pool)

nbText: """
### Done, or under way
"""
questTable(finished)

let gone = loadGoneQuests()
nbText: "### Merged, or dropped\n\nWhat the clean-ups took off the list. A merged quest is a part of the other one now."
nbFold(&"{gone.len} quests"):
  type GoneRow = object
    quest, reason, on: string
  var goneRows: seq[GoneRow]
  for g in gone: goneRows.add GoneRow(quest: "**" & g.step.title & "** · `" & g.step.id & "`", reason: g.reason, on: g.on)
  let goneTable = tabella(goneRows):
    colsLabel {"quest": "side quest", "reason": "what became of it", "on": "when"}
    fmtMarkdown "quest"
    fmtMarkdown "reason"
    optCssTheme()
  nbTable goneTable

nbText: """
## Research is not a side quest

The in-depth articles that come before building (the state of arrays in Nim, the Array API
standard and its history, how other languages do arrays, the look) are steps of
[phase 0](../roadmap/#phase-0-before-the-first-array): the library waits for what they find. A
side quest is something the library does not wait for.
"""

nbSave
