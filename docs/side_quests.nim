## Side quests, docs/side-quests/index.html: the guidelines for side quests, and the ones that
## are planned (`along` in docs/data/roadmap.json). Kept up to date: the guidelines are a
## proposal that changes as side quests are done, in the pull request that learns something.
import std/[strformat]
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
nb.usePage(section = "Side quests", cadence = "kept up to date", title = "Side quests · nimarray", homeHref = "../",
           description = "Side quests of nimarray: playful and historical detours beside the roadmap, their guidelines and the planned ones.")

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
7. **Nothing new in the library for it.** A side quest uses the library as it is. What it
   misses becomes a step of the roadmap, not a quick addition. A quest that needs an array the
   library does not have yet writes a toy in its own data folder
   (`docs/devlog/data/<slug>/`), never in `src/`, checks it against NumPy where it claims to
   do what NumPy does, and says in the post that it is a toy.
   [Pictures of an array](../devlog/pictures-of-an-array/) was the first to do so. A later
   quest that needs the same toy imports it from that folder and adds to it in its own, as
   [Why so many dimensions?](../devlog/why-many-dimensions/) does, instead of copying it.
8. **It teaches.** It ends with `## What this taught nimarray`, before the sources. Each lesson
   is carried out in the same pull request or filed: a rule in `AGENTS.md`, a decision record,
   a step of the roadmap that says which post found it, or a tool. "Nothing to change" is a fine
   answer, said plainly.
9. **It proposes the next.** It ends by proposing two or three side quests, added to the list
   below as planned.
10. **Kind to people.** History names real people: credit them, link what they wrote, and say
    what could not be checked.

## Planned, and done
"""

nbText: &"{along.done} of {along.steps.len} done. The list is a first guess: quests are added, changed and dropped as the work goes.\n"

block:
  type Row = object
    quest, status: string
  var rows: seq[Row]
  for s in along.steps:
    let title = if s.post.len > 0 and hasPost(s.post): &"[**{s.title}**](../devlog/{s.post}/)" else: &"**{s.title}**"
    let owner = if s.owner.len > 0: &"<br>*Thread:* {s.owner}" else: ""
    rows.add Row(quest: &"{title} · `{s.id}`<br>{s.what}{owner}", status: status(s.status))
  let t = tabella(rows):
    colsLabel {"quest": "side quest, and what it does"}
    fmtMarkdown "quest"
    fmtPassthrough "status", escape = false
    colsWidth {"status": "5.5em"}
    optCssTheme()
  nbTable t

nbText: """
## Research is not a side quest

The in-depth articles that come before building (the state of arrays in Nim, the Array API
standard and its history, how other languages do arrays, the look) are steps of
[phase 0](../roadmap/#phase-0-before-the-first-array): the library waits for what they find. A
side quest is something the library does not wait for.
"""

nbSave
