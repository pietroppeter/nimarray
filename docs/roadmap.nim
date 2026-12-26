## The roadmap, docs/roadmap/index.html: the phases of the work and their steps, with their
## status. Kept up to date: the data is docs/data/roadmap.json, changed in the pull request
## that starts, ships or replans a step.
import std/[sequtils, strformat, strutils, tables]
import nimib
import tabelline, tabelline/nimib
import blocks, site

let phases = loadRoadmap()
let milestones = loadMilestones()
let along = loadAlong()
let posts = devlogPosts()

# every step and side quest by its id: the order of a phase and what a step waits for name them
var byId: Table[string, Step]
for phase in phases & @[along]:
  for s in phase.steps: byId[s.id] = s

proc hasPost(slug: string): bool =
  for p in posts:
    if p.slug == slug: return true

nbInit
nb.doc.filename = docsDir / "roadmap" / "index.html"
nb.usePage(section = "Roadmap", cadence = "kept up to date", title = "Roadmap · narry", homeHref = "../",
           description = "The phases of building narry, their steps, their owners and where each stands.")

nbTitle "Roadmap · kept up to date", "The roadmap", """
The work goes in phases, each a list of steps. A step is a well defined task, small enough to
verify, and it ships with a [devlog](../devlog/) post. The plan is revised after every step.
The phase under way and at least the one after it have their steps. The later ones are outlines: where the road goes, and the steps that already wait there. Each phase opens with a step whose article discusses the plan, and ends with a step for its milestone.
"""

nbToc

proc phaseStatus(id: string): Status =
  for p in phases:
    if p.id == id: return p.status

nbText: """
## The phases at a glance

A small tile is a step, in the
colour its post has in the [devlog](../devlog/): full when done, half full while it is built, an outline before.
"""

nbPhases phases.atAGlance

if milestones.len > 0:
  nbText: """
## Milestones

A milestone is a point where the library can prove something about itself against the reference.
Each is reached at the end of a phase.
"""
  block:
    type Row = object
      milestone, phase, status: string
    var rows: seq[Row]
    for m in milestones:
      rows.add Row(milestone: &"**{m.id} · {m.title}**<br>{m.proof}", phase: m.after, status: status(phaseStatus(m.after)))
    let t = tabella(rows):
      colsLabel {"milestone": "milestone, and its proof", "phase": "after phase"}
      fmtMarkdown "milestone"
      fmtPassthrough "status", escape = false
      colsWidth {"phase": "4.5em", "status": "5.5em"}
      optCssTheme()
    nbTable t

for phase in phases & @[along]:
  if phase.id == along.id:
    nbText: &"## {phase.title}\n\n{phase.goal} The [side quests](../side-quests/) page has the guidelines.\n\n{phase.done} of {phase.steps.len} done.\n"
  elif phase.outline:
    # a phase that is only an outline: its goal, what it leaves open, and the steps moved to it, if any
    var text = &"## Phase {phase.id}: {phase.title}\n\n{phase.goal}\n\n"
    if phase.open.len > 0:
      text.add "Open:\n\n"
      for q in phase.open: text.add &"- {q}\n"
    nbText: text
    nbNote("A goal and a milestone (Pietro agreed to the outlines on 24 December 2026, and gave phases 5 and 6 a new subject on 26 December). Its steps are written when the phase before it nears its end, and the outline itself is looked at again whenever the roadmap is. A step listed here was planned earlier and moved to this phase: it waits for the phase to start.", nkInfo, "An outline")
    if phase.steps.len == 0: continue
    nbText: "Already planned for this phase:\n"
  else:
    var text = &"## Phase {phase.id}: {phase.title}\n\n{phase.goal}\n\n{phase.done} of {phase.steps.len} steps done.\n"
    if phase.open.len > 0:
      # what the phase has not settled yet: each question belongs to one of its steps
      text.add "\nOpen:\n\n"
      for q in phase.open: text.add &"- {q}\n"
    nbText: text
  if phase.order.len > 0:
    # the order of the work: every step of the phase is in one stretch, and in one only
    var placed: seq[string]
    var text = "### The order of phase " & phase.id & "\n\nThe steps of a stretch can run at the same time, and the side quests run beside them: a stretch does not wait for its side quests.\n\n"
    for i, stretch in phase.order:
      proc names(ids: seq[string]): string =
        var parts: seq[string]
        for id in ids:
          doAssert id in byId, "roadmap.json: the order of phase " & phase.id & " names " & id & ", which is not a step"
          let s = byId[id]
          var notes: seq[string]
          if s.kind != "side": notes.add s.kind
          if s.status != stPlanned: notes.add (if s.status == stDone: "done" else: "started")
          parts.add s.title & (if notes.len > 0: " (" & notes.join(", ") & ")" else: "")
        parts.join("; ")
      placed.add stretch.steps
      text.add &"{i + 1}. **{stretch.title}.** {names(stretch.steps)}."
      if stretch.side.len > 0: text.add &" *Beside them:* {names(stretch.side)}."
      text.add &" {stretch.why}\n"
    for s in phase.steps:
      doAssert sequtils.count(placed, s.id) == 1, "roadmap.json: step " & s.id & " must be once in the order of phase " & phase.id
    nbText: text & "\n### The steps of phase " & phase.id & "\n"
  block:
    type Row = object
      step, kind, status: string
    var rows: seq[Row]
    for s in phase.steps:
      let title = (if s.post.len > 0 and hasPost(s.post): &"[**{s.title}**](../devlog/{s.post}/)" else: &"**{s.title}**") & &" · `{s.id}`"
      let pr = if s.pr.len > 0: &" ([#{s.pr}]({repoUrl}/pull/{s.pr}))" else: ""
      let doneWhen = if s.doneWhen.len > 0: &"<br>*Done when:* {s.doneWhen}" else: ""
      let owner = if s.owner.len > 0: &"<br>*Thread:* {s.owner}" else: ""
      var waits: seq[string]
      for n in s.needs:
        doAssert n in byId, "roadmap.json: " & s.id & " needs " & n & ", which is not a step"
        if byId[n].status != stDone: waits.add byId[n].title
      # the side quests page says what a side quest waits for
      let after = if waits.len > 0 and s.status == stPlanned and phase.id != along.id: "<br>*Waits for:* " & waits.join("; ") else: ""
      rows.add Row(step: &"{title}{pr}<br>{s.what}{doneWhen}{after}{owner}", kind: kindTag(s.kind), status: status(s.status))
    let t = tabella(rows):
      colsLabel {"step": "step, and what it does"}
      fmtMarkdown "step"
      fmtPassthrough "kind", escape = false
      fmtPassthrough "status", escape = false
      colsWidth {"kind": "7em", "status": "5.5em"}
      optCssTheme()
    nbTable t

nbText: """
## How the roadmap changes

- A step starts: its status becomes `started` in `docs/data/roadmap.json`, in the first pull
  request of the step.
- A step ships: `done`, with the slug of its post and the number of its pull request.
- A thread claims a step by writing its title as the step's `owner` (and `started`), in a small pull request merged
  before it starts, so no step is done twice. *Done when* is the test the step must pass.
- A side quest is a step added to *Along the way* and claimed there like any other; it never
  holds up a step of a phase.
- **The roadmap is looked at again from time to time** (Pietro's rule, 24 December 2026): when
  a milestone is reached, when a phase nears its end, and about every ten merged steps. The
  thread that does it asks of every planned step and every outline whether it is still worth
  doing, still in the right place and still the right size, changes what is not, and says in
  its pull request what changed and why. A change of goal goes to Pietro first.
- **A phase opens with a step for its plan** (decision 0050). Its article discusses what the
  phase will do and why: the steps, their order, the research before the build steps it
  informs, and the side quests beside them. The order is `order` in the phase's data. A step
  added while the phase runs is put in it too: the page does not build otherwise.
- **A phase ends with a step for its milestone** (decision 0042).
  Its post shows the milestone reached, looks back at the phase and at what to do better,
  and looks at the split into phases as a whole (decision 0043).
- A step of a later phase that is done early moves to the phase it was done in, and the later
  phase says what is left of its goal. Only the research a phase starts from stays with it.
- The plan changes: steps are added, split or dropped here, and the post of the step that
  caused the change says why.
"""

nbSave
