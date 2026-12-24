## The roadmap, docs/roadmap/index.html: the phases of the work and their steps, with their
## status. Kept up to date: the data is docs/data/roadmap.json, changed in the pull request
## that starts, ships or replans a step.
import std/[strformat]
import nimib
import tabelline, tabelline/nimib
import blocks, site

let phases = loadRoadmap()
let milestones = loadMilestones()
let along = loadAlong()
let posts = devlogPosts()

proc hasPost(slug: string): bool =
  for p in posts:
    if p.slug == slug: return true

nbInit
nb.doc.filename = docsDir / "roadmap" / "index.html"
nb.usePage(section = "Roadmap", cadence = "kept up to date", title = "Roadmap · nimarray", homeHref = "../",
           description = "The phases of building nimarray, their steps, their owners and where each stands.")

nbTitle "Roadmap · kept up to date", "The roadmap", """
The work goes in phases, each a list of steps. A step is a well defined task, small enough to
verify, and it ships with a [devlog](../devlog/) post. The plan is revised after every step.
The phase under way and at least the one after it have their steps. The later ones are outlines: where the road goes, and the steps that already wait there. Each phase ends with a step for its milestone.
"""

nbToc

proc phaseStatus(id: string): Status =
  for p in phases:
    if p.id == id:
      return (if p.steps.len > 0 and p.done == p.steps.len: stDone elif p.done > 0: stStarted else: stPlanned)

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
    nbNote("A goal and a milestone (Pietro agreed to the outlines on 24 December 2026). Its steps are written when the phase before it nears its end, and the outline itself is looked at again whenever the roadmap is. A step listed here was planned earlier and moved to this phase: it waits for the phase to start.", nkInfo, "An outline")
    if phase.steps.len == 0: continue
    nbText: "Already planned for this phase:\n"
  else:
    var text = &"## Phase {phase.id}: {phase.title}\n\n{phase.goal}\n\n{phase.done} of {phase.steps.len} steps done.\n"
    if phase.open.len > 0:
      # what the phase has not settled yet: each question belongs to one of its steps
      text.add "\nOpen:\n\n"
      for q in phase.open: text.add &"- {q}\n"
    nbText: text
  block:
    type Row = object
      step, kind, status: string
    var rows: seq[Row]
    for s in phase.steps:
      let title = (if s.post.len > 0 and hasPost(s.post): &"[**{s.title}**](../devlog/{s.post}/)" else: &"**{s.title}**") & &" · `{s.id}`"
      let pr = if s.pr.len > 0: &" ([#{s.pr}]({repoUrl}/pull/{s.pr}))" else: ""
      let doneWhen = if s.doneWhen.len > 0: &"<br>*Done when:* {s.doneWhen}" else: ""
      let owner = if s.owner.len > 0: &"<br>*Thread:* {s.owner}" else: ""
      rows.add Row(step: &"{title}{pr}<br>{s.what}{doneWhen}{owner}", kind: kindTag(s.kind), status: status(s.status))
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
- **A phase ends with a step for its milestone** (decision 0042).
  Its post shows the milestone reached, looks back at the phase and at what to do better,
  and looks again at the plan: the next phase gets its steps, and the split into phases
  is looked at as a whole (decision 0043).
- The plan changes: steps are added, split or dropped here, and the post of the step that
  caused the change says why.
"""

nbSave
