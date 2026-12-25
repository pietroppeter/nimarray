## devlog: 25 Dec 2026 D plan.2 | The plan for phase 2 | The rest of the standard, then speed: what we will build, what we will read first, which side quests run beside it, and why in this order.
## kind: plan
import std/[json, os, strformat, strutils, sequtils, tables]
import nimib
import ../blocks
import nimarray
include nimarray/compat/canfail

let plan = parseFile(docsDir / "devlog" / "data" / "the_plan_for_phase_2" / "plan.json")
var steps: OrderedTable[string, JsonNode]
for s in plan["steps"].getElems & plan["side"].getElems: steps[s["id"].getStr] = s

func plural(n: int, one, many: string): string = $n & " " & (if n == 1: one else: many)

var kinds = initCountTable[string]()
for s in plan["steps"]: kinds.inc s["kind"].getStr
let core = plan["core"]
let coreDone = core["done"].getInt
let coreStarted = core["started"].getInt
let corePlanned = core["planned"].getInt
let milestone = plan["milestone"]

nbInit
nb.usePost()

nbText: &"""
Phase 2 finishes the core of the Array API standard, then makes it fast. This post says what we
plan to do and why, before most of it is built, so that the plan can be argued with.

In short:

- **{plural(kinds["build"], "build step", "build steps")}, {plural(kinds["research"], "research step", "research steps")} and {plural(plan["side"].len, "side quest", "side quests")}**, in {plan["order"].len} stretches. The steps of a stretch run at the same time. (The rest: this plan, the milestone, and one step of tooling.)
- **Reading comes before each hard choice**: how to index with an array, how to store a complex number, how to make a loop fast.
- **Functions first, speed last.** A kernel is made fast once, when all the functions that use it exist.

## What the phase is for

The standard has {coreDone + coreStarted + corePlanned} names in its core. On the day of this post {coreDone} are done,
{coreStarted} are started (they work, but miss a piece, nearly always complex numbers) and {corePlanned} are not there.
The phase ends at milestone **{milestone["id"].getStr}, {milestone["title"].getStr}**: {milestone["proof"].getStr}

Two extensions of the standard, linear algebra and Fourier transforms, are phase 4.

## The order
"""

var table = "| Stretch | Steps | Beside them |\n| --- | --- | --- |\n"
proc names(ids: JsonNode, withKind = true): string =
  ids.getElems.mapIt(steps[it.getStr]["title"].getStr &
    (if withKind: " (" & steps[it.getStr]["kind"].getStr & ")" else: "")).join("<br>")
for i, o in plan["order"].getElems:
  table.add &"""| **{i + 1}. {o["title"].getStr}** | {names(o["steps"])} | {names(o["side"], false)} |""" & "\n"
nbText: table

nbText: """
A stretch does not wait for its side quests. Some steps wait for others, and these are the
waits that decide the order:
"""

block:
  var text = "flowchart LR\n"
  var named: seq[string]
  proc node(id: string): string =
    if id in named: return id
    named.add id
    # the short names, so that the diagram can be read on a phone
    let title = id.replace("-", " ")
    # research in round boxes, everything else in square ones
    if steps[id]["kind"].getStr == "research": id & "([\"" & title & "\"])" else: id & "[\"" & title & "\"]"
  for s in plan["steps"]:
    for n in s{"needs"}.getElems:
      text.add "  " & node(n.getStr) & " --> " & node(s["id"].getStr) & "\n"
  nbMermaid text, "What waits for what, by the short names of the steps. A round box is research, a square one is a build step; the arrow goes from what comes first to what waits for it. A step that waits for nothing is not drawn."

nbText: """
## Stretch 1: Fill in the functions

Three build steps start together, because they add different things:

- **What the formulas wait for.** Phase 1 collected real formulas and wrote down what each one
  lacked. The small gaps are closed first: they are what a user meets first.
- **The rest of the elementwise functions**: the trigonometric ones, rounding, bit operations
  and more. Many names, one pattern, NumPy's values for each.
- **Casting and the limits of a dtype**: which conversions are allowed, and what is the
  largest number an array can hold.

They change the same few files, so they will meet when they merge. We accept that: each adds
its own functions, and a conflict there is two lists to join.

The side quest beside them is a **Mandelbrot set** drawn by broadcasting. It uses the library
as a user would, while it is being filled in.

## Stretch 2: Choose items

Today a condition on an array is written with `where`:
"""

nbCode:
  let z = asarray(@[-2.0, -0.5, 0.0, 1.5])
  echo z < 0.0
  echo where(z < 0.0, zerosLike(z), z)

nbText: """
The first line printed is a **mask**: an array of bools, one per item. In NumPy the mask can go
between the brackets, `z[z < 0] = 0`, and that is how people write it. Three questions make it
a hard step:

- What does `a[mask]` give? Its length depends on the numbers, so a backend that only records
  what to do cannot know the shape of the answer.
- What do two arrays of integers between the brackets mean? NumPy pairs them; other languages
  take every combination. NumPy's rule is a well known source of surprises.
- How is it spelled in Nim, where brackets already have a meaning?

In phase 1 a syntax was proposed before we had read how others write it, and it had to be
changed. So this time the **research on indexing** runs during the first stretch and ends
before the build step starts.

The rest of **creation, manipulation and sets** runs beside it: `meshgrid`, `roll`, `tile`,
the other `unique` functions. Most can be written from what a backend already answers.

The side quest is **missing values**. A mask is also how some libraries say that a number is
not there, so it looks at the same tool from the other side.

## Stretch 3: Complex numbers

A complex number is a pair of floats, a real and an imaginary part. Adding two of them is
easy. The rest has traps: a division can overflow in the middle although the answer is small, a
square root has two answers and must always pick the same one, and the sign of a zero decides
which.
"""

nbText: &"""
{coreStarted} names of the core are started and not done, and nearly all of them wait for this one step. It
still comes last among the functions, because it widens every kernel: done earlier, each
function added after it would have to be widened again.

It has its own **research** first, because of a choice that is costly to undo: how a complex
array sits in memory. Pairs side by side are what NumPy and C do; two separate buffers may
suit JavaScript, which has no complex type. Both will be tried as toys and timed.

Two side quests run beside it, and both measure something the next stretch needs: a **plugin**
for Nimony that sees a whole expression and reuses its temporary arrays, and **the price of a
small array**, where the work is ten numbers and nearly all the time goes elsewhere.

## Stretch 4: Speed

Two things are slow, and each is a step:

- **No temporaries.** `a + b * c` first makes an array for `b * c`, then another for the sum.
  A [side quest](../what-does-a-plus-b-times-c-cost/) measured it: more than twice the time of
  one loop by hand.
- **Faster loops.** [Another](../are-smaller-strides-faster/) found that adding two transposed
  arrays takes four times as long as adding them the plain way round, because the loop walks
  memory against the grain.

Our own measurements say where the time goes. What we have not read is how the others solved
it, and why they chose so differently: NumPy, Eigen, Julia and JAX have four different answers.
That is the third **research** step, and it rewrites these two steps with what it finds.

The side quest is **a sound as a picture**: a spectrogram, which needs complex numbers and a
small Fourier transform. It tries the new dtype on something real and is a first look at phase 4.

## Stretch 5: Close the phase

The milestone post counts the coverage map on the page, looks back at the phase, and looks at
the split into phases. The plan of phase 3 gets an article like this one.

## What can go wrong

- **The phase grows while it runs**, as phase 1 did. A step found on the way goes to the phase
  it belongs to, not to this one, unless the milestone needs it.
- **A step becomes a drawer for leftovers.** *Faster loops* was one. What a step leaves
  undone is written into the step that will build it.
- **JavaScript is too slow with complex numbers.** Then the research says how slow, and the
  step ships the plain version with its number.
- **Speed changes a value.** The order in which floats are added changes the last digits. The
  referee compares every value again after each change, and a faster loop that changes one is
  not merged.

## What waits for Pietro
"""

nbNote("""
We put the functions before the speed. The cost: what is slow today stays slow until the
fourth stretch, transposed arrays included. The other order would make things fast sooner, and
some kernels would be made fast twice, once now and once when complex numbers arrive. If speed
should come first, the fourth stretch moves up and the plan still holds.
""", nkQuestion, "For Pietro: functions first, then speed?")

nbNote("""
*A real photograph* was first on the list of side quests. It needs a picture of our own, so it
left the short list and waits in the pool until there is one.
""", nkQuestion, "For Pietro: a photograph")

nbText: """
Two records will also come out of this phase that change what a user types: how to index with
an array, and how to write a complex number. The research posts will propose them with real
formulas typed each way.

## What this changes for nimarray

- The [roadmap](../../roadmap/) shows the order of the phase, and what each step waits for.
- Every phase opens with an article like this one, and the post that closes a phase links it
  instead of listing the next steps (decision 0050, on the [decisions](../../decisions/) page).
- Three research steps are new: indexing with arrays, complex numbers, and fast loops.
- The short list of [side quests](../../side-quests/) is now the ones that run beside this phase.

## Sources

- The steps, their order and the counts are a copy of the [roadmap](../../roadmap/) and the
  [coverage map](../../coverage/) on the day of the post (`plan.json`, in the fold below).
- The times are from [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) and
  [Are smaller strides faster?](../are-smaller-strides-faster/), which say how they were taken.
- What this post says about NumPy, Eigen, Julia and JAX is general knowledge, not checked
  here: checking it is the job of the research steps.
"""

nbSave
