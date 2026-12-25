## devlog: 24 Dec 2026 S build.7 | A guide that runs | nimarray has a user guide: a page to start from, whose 48 examples are run on Nim 2, on JavaScript and on Nimony on every push, and again in the reader's browser at the press of a button.
## kind: build
import std/[strutils, strformat, os, tables]
import nimib
import ../blocks
import ../../tools/guide

nbInit
nb.usePost()
nb.builtWith("tools/guide.nim", "The tool that runs the guide's examples on the three targets, and writes the program for a browser.")
nb.builtWith("docs/guide.nim", "The page User guide.")
nb.builtWith("guide", "The examples of the guide, and what each prints.")
nb.builtWith("src/nimarray/compat/printing.nim", "What lets `echo a` print an array on Nimony.")

let here = docsDir / "devlog" / "data" / "a_guide_that_runs"
let root = docsDir.parentDir

proc table(file: string): OrderedTable[string, string] =
  ## A file of `what | value` lines.
  for line in readFile(here / file).splitLines:
    if line.startsWith("#") or "|" notin line: continue
    let parts = line.split("|", maxsplit = 1)
    result[parts[0].strip] = parts[1].strip

let counts = table("counts.txt")
let timings = table("timings.txt")
let floats = table("floats.txt")
func kb(bytes: string): string = $(bytes.parseInt div 1000)

nbText: &"""
## The finding

nimarray has a place to start: the [User guide](../../guide/). It goes from `import nimarray`
to a logistic regression in about fifteen minutes of reading, and ends with the reason for
each choice of syntax.

- **Its examples cannot go stale.** There are {counts["examples"]}, kept as
  {counts["files of guide/"]} small programs in `guide/`. On every push CI runs each on
  Nim 2, on JavaScript and on Nimony, and fails when one prints something else than the page
  shows.
- **A reader can run them too.** The page carries the library and
  {counts["examples run in the browser"]} of the examples compiled to JavaScript,
  {kb(counts["the same, gzipped, bytes"])} kB on the wire. A button runs them on the reader's
  device and says, for each, whether it printed there what the page shows.
- **Writing the guide found three things** a user would have met on the first day: `echo a`
  did not compile on Nimony (fixed here), a program on Nimony cannot compute at its top
  level (now said in the guide, with the program that works), and a very small float is
  written differently in a browser (filed).

## Why the examples are files

A page of this site is a notebook: its code runs when the page is built, on Nim 2. That
proves an example once, on one of three targets. The guide's promise is larger, so its
examples live outside the page, as programs a user could have typed:
"""

nbText "```nim\n" & readFile(root / "guide" / "views.nim").split("# ---- assign")[0].strip & "\n```\n"

nbText: """
A line `# ---- name` starts an example. What comes before the first is shared by the
examples of the file. Beside it, `views.txt` holds what each example prints, under the
same lines:
"""

nbText "```text\n" & readFile(root / "guide" / "views.txt").split("# ---- assign")[0].strip & "\n```\n"

nbText: """
The page shows the code from the first file and the text from the second. It runs nothing
itself, and it does not build if an example of `guide/` is not shown on it.

## The check

`nim r tools/guide.nim` puts every file in one program, each file a procedure, with a line
that announces each example before it runs. This is the start of what it writes:
"""

nbText "```nim\n" & checkProgram(guideFiles()).split("\nproc guide_computing")[0].strip & "\n```\n"

nbText: &"""
It compiles that program three times, runs it, cuts what it printed at the announcements
and compares each piece with the `.txt`. One program and not {counts["examples"]}, because
a compiler's start is what costs.

The procedure around each file is there for Nimony, which does not let a program call
something that can fail from its top level. One example is the exception: `guide/nimony.nim`
starts with `## whole program` and is compiled exactly as it is, on the three targets,
because it is the program the guide shows a Nimony user.

`--update` rewrites the `.txt` files from the run on Nim. The diff of that commit is then
the review: a change of the library that changes what a user sees shows up there, line by
line.

## What writing it found

### `echo a` on Nimony

The first example ended with `echo prices * bought`, and Nimony refused it. Nim 2's `echo`
turns each argument into text with `$`. Nimony's writes each with `write(stdout, x)`, and
its standard library has a `write` for strings, numbers, bools and enums. So the library
now gives it the others, in a compatibility module that is empty on Nim 2:
"""

nbText "```nim\n" & readFile(root / "src" / "nimarray" / "compat" / "printing.nim").strip & "\n```\n"

nbNote("""
Each `write` is one line over `$`. The lists are written out one by one (`seq[int]`,
`seq[float]`, `seq[bool]`, rows of floats) because a generic `write[T](f, s: seq[T])` does
not compile on Nimony: it checks the body of a generic when it is declared, and no `$` is
known there for every `T`. When Nimony's own `echo` learns to print these, the module goes.
""", nkNim, "Why it is written so")

nbText: &"""
### The top of a program

On Nim 2 a program is its lines. On Nimony the same lines are refused, *cannot call a
routine marked as `.raises` outside of a `try`..`except` block*, because nearly every array
function can fail. The guide says so in its section on the three targets and shows the
shape that works: the lines in a procedure marked `{{.raises: ArrayError.}}`, called inside
a `try`. A program built with `-d:nimarrayStop` needs neither.

### A float as text

The same `echo`, on the three targets:

| | prints |
|---|---|
| Nim 2, C | `{floats["nim (C)"]}` |
| Nim 2, JavaScript | `{floats["nim js"]}` |
| Nimony | `{floats["nimony"]}` |

The first and the last numbers differ on JavaScript. `$a` of an array uses Nim's `$` for
each float, so an array with very small or very large floats prints differently in a
browser. The numbers are the same; their text is not. The drawings do not have the problem
(`nimarray/draw` writes its own digits). Not fixed here: it is added to the step *Faster
loops, and what is left*, and the guide's examples stay away from such numbers.

## The button

In a browser Nim's `echo` is `console.log`. The program for the page is the check's
program with two changes: the announcements go to a list instead of being printed, and
while the examples run `console.log` is replaced by a function that adds to the same list.
Then the list is cut and compared exactly as the check does, against the texts of the
`.txt` files, which the program carries as a constant.

The script is {kb(counts["JavaScript of the examples and the library, bytes"])} kB,
{kb(counts["the same, gzipped, bytes"])} kB gzipped, most of it the library: every loop of
the CPU backend is compiled once for each dtype. In a headless Chromium the
{counts["examples run in the browser"]} examples took
{counts["milliseconds to run the 47 in headless Chromium"]} milliseconds, all the same as
on the page.

## A twin for agents

The page writes itself a second time, as Markdown: `guide/index.md`,
{counts["characters of the guide in Markdown (guide/index.md)"]} characters, the same text
and the same examples with what they print. It is now the first link of `llms.txt`, ahead
of the Reference: a coding agent that is asked to use nimarray needs the way in before the
index. Decision 0031 chose the Reference in Markdown and left the other pages as HTML; the
guide is the one page added, because it is the one written for a user.

## What it costs in CI

| | seconds |
|---|---|
| Nim and JavaScript, nothing compiled before | {timings["Nim and JavaScript, nothing compiled before"]} |
| Nimony, nothing compiled before | {timings["Nimony, nothing compiled before (its standard library already built)"]} |
| Nim and JavaScript, again | {timings["Nim and JavaScript, again"]} |
| Nimony, again | {timings["Nimony, again"]} |

Measured once, on the sandbox that built this step. The jobs *nim* and *nimony* each gain
one step, of about ten seconds, since CI compiles from nothing. The pages job compiles the
examples once more for the browser. What it catches: a change to the library that changes
what a user's first programs print, or stops them from compiling, on any of the three.

## What was checked and what was not

- The {counts["examples"]} examples print the same text on Nim 2.4.4 (C), with `nim js` on
  Node, and on Nimony at the pin; and in a headless Chromium through the page's button.
- The page was read at 390 pixels wide in the light and the dark mode.
- Not checked: a browser other than Chromium; `nimble install` (the guide tells a user to
  clone the repository and pass `--path`, which is what the check itself does); whether a
  newcomer finds the order of the sections right. That last one is for Pietro's review.

## What this changes for nimarray

- **A pull request that changes the public interface changes the guide**, its examples and,
  when a spelling changes, the section on the syntax (AGENTS.md, *The user guide*).
- `echo a` works on Nimony: `src/nimarray/compat/printing.nim`, exported by the entry point.
- The page *Nim 2 and Nimony* has two new rows (the top of a program, a float as text) and
  a changed one (`echo` of an object).
- The roadmap's *Faster loops, and what is left* gains one item: `$` of an array should
  write a float the same way on the three targets.
- `llms.txt` starts with the guide.

## Sources

- The decision records the section on the syntax quotes: [0026](../../decisions/#0026-indexing-with-brackets-is-nim-s-in-syntax-and-in-meaning),
  [0027](../../decisions/#0027-a-whole-axis-is-written-with-an-underscore),
  [0029](../../decisions/#0029-the-matrix-product-is-and-are-python-s-and-one-element-is-a-view).
- The posts the guide leans on: [Why arrays?](../why-arrays/) for the four reasons,
  [Why so many dimensions?](../why-many-dimensions/) for the pixel,
  [The first arrays](../the-first-arrays/) for the words,
  [How array formulas are written](../how-array-formulas-are-written/) for the formulas,
  [A standard way to draw an array](../a-standard-way-to-draw-an-array/) for the figures.
- Nimony's `echo`: `lib/std/syncio.nim` in [nim-lang/nimony](https://github.com/nim-lang/nimony), at the pin.
"""

nbSave
