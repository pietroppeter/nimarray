## The human decisions: the short record of what Pietro decides, read from the YAML files of
## `docs/data/human_decisions/` with yammy (decision 0044). The pages import this module for
## their data; `nim r tools/humandecisions.nim --check` (in CI) fails when an entry is not well
## made: a class that `classes.yaml` does not have, a decision record that does not exist, a
## text that is no longer short.
##
## The folder holds `classes.yaml`, what each class means, and one file of entries per step
## that recorded some (so two threads never write the same file).
import std/[algorithm, os, strutils]
import yammy

type
  HumanDecision* = object
    ## One decision: when, about what, in which context, what was decided, and its classes.
    at*: string        ## "2026-12-24 05:11", UTC
    phase*: int        ## the phase of the roadmap under way
    about*: string     ## the subject, in a word or two
    context*: string   ## what he was answering or looking at
    decision*: string  ## what he decided: a summary, not his words
    kind*: string      ## what sort of decision (a kind of `classes.yaml`)
    weight*: string    ## how much of it was his (a weight of `classes.yaml`)
    toward*: string    ## where it pushes, in the recorder's reading, or ""
    asked*: string     ## what he asked to have made clear first, or ""
    reverses*: string  ## what of his own it undoes, or ""
    corrects*: string  ## what of the agents' it sent back or overrode, or ""
    record*: string    ## the decision records that carry it: "0026" or "0021, 0022"
    source*: string    ## the end of the id of his message in the project, or ""
  Class* = object
    ## A class and what it means, with one decision as an example.
    name*, what*, example*: string
  Classes* = object
    kinds*, weights*, towards*: seq[Class]

const
  root = currentSourcePath().parentDir.parentDir
  decisionsDir* = root / "docs" / "data" / "human_decisions"
  maxText = 320  ## a context or a decision longer than this is not a short record

proc readClasses*(dir = decisionsDir): Classes =
  ## What each kind, weight and direction means.
  readFile(dir / "classes.yaml").fromYaml(Classes, strict = true)

proc entryFiles*(dir = decisionsDir): seq[string] =
  ## The files of entries, in the order of their names (which start with a date).
  for path in walkFiles(dir / "*.yaml"):
    if path.extractFilename != "classes.yaml": result.add path
  result.sort()

proc readDecisions*(dir = decisionsDir): seq[HumanDecision] =
  ## Every decision, oldest first.
  for path in entryFiles(dir):
    result.add readFile(path).fromYaml(seq[HumanDecision], strict = true)
  result.sort(proc (a, b: HumanDecision): int = cmp(a.at, b.at), order = Ascending)

func day*(d: HumanDecision): string = d.at[0 ..< 10]
func time*(d: HumanDecision): string = d.at[11 .. ^1]

func records*(d: HumanDecision): seq[string] =
  ## The numbers of the decision records the entry names.
  for part in d.record.split(','):
    if part.strip.len > 0: result.add part.strip

func names(classes: seq[Class]): seq[string] =
  for c in classes: result.add c.name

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
  let (kinds, weights, towards) = (classes.kinds.names, classes.weights.names, classes.towards.names)
  for d in decisions:
    let where = d.at & " (" & d.about & ")"
    if not d.at.wellDated: result.add where & ": `at` is not yyyy-mm-dd hh:mm"
    if d.about.len == 0: result.add where & ": no `about`"
    if d.context.len == 0: result.add where & ": no `context`"
    if d.decision.len == 0: result.add where & ": no `decision`"
    if d.context.len > maxText: result.add where & ": the context has " & $d.context.len & " characters, more than " & $maxText
    if d.decision.len > maxText: result.add where & ": the decision has " & $d.decision.len & " characters, more than " & $maxText
    if d.kind notin kinds: result.add where & ": kind `" & d.kind & "` is not in classes.yaml"
    if d.weight notin weights: result.add where & ": weight `" & d.weight & "` is not in classes.yaml"
    if d.toward.len > 0 and d.toward notin towards: result.add where & ": toward `" & d.toward & "` is not in classes.yaml"
    for number in d.records:
      if not recordExists(number): result.add where & ": no decision record " & number

func count*(decisions: seq[HumanDecision], kind = "", weight = "", toward = "", phase = -1): int =
  ## How many decisions have these classes; an empty one is not asked.
  for d in decisions:
    if (kind.len == 0 or d.kind == kind) and (weight.len == 0 or d.weight == weight) and
       (toward.len == 0 or d.toward == toward) and (phase < 0 or d.phase == phase): inc result

func asMarkdown*(d: HumanDecision, decisionsHref = ""): string =
  ## An entry as an item of a Markdown list: the time and the classes, the decision, then the
  ## context and whatever else the entry has.
  result = "- **" & d.time & " · " & d.kind & " · " & d.weight & "** · " & d.about & ". " & d.decision
  result.add "\n  *Context:* " & d.context
  if d.asked.len > 0: result.add " *Asked first:* " & d.asked
  if d.reverses.len > 0: result.add " *Reverses:* " & d.reverses & "."
  if d.corrects.len > 0: result.add " *Sent back:* " & d.corrects & "."
  if d.toward.len > 0: result.add " *Toward:* " & d.toward & "."
  if d.records.len > 0:
    let numbers = d.records.join(", ")
    result.add " *" & (if d.records.len == 1: "Record" else: "Records") & ":* " &
      (if decisionsHref.len > 0: "[" & numbers & "](" & decisionsHref & ")" else: numbers) & "."
  result.add "\n"

when isMainModule:
  let classes = readClasses()
  let decisions = readDecisions()
  let found = problems(decisions, classes)
  for line in found: echo "ERROR ", line
  for kind in classes.kinds:
    var n = 0
    for d in decisions:
      if d.kind == kind.name: inc n
    echo align($n, 4), "  ", kind.name
  echo decisions.len, " human decisions in ", entryFiles().len, " file(s), ", found.len, " problem(s)"
  if found.len > 0 and "--check" in commandLineParams(): quit 1
