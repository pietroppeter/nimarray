## The human decisions: the short record of what Pietro decides, read from the YAML files of
## `docs/data/human_decisions/` with yammy (decision 0044). The pages import this module for
## their data; `nim r tools/humandecisions.nim --check` (in CI) fails when an entry is not well
## made: a word that its enum does not have, a decision record or a phase that does not exist, a
## text that is no longer short.
##
## A field that holds one of a few words is an enum, so the file is refused where it is read, with
## the words there are. The folder holds `classes.yaml`, what each word means, and one file of
## entries per step that recorded some (so two threads never write the same file). A new subject
## is a value of `Subject` here and its line in `classes.yaml`.
import std/[algorithm, json, os, strutils]
import yammy

type
  Kind* = enum
    ## What sort of decision. The first value of each enum is a field that is not there.
    dkNone = "", dkStart = "start", dkSteer = "steer", dkDesign = "design", dkRule = "rule",
    dkReview = "review", dkGrant = "grant"
  Weight* = enum
    ## How much of the decision was his.
    dwNone = "", dwOwn = "own", dwChose = "chose", dwOk = "ok", dwHanded = "handed"
  Toward* = enum
    ## Where it pushes, in the recorder's reading.
    dtNone = "", dtFamiliar = "familiar", dtNim = "nim", dtSimple = "simple", dtShow = "show",
    dtLiving = "living", dtResearch = "research", dtWider = "wider", dtPlay = "play",
    dtFactory = "factory"
  Subject* = enum
    ## What it is about: the work, then the site, then the library.
    dsNone = "", dsGoal = "goal", dsFramework = "framework", dsRoadmap = "roadmap",
    dsAccess = "access", dsResearch = "research", dsSideQuests = "side quests",
    dsDocs = "docs", dsPosts = "posts", dsFigures = "figures", dsLook = "look",
    dsArrays = "arrays", dsDtypes = "dtypes", dsBackends = "backends",
    dsOperators = "operators", dsBrackets = "brackets", dsFunctions = "functions",
    dsDrawing = "drawing", dsErrors = "errors", dsSpeed = "speed", dsReference = "reference",
    dsDependencies = "dependencies", dsTargets = "targets", dsScope = "scope"
  HumanDecision* = object
    ## One decision: when, about what, in which context, what was decided, and its classes.
    at*: string        ## "2026-12-24 05:11", UTC
    phase*: int        ## the phase of the roadmap under way
    about*: Subject    ## the subject
    context*: string   ## what he was answering or looking at
    decision*: string  ## what he decided: a summary, not his words
    kind*: Kind        ## what sort of decision
    weight*: Weight    ## how much of it was his
    toward*: Toward    ## where it pushes, in the recorder's reading, or none
    asked*: string     ## what he asked to have made clear first, or ""
    reverses*: string  ## what of his own it undoes, or ""
    corrects*: string  ## what of the agents' it sent back or overrode, or ""
    record*: string    ## the decision records that carry it: "0026" or "0021, 0022"
    source*: string    ## the end of the id of his message in the project, or ""
  Class*[T] = object
    ## A word of an enum and what it means, some with one decision as an example.
    name*: T
    what*, example*: string
  Classes* = object
    kinds*: seq[Class[Kind]]
    weights*: seq[Class[Weight]]
    towards*: seq[Class[Toward]]
    subjects*: seq[Class[Subject]]

const
  root = currentSourcePath().parentDir.parentDir
  decisionsDir* = root / "docs" / "data" / "human_decisions"
  maxText = 320  ## a context or a decision longer than this is not a short record

proc readYaml*[T](path: string, x: typedesc[T]): T =
  ## The file as a `T`; a failure names the file, and for an enum the words it has.
  try:
    result = readFile(path).fromYaml(x, strict = true)
  except YamlError as e:
    # the empty word of an enum is a field that is not there, not one to write
    raise newException(YamlError, path.extractFilename & ": " & e.msg.replace("Expected one of: , ", "Expected one of: "))

proc readClasses*(dir = decisionsDir): Classes =
  ## What each kind, weight, direction and subject means.
  readYaml(dir / "classes.yaml", Classes)

proc entryFiles*(dir = decisionsDir): seq[string] =
  ## The files of entries, in the order of their names (which start with a date).
  for path in walkFiles(dir / "*.yaml"):
    if path.extractFilename != "classes.yaml": result.add path
  result.sort()

proc readDecisions*(dir = decisionsDir): seq[HumanDecision] =
  ## Every decision, oldest first.
  for path in entryFiles(dir):
    result.add readYaml(path, seq[HumanDecision])
  result.sort(proc (a, b: HumanDecision): int = cmp(a.at, b.at), order = Ascending)

func day*(d: HumanDecision): string = d.at[0 ..< 10]
func time*(d: HumanDecision): string = d.at[11 .. ^1]

func records*(d: HumanDecision): seq[string] =
  ## The numbers of the decision records the entry names.
  for part in d.record.split(','):
    if part.strip.len > 0: result.add part.strip

proc phases(): int =
  ## How many phases the roadmap has.
  parseFile(root / "docs" / "data" / "roadmap.json")["phases"].len

proc unexplained[T](classes: seq[Class[T]]): seq[string] =
  ## The words of an enum that `classes.yaml` does not explain, or explains twice.
  for word in T:
    if ord(word) == 0: continue
    var n = 0
    for c in classes:
      if c.name == word and c.what.len > 0: inc n
    if n != 1: result.add "classes.yaml: `" & $word & "` (" & $T & ") is explained " & $n & " times, not once"

func wellDated(at: string): bool =
  if at.len != 16: return false
  for i, c in at:
    let want = case i
      of 4, 7: '-'
      of 10: ' '
      of 13: ':'
      else: '0'
    if want == '0':
      if c notin Digits: return false
    elif c != want: return false
  true

proc recordExists(number: string): bool =
  for _ in walkFiles(root / "docs" / "decisions" / (number & "-*.md")): return true

proc problems*(decisions: seq[HumanDecision], classes: Classes): seq[string] =
  ## What is wrong with the entries, one line each; empty when all is well.
  result.add unexplained(classes.kinds) & unexplained(classes.weights) &
    unexplained(classes.towards) & unexplained(classes.subjects)
  let nPhases = phases()
  for d in decisions:
    let where = d.at & " (" & $d.about & ")"
    if not d.at.wellDated: result.add where & ": `at` is not yyyy-mm-dd hh:mm"
    if d.about == dsNone: result.add where & ": no `about`"
    if d.context.len == 0: result.add where & ": no `context`"
    if d.decision.len == 0: result.add where & ": no `decision`"
    if d.context.len > maxText: result.add where & ": the context has " & $d.context.len & " characters, more than " & $maxText
    if d.decision.len > maxText: result.add where & ": the decision has " & $d.decision.len & " characters, more than " & $maxText
    if d.kind == dkNone: result.add where & ": no `kind`"
    if d.weight == dwNone: result.add where & ": no `weight`"
    if d.phase notin 0 ..< nPhases: result.add where & ": the roadmap has no phase " & $d.phase
    for number in d.records:
      if not recordExists(number): result.add where & ": no decision record " & number

func count*(decisions: seq[HumanDecision], kind = dkNone, weight = dwNone, toward = dtNone, about = dsNone, phase = -1): int =
  ## How many decisions have these classes; one that is not given is not asked.
  for d in decisions:
    if (kind == dkNone or d.kind == kind) and (weight == dwNone or d.weight == weight) and
       (toward == dtNone or d.toward == toward) and (about == dsNone or d.about == about) and (phase < 0 or d.phase == phase): inc result

func asMarkdown*(d: HumanDecision, decisionsHref = ""): string =
  ## An entry as an item of a Markdown list: the time and the classes, the decision, then the
  ## context and whatever else the entry has.
  result = "- **" & d.time & " · " & $d.kind & " · " & $d.weight & "** · " & $d.about & ". " & d.decision
  result.add "\n  *Context:* " & d.context
  if d.asked.len > 0: result.add " *Asked first:* " & d.asked
  if d.reverses.len > 0: result.add " *Reverses:* " & d.reverses & "."
  if d.corrects.len > 0: result.add " *Sent back:* " & d.corrects & "."
  if d.toward != dtNone: result.add " *Toward:* " & $d.toward & "."
  if d.records.len > 0:
    let numbers = d.records.join(", ")
    result.add " *" & (if d.records.len == 1: "Record" else: "Records") & ":* " &
      (if decisionsHref.len > 0: "[" & numbers & "](" & decisionsHref & ")" else: numbers) & "."
  result.add "\n"

func inOneLine*(d: HumanDecision, decisionsHref: string): string =
  ## An entry as a short item of a list: what was decided, its subject and its records.
  result = "- " & d.decision & " *(" & $d.about & ")*"
  if d.records.len > 0: result.add " [" & d.records.join(", ") & "](" & decisionsHref & ")"
  result.add "\n"

func ofPhase*(decisions: seq[HumanDecision], phase: int, weights: set[Weight], decisionsHref: string): string =
  ## The decisions of a phase that have one of these weights, one line each, as a Markdown list.
  for d in decisions:
    if d.phase == phase and d.weight in weights: result.add d.inOneLine(decisionsHref)

when isMainModule:
  var classes: Classes
  var decisions: seq[HumanDecision]
  try:
    classes = readClasses()
    decisions = readDecisions()
  except YamlError as e:
    quit "ERROR " & e.msg, 1
  let found = problems(decisions, classes)
  for line in found: echo "ERROR ", line
  for kind in classes.kinds:
    var n = 0
    for d in decisions:
      if d.kind == kind.name: inc n
    echo align($n, 4), "  ", $kind.name
  echo decisions.len, " human decisions in ", entryFiles().len, " file(s), ", found.len, " problem(s)"
  if found.len > 0 and "--check" in commandLineParams(): quit 1
