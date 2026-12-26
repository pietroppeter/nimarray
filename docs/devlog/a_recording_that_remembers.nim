## devlog: 26 Dec 2026 12:50 build.28 | A recording that remembers | A model that took three quarters of a second to learn takes eight thousandths. The backend that records had been computing its whole past, again and again.
## kind: build
import std/[strutils, strformat, os, tables]
import nimib
import narry
import ../blocks

nbInit
nb.usePost()
nb.builtWith("tests/test_tape.nim", "The tests of the tape: programs made by chance, on both backends.")

let here = docsDir / "devlog" / "data" / "a_recording_that_remembers"
proc read(file: string): Table[(string, int), (float, float)] =
  ## What speed.nim printed: microseconds on the CPU backend and on the tape.
  for line in lines(here / file):
    let p = line.split(" | ")
    if p.len == 4: result[(p[0], parseInt(p[1]))] = (parseFloat(p[2]), parseFloat(p[3]))
let (now, js, before) = (read("c.txt"), read("js.txt"), read("before.txt"))

proc ms(micro: float): string =
  if micro < 10: &"{micro / 1000:.4f}"
  elif micro < 1000: &"{micro / 1000:.2f}"
  elif micro < 10_000: &"{micro / 1000:.1f}"
  else: insertSep(wholeNumber(micro / 1000), ',')

const (fit, step, formula, down, life) = ("a logistic regression", "a step of the optimiser", "a formula and its sum", "a step down, in place", "a round of life")

nbText: &"""
This is the first building step of [the GPU phase](../the-plan-for-a-gpu/), and there is no GPU in it. A GPU backend will write down what a program asks, and compute later. narry has a small backend that does this on the processor, `bkTape`, *the tape*. What is wrong
with the tape would be wrong on a GPU, where it is harder to see.

## In short

- **The tape forgot.** It kept the numbers of the array you read, and threw away what it had computed for the others. Now it keeps the numbers of every array your program still holds. A logistic regression on 10,000 rows took {ms(before[(fit, 10000)][1])} ms on it, and
  takes {ms(now[(fit, 10000)][1])}.
- **It can be written to.** `w -= step`, `a[0] = 1` and a write into a slice failed there. Now they do what they do on the CPU backend, and 1,368 more of our cases from NumPy run on the tape. All pass.
- **No program needs a new word.** The one we feared, *compute this now*, is not there.
- **As a way to be faster on the processor, recording does not pay.** It wins with one long formula on a million numbers, and loses with a model.

## What the tape does

Nothing is computed until a number is needed:
"""

nbCode:
  let x = asarray([1.0, 2.0, 3.0], backend = bkTape)
  let y = x * 10.0          # written down
  let z = y + 1.0           # written down
  echo z                    # now both run

nbText: """
Each operation is a **step**: what to do, and which steps it reads. An array is a name for a step. To read `z`, the tape goes back from its step to all the steps that lead there, and runs them in order.

## Keep what somebody holds

Here is a loop that learns, as an optimiser does:

```nim
for round in 1 .. 40:
  let slope = w - aim
  speed = speed * 0.5 + slope
  w = w - speed * 0.1
  echo sum(slope * slope)       # a number is read
```

In every round the number that is read needs `w`, `w` needs the `speed` of the round before, and that needs the one before it. The old tape kept only the sum. So round 40 computed 40 rounds.

When the tape runs, it knows of each step who on the tape reads it. After the last of these has read it, one question is left: **does the program still hold it?** Nim can answer, because it counts who refers to an object. `alone` is that question:

```nim
template readOnce(r: int) =
  left[r] = left[r] - 1
  if left[r] == 0:
    if t.steps[r].kind != skHeld and not alone(t.steps[r]):
      keep(t.steps[r], done[r])
    done[r] = none
```

If the program holds it, the step gets its numbers and forgets what it was made from (`keep`). If nobody does, the memory goes.

For the count to be right, a step has to stop referring to what it reads as soon as it runs. That raised two problems, and both were found by looking for them.

**A run that fails.** An index out of range is found when the tape runs. By then some steps had forgotten what they read, and the next reading found nothing there. Now a failure gives everything back before it is reported:

```nim
try: runAll(t)
except ArrayError as e:
  giveBack(t)
  fail(e.msg)
```

**Large arrays still forgot.** The plan had tried this with 650 numbers. With 10,000 the optimiser was slow again. Above a certain size the tape runs several operations together, a block of items at a time, so that what is in between never leaves the processor's fast
memory. And what is in between was never written anywhere, also when the program held it. Now the tape asks before it starts which of the steps in between are held, and writes those out as well.
"""

block:
  var t = "| | The tape before | The tape now | The CPU backend |\n| --- | ---: | ---: | ---: |\n"
  for (name, n, label) in [(step, 100, "Optimiser, a step, 100 numbers"), (step, 1000, "The same, 1,000"), (step, 10000, "The same, 10,000"),
                           (fit, 100, "Logistic regression, 100 rows"), (fit, 10000, "The same, 10,000")]:
    t.add &"| {label} | {ms(before[(name, n)][1])} | {ms(now[(name, n)][1])} | {ms(now[(name, n)][0])} |\n"
  nbText: &"""
{t}
Milliseconds. The optimiser takes 30 steps, and before this change every further step cost more than the last.

In a browser nobody counts who holds an object, so `alone` always answers no. There the tape keeps everything it computes, and JavaScript throws it away when no array refers to it. It runs one operation at a time, since each one's numbers are wanted. A step of the optimiser on
10,000 numbers takes {ms(js[(step, 10000)][1])} ms on the tape, and {ms(js[(step, 10000)][0])} on the CPU backend.

## A write, where nothing is written

On the CPU backend a slice is a **view**: it shares the numbers of its array, so a write into one is seen by the other. The tape has no numbers to share. How can it do the same?
"""

nbCode:
  let w = asarray([[1, 2, 3], [4, 5, 6]], backend = bkTape)
  let row = w[1]            # a part of w
  let column = w[_, 0]      # another
  let sum1 = sum(w)         # computed from w as it is here
  row[0] = 40               # a write into a part
  w -= 1                    # a write into the whole
  echo w
  echo row, " ", column, " ", sum1

nbText: """
Steps never change. **A write is a new step, which makes the whole array again with the write in it.** What changes is which step the name `w` stands for.
"""

nbMermaid("""
flowchart TD
  A["w, as it was given"] --> S["sum1 = sum(w)"]
  A --> B["w with 40 written in row 1"]
  B --> C["w - 1"]
  C --> R["row: row 1 of it"]
  C --> K["column: column 0 of it"]
""", "**The program above, on the tape.** Each box is a step, and an arrow goes to a step that reads it. The name `w` stood for the first box, then for the second, then for the third. `sum1` still reads the first one, which nobody has changed. The two parts are read from the last.")

nbText: """
So the tape needs to know two things about an array: which step it stands for now, and, for a part, how it is read from the whole. They are in a `Place`:

```nim
Place = ref object
  step: Step          # what computes it now
  writes: int         # how many writes so far
  locked: bool        # read-only
  # for a part of another array:
  whole: seq[Place]   # the array it is a part of
  path: seq[Reading]  # a slice, a transpose, ...
  strides: seq[int]
  stretched: bool     # broadcast: read-only
  seen: int           # the writes it knows of
```

Two names of one array have the same `Place`. That is why, after `let b = a`, a write into `a` is seen in `b`.

A part of a part has a longer path, and always the same whole. Before a part is used, it compares `seen` with the `writes` of the whole. If there were more, it is read again, by the same path.

And when a write runs? The path is walked on the CPU backend's array, where each reading is a real view, and the last view is written into:

```nim
var part = result            # the whole, or a copy of it
for way in path:
  part = read(part, way.call, way.ints)
case s.call
of cWrite: write(part, x[1])
of cWriteWhere: writeWhere(part, x[1], x[2])
else: scatter(part, x[1], s.ints[0], s.ints[1], x[2])
```

The copy is needed only when somebody else can see the old numbers, such as `sum1` before it has run. And `w -= 1` needs none of this: the write fills the whole of `w`, so `w` just becomes the step `w - 1`.
"""

nbNote("""
PyTorch has the same idea, and calls it [functionalization](https://docs.pytorch.org/docs/stable/generated/torch.func.functionalize.html): a program with writes becomes one without, for compilers that want none. JAX lets the user type it: [`x.at[0].set(1)`](https://docs.jax.dev/en/latest/_autosummary/jax.numpy.ndarray.at.html)
gives a new array, and `x[0] = 1` is an error.
""", nkReference, "How others do it")

nbText: """
### Is it right?

Writes and parts can meet in more ways than one thinks of. So a test lets chance decide. It takes a table of 24 numbers on both backends, and 40 times over it slices, transposes, flips, reshapes, writes into a part, or computes something new from it. After that every name must hold the same numbers on the
two. 60 such programs run with the tests, and we ran 3,000 once.

At the 61st they found a difference. On the CPU backend `m.T * 2` lies in memory column by column, as `m.T` does. To read it as one row the backend has to copy it, and a write into the copy is not seen by the table. The tape does not know how numbers will lie, takes them to be row by row, and so
answers with a part. The Array API standard lets a library choose here. We leave it as it is, and [say so](../../decisions/#0116-a-backend-that-records-remembers-what-it-computed-and-records-every-write): a program that needs a copy writes `copy = true`. With that said in the test, all 3,000 agree.

The cases from NumPy tell the same story. The tape had to leave out 1,368 of 19,356, because they write. Now it runs them all.

## Is it worth recording on the processor?

The tape sees the whole formula before it computes. On a GPU that will be worth a lot. Is it also on a processor, so that narry should always record?
"""

block:
  var t = "| | Items | CPU backend | Tape | Tape beside it |\n| --- | ---: | ---: | ---: | ---: |\n"
  for (name, n, label) in [(formula, 1000, "A formula and its sum"), (formula, 100000, ""), (formula, 1000000, ""), (step, 1000, "A step of the optimiser"), (step, 100000, ""), (step, 1000000, ""),
                           (fit, 100, "A logistic regression, rows"), (fit, 10000, ""), (fit, 100000, ""), (life, 1024, "A round of life, cells"), (life, 1048576, "")]:
    let (cpu, tape) = now[(name, n)]
    t.add &"| {label} | {insertSep($n, ',')} | {ms(cpu)} | {ms(tape)} | {tape / cpu:.1f} |\n"
  let (cpu, tape) = now[(formula, 1000000)]
  nbText: &"""
{t}
Milliseconds, and how many times as long the tape takes. The formula is `sum((a * b + 1) * (a - b) / (b * b + 2))`.

**Once it wins.** With a million numbers the formula takes {ms(tape)} ms in place of {ms(cpu)}, because blocks of 8,192 stay in fast memory. Blocks were of 1,024 until today; larger ones cost less to manage, and were as fast or faster at most sizes.

**Everywhere else it is slower or the same.** Small arrays pay for writing steps down. Large ones, in a model, spend their time in matrix products, exponentials and sums, which a tape does not make faster. So the answer to the question on the roadmap is no: the CPU backend goes on computing when it is asked. For a
long formula there is [`oneLoop()`](../a-plugin-that-knows-arrays/), on Nimony.

A tape has a bad side too. Write one number, read one number, and so on, in an array of 1,000: {now[("a number written, then read", 1000)][1]:.1f} µs a round, where the CPU backend takes {now[("a number written, then read", 1000)][0]:.1f}, because each write copies the array. On a GPU it will be worse.

## What this changes for narry

- The tape has every capability but two: it has no strides to show, and does not write over an operand. A backend on a GPU can start from it.
- [Decision 0116](../../decisions/#0116-a-backend-that-records-remembers-what-it-computed-and-records-every-write) says all this, and replaces what 0053 and 0058 said about the tape. It is proposed.
- The examples may write `w -= step` again: the rule against it is gone from [the page for agents](../../agents/).
- The next step of the phase that waits for nobody is *What is a right answer in float32?*

## Sources

- The code is `src/narry/backends/tape.nim`, and the tests are below.
- The times are from `speed.nim` and `measure.sh`, below: one core of a shared machine in the cloud, the best of a few runs, on 26 December 2026. *Before* is the library at commit `5d80d780`, built and run in the same minutes. Read the ratios.
- Not measured: the memory that the kept arrays take. A program that holds many arrays holds their numbers too, as on the CPU backend.
- Decisions [0053, 0054 and 0058](../../decisions/) for what the tape did until today.
"""

nbSave
