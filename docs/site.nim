## The data the living pages share: the roadmap (`docs/data/roadmap.json`). Pages read it here,
## so the home page, the roadmap and the side quests always agree. The coverage map joins it with the reference
## (step `reference` of the roadmap).
import std/[json, os, strutils, tables]
import blocks

type
  Step* = object
    ## A step of the roadmap: a well defined task that ships with an explainer.
    id*, kind*, title*, what*, post*, pr*: string
    doneWhen*: string   ## the test the step must pass, or ""
    owner*: string      ## the thread that claimed the step, or ""
    needs*: seq[string] ## the steps of the phases that must be done first (a step's or a side quest's)
    beside*: string     ## a side quest with a post: the id of the phase it ran beside
    next*: int          ## a side quest: its place in the short list of the next ones, or 0
    status*: Status
  Stretch* = object
    ## A part of a phase whose steps can run at the same time, with the side quests beside them.
    title*, why*: string
    steps*, side*: seq[string]  ## the ids
  Phase* = object
    id*, title*, goal*: string
    gives*: string      ## what the phase gives a reader, in a line: for the phases at a glance
    steps*: seq[Step]
    outline*: bool      ## a phase that is only a goal for now: proposed, with no steps yet
    open*: seq[string]  ## the questions an outline leaves open
    order*: seq[Stretch]  ## the order of the work (`order` in roadmap.json), or none
  Milestone* = object
    ## A point where the library can prove something about itself: reached `after` a phase, by `proof`.
    id*, title*, after*, proof*: string

  SitePage* = object
    ## A living page of the site: one entry here gives it its card on the home page and its
    ## line in `llms.txt`, so the two cannot disagree.
    group*: string      ## the question a reader brings: Use it, Follow the work, How it is made
    title*, href*, cadence*, what*: string
    kind*: NoteKind     ## the colour of its card

const sitePages* = [
  SitePage(group: "Use it", title: "User guide", href: "guide/", cadence: "kept up to date", kind: nkNim,
           what: "Where to start: make an array, read and change it with brackets, compute with operators and functions, and why the syntax is what it is. Its examples run on Nim 2, on JavaScript and on Nimony."),
  SitePage(group: "Use it", title: "Reference", href: "api/", cadence: "kept up to date", kind: nkNim,
           what: "Every name narry exports, with its signature and a small example, read from the source."),
  SitePage(group: "Use it", title: "Coverage map", href: "coverage/", cadence: "kept up to date", kind: nkNim,
           what: "Every function of the Array API standard, where narry stands on it, and the cases NumPy answered."),
  SitePage(group: "Use it", title: "Backends", href: "backends/", cadence: "kept up to date", kind: nkNim,
           what: "Where an array's numbers live: the backends there are, what each can do, and how a program adds its own."),
  SitePage(group: "Use it", title: "Benchmark", href: "benchmark/", cadence: "kept up to date", kind: nkNim,
           what: "How long every operation takes beside NumPy, on Nim 2, on Nimony and in JavaScript, and how that is measured."),
  SitePage(group: "Follow the work", title: "Devlog", href: "devlog/", cadence: "dated posts", kind: nkReference,
           what: "Every step, explained: research, the library itself, tooling, performance and side quests."),
  SitePage(group: "Follow the work", title: "Roadmap", href: "roadmap/", cadence: "kept up to date", kind: nkReference,
           what: "The phases, their steps, who is working on each and when each is done."),
  SitePage(group: "Follow the work", title: "Side quests", href: "side-quests/", cadence: "kept up to date", kind: nkWarning,
           what: "Playful and historical detours beside the roadmap: the guidelines, and the ones planned."),
  SitePage(group: "How it is made", title: "Decisions", href: "decisions/", cadence: "kept up to date", kind: nkDone,
           what: "Every choice a later session could make another way, short and dated."),
  SitePage(group: "How it is made", title: "Human decisions", href: "human-decisions/", cadence: "kept up to date", kind: nkDone,
           what: "What Pietro decided while agents built the library: each decision in two lines, with its kind and how much of it was his."),
  SitePage(group: "How it is made", title: "Nim 2 and Nimony", href: "two-compilers/", cadence: "kept up to date", kind: nkDone,
           what: "What we found that differs between the two compilers, and what narry does about each."),
  SitePage(group: "How it is made", title: "Upstream debt", href: "upstream/", cadence: "kept up to date", kind: nkDone,
           what: "What narry carries and another project could have: nimib, the two compilers, Arraymancer, SciPy. What each is, and where it stands."),
  SitePage(group: "How it is made", title: "Switches", href: "switches/", cadence: "kept up to date", kind: nkDone,
           what: "The compile switches the library reads, and the combinations that are tested."),
  SitePage(group: "How it is made", title: "For agents building narry", href: "agents/", cadence: "kept up to date", kind: nkDone,
           what: "The working rules of the repository, as the coding agents that build the library read them. A guide for agents that use narry is on the roadmap."),
]
  ## The living pages, in the order of the home page. A new living page adds its line here.

const dataDir = docsDir / "data"

proc toPhase(p: JsonNode): Phase =
  result = Phase(id: p["id"].getStr, title: p["title"].getStr, goal: p{"goal"}.getStr, gives: p{"gives"}.getStr,
                 outline: p{"outline"}.getBool)
  for q in p{"open"}.getElems: result.open.add q.getStr
  for s in p["steps"]:
    let kind = s{"kind"}.getStr("build")
    doAssert kind in postKinds, "roadmap.json: step " & s["id"].getStr & ": kind must be one of " & postKinds.join(", ")
    result.steps.add Step(id: s["id"].getStr, kind: kind, title: s["title"].getStr, what: s{"what"}.getStr,
                          post: s{"post"}.getStr, pr: s{"pr"}.getStr, status: toStatus(s{"status"}.getStr),
                          doneWhen: s{"done_when"}.getStr, owner: s{"owner"}.getStr,
                          beside: s{"beside"}.getStr, next: s{"next"}.getInt)
    for n in s{"needs"}.getElems: result.steps[^1].needs.add n.getStr
  for o in p{"order"}.getElems:
    result.order.add Stretch(title: o["title"].getStr, why: o{"why"}.getStr,
                             steps: o["steps"].to(seq[string]), side: o{"side"}.to(seq[string]))

proc loadRoadmap*(): seq[Phase] =
  let j = parseFile(dataDir / "roadmap.json")
  for p in j["phases"]: result.add toPhase(p)

proc loadAlong*(): Phase =
  ## The side quests (`along` in roadmap.json): steps beside the phases, never in their way.
  toPhase(parseFile(dataDir / "roadmap.json")["along"])

proc loadGoneQuests*(): seq[tuple[step: Step, reason, on: string]] =
  ## The side quests that a clean-up took off the roadmap (docs/data/side_quests_gone.json): merged into another, or dropped.
  let j = parseFile(dataDir / "side_quests_gone.json")
  var titles: Table[string, string]
  for s in loadAlong().steps: titles[s.id] = s.title
  let steps = toPhase(%*{"id": "", "title": "", "steps": j["steps"]}).steps
  for k, s in steps:
    let o = j["steps"][k]
    doAssert s.id notin titles, "side_quests_gone.json: " & s.id & " is on the roadmap too"
    let into = o{"into"}.getStr
    doAssert into.len == 0 or into in titles, "side_quests_gone.json: " & s.id & " is merged into " & into & ", which is not on the roadmap"
    result.add (s, (if into.len > 0: "Merged into **" & titles[into] & "**." else: o["why"].getStr), o["on"].getStr)

proc postPhases*(): Table[string, string] =
  ## The phase of every post, by its slug: the one its step belongs to on the roadmap or, for a side
  ## quest, the one it ran beside (`beside` in roadmap.json).
  let phases = loadRoadmap()
  for p in phases:
    for s in p.steps:
      if s.post.len > 0: result[s.post] = p.id
  for s in loadAlong().steps:
    if s.post.len == 0: continue
    var known = false
    for p in phases: known = known or p.id == s.beside
    doAssert known, "roadmap.json: " & s.id & " has a post, so it needs `beside`: the id of the phase it ran beside"
    result[s.post] = s.beside

proc outlineOf24December*(id: string): tuple[title, milestone: string] =
  ## The title of a phase and of its milestone before 26 December 2026, when Pietro gave phases 5 and 6 another
  ## subject: the posts written until then discuss the phases as they were. Empty for a phase that kept its own.
  case id
  of "5": ("More than one real backend", "More than one real backend")
  of "6": ("A first release, and a look back", "Released, and looked back on")
  else: ("", "")

proc loadMilestones*(): seq[Milestone] =
  ## The milestones of the roadmap (`milestones` in roadmap.json), or none.
  let j = parseFile(dataDir / "roadmap.json")
  for m in j{"milestones"}.getElems:
    result.add Milestone(id: m["id"].getStr, title: m["title"].getStr, after: m{"after"}.getStr, proof: m{"proof"}.getStr)

func done*(p: Phase): int =
  ## How many steps of the phase are done.
  for s in p.steps:
    if s.status == stDone: inc result

func status*(p: Phase): Status =
  ## Done when every step is, planned while the phase is an outline or nothing in it has begun.
  if p.outline: return stPlanned
  if p.steps.len > 0 and p.done == p.steps.len: return stDone
  for s in p.steps:
    if s.status != stPlanned: return stStarted
  stPlanned

proc atAGlance*(phases: seq[Phase], roadmap = ""): seq[PhaseTile] =
  ## The phases for `nbPhases`, each linked to its section of the roadmap page (`roadmap` is the way there).
  ## A tile has the kind of the step's post, as in the devlog: a step planned as `build` may end in a post on `performance`.
  var written: Table[string, string]
  for post in devlogPosts(): written[post.slug] = post.kind
  for p in phases:
    doAssert p.gives.len > 0, "roadmap.json: phase " & p.id & " needs `gives`: what it gives a reader, in a line"
    var tile = PhaseTile(title: p.title, gives: p.gives, status: p.status,
                         href: roadmap & "#" & slugify("Phase " & p.id & ": " & p.title))
    for s in p.steps:
      tile.steps.add (written.getOrDefault(s.post, s.kind), s.status)
      if s.status == stStarted: tile.now.add s.title
    result.add tile
