## The data the living pages share: the roadmap (`docs/data/roadmap.json`). Pages read it here,
## so the home page and the roadmap always agree. The coverage map joins it with the reference
## (step `reference` of the roadmap).
import std/[json, os, strutils]
import blocks

type
  Step* = object
    ## A step of the roadmap: a well defined task that ships with an explainer.
    id*, kind*, title*, what*, post*, pr*: string
    doneWhen*: string   ## the test the step must pass, or ""
    owner*: string      ## the thread that claimed the step, or ""
    status*: Status
  Phase* = object
    id*, title*, goal*: string
    steps*: seq[Step]
  Milestone* = object
    ## A point where the library can prove something about itself: reached `after` a phase, by `proof`.
    id*, title*, after*, proof*: string

const dataDir = docsDir / "data"

proc loadRoadmap*(): seq[Phase] =
  let j = parseFile(dataDir / "roadmap.json")
  for p in j["phases"]:
    var phase = Phase(id: p["id"].getStr, title: p["title"].getStr, goal: p{"goal"}.getStr)
    for s in p["steps"]:
      let kind = s{"kind"}.getStr("build")
      doAssert kind in postKinds, "roadmap.json: step " & s["id"].getStr & ": kind must be one of " & postKinds.join(", ")
      phase.steps.add Step(id: s["id"].getStr, kind: kind, title: s["title"].getStr, what: s{"what"}.getStr,
                           post: s{"post"}.getStr, pr: s{"pr"}.getStr, status: toStatus(s{"status"}.getStr),
                           doneWhen: s{"done_when"}.getStr, owner: s{"owner"}.getStr)
    result.add phase

proc loadMilestones*(): seq[Milestone] =
  ## The milestones of the roadmap (`milestones` in roadmap.json), or none.
  let j = parseFile(dataDir / "roadmap.json")
  for m in j{"milestones"}.getElems:
    result.add Milestone(id: m["id"].getStr, title: m["title"].getStr, after: m{"after"}.getStr, proof: m{"proof"}.getStr)

func done*(p: Phase): int =
  ## How many steps of the phase are done.
  for s in p.steps:
    if s.status == stDone: inc result

func pipeline*(phases: seq[Phase], roadmap: string): seq[(string, Status, string)] =
  ## Every step and its status, each linked to its phase on the roadmap page, for `nbPipeline`.
  for p in phases:
    for s in p.steps: result.add (s.id, s.status, roadmap & "#" & slugify("Phase " & p.id & ": " & p.title))
