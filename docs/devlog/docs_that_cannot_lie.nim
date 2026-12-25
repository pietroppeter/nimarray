## devlog: 24 Dec 2026 B tool.4 | Docs that cannot lie | The API reference is made from the source, and every example in it is run on every push.
## kind: tooling
import std/[strutils, strformat, os]
import nimib
import ../blocks
import ../../tools/apidoc

nbInit
nb.usePost()

# the one module the library had when this was written; the page Reference shows them all
let version = apiModule("nimarray/version")

nbText: &"""
## The finding

nimarray now has a page, [Reference](../../api/), that lists every name the library exports,
with its signature, what it does, and a small example. Nobody writes that page: a tool reads
the source and makes it. A check in CI runs every example and fails when one does not print
what it says, so the page cannot fall behind the code.

Today it is a short page: the library exports {version.symbols.len} name, `{version.symbols[0].name}`,
with {version.symbols[0].examples.len} example. That is the point of doing it now. The first array code is being written, and it arrives with the
rule already in place.

## Why now, and why not before

Pietro asked: nimaki and gleam-in-nim have no API reference and never missed one, should
nimarray have one, kept up to date, perhaps the way tabelline does it? And then: "I like docs
with small examples".

The difference is what each project is. nimaki has one entry point, `render`, and Gleam's
compiler is a program. nimarray is a library of a few hundred functions that people call by
name: the Array API standard alone has 226 entries. A reader needs to look one up.

## What a doc comment is

In Nim, a comment that starts with `##` under a declaration belongs to it: the compiler keeps
it, and tools can read it. This is the whole of `src/nimarray/version.nim`:
"""

nbText: "```nim\n" & readFile(docsDir / ".." / "src" / "nimarray" / "version.nim").strip & "\n```"

nbText: """
The comment holds two fences. The first, `nim`, is an example. The second, `text`, is what the
example prints. That pair is the unit of the reference: something to copy, and what to expect.

## How the page is made

`tools/apidoc.nim` is adapted from [tabelline's](https://github.com/pietroppeter/tabelline/blob/main/tools/apidoc.nim).
It does two things for each module under `src/`.

It asks the compiler which names are exported (`nim jsondoc`): their kind, their signature,
their line. The compiler is the one that knows, so a name cannot be missed or invented.

It takes the doc comment from the source file, as written. The compiler would render it as
reStructuredText; the pages are Markdown, so the tool reads the lines itself.

Here it runs on this page, on that module:
"""

nbCode:
  let m = apiModule("nimarray/version")
  for s in m.symbols:
    echo m.name, ": ", s.kind, " ", s.name
    echo "  signature: ", s.signatures[0]
    echo "  example:   ", s.examples[0].code
    echo "  prints:    ", s.examples[0].output

nbMermaid """flowchart LR
  SRC[src/, with doc comments] --> T[tools/apidoc.nim]
  T --> P[the page Reference]
  T --> C[the check in CI]
  COV[coverage map: the standard] --> C
""", "One reading of the source feeds the page and the check."

nbText: """
## How it stays true

A page made from the source cannot name a function that is gone. It can still be poor: a name
with no explanation, an example that no longer works. So `nim r tools/apidoc.nim --check` runs
in CI and fails on any of these.

| What it finds | Why it matters |
| --- | --- |
| A module or an exported name with no doc comment | The page would show a bare signature |
| A proc, func, template, macro or iterator with no example | Pietro reads examples first, and so do most people |
| An example with no `text` fence, or one that prints something else | The page would promise an output the code does not give |
| A function the coverage map calls done that no module exports | Two pages would disagree |

All the examples are put in one program, each in its own block, and compiled once. Here is the
check finding a wrong example, on a made-up doc comment:
"""

nbCode:
  let doc = """
Adds one.

```nim
echo 1 + 1
```
```text
3
```"""
  let ex = examplesOf(doc)[0]
  echo "the example: ", ex.code
  echo "it says it prints: ", ex.output

nbText: """
On the real library, the same example would fail the build with a line that says what it
printed and what the fence says. I tried the four failures by hand on a scratch module before
writing this: an undocumented constant, a proc without an example, a wrong output and an
example that does not compile each gave one `ERROR` line and a non-zero exit.
"""

nbNote("""
The check adds about five seconds to the Nim job of every run today (measured here: 4.5
seconds, of which most is compiling the tool). It grows slowly: one more compilation of the
library for all the examples together, and one `nim jsondoc` per module. The pages job runs
`nim jsondoc` per module too. I will measure again when the library has its first fifty
functions.
""", nkInfo, "What it costs")

nbNote("""
The examples run on Nim 2 only. They are there to show how a name is used. That a function
gives NumPy's values, on Nim, on Nimony and in JavaScript, is the referee's job
([The referee](../the-referee/)), and stays there.
""", nkWarning, "What it does not check")

nbText: """
## The reference and the coverage map

They answer different questions. The [coverage map](../../coverage/) follows the standard: 226
names that should exist, and where each stands. The reference follows the code: what exists
today, and how to call it. When a name on the reference is one of the standard's, the page
says which section it is in and links the map. When the map says a function is done, the
check wants to find it exported.
"""

nbNote("""
The rule that every function must have an example, and that CI fails without one, is mine:
Pietro asked for a reference kept up to date and said he likes small examples.
[Decision 0017](../../decisions/) is proposed until he says so.

**Pietro's answer** (24 December 2026): "I guess it might be too strict but we might have to
live and see. We can try to adopt it now and see if we need to allow for exceptions later".
The rule is adopted as a trial, and [decision 0017](../../decisions/) is accepted with his words.
""", nkQuestion, "For Pietro")

nbText: """
## What this changes for nimarray

- A pull request that exports a name writes its doc comment, and for a function its example
  with its output. The rules are in [For agents building nimarray](../../agents/), section *The API reference*.
- A line `# ---- name` in a module groups the names under it on the page.
- The step that designs the array concepts is the first to write under this rule.

## Sources

- [tabelline's `tools/apidoc.nim`](https://github.com/pietroppeter/tabelline/blob/main/tools/apidoc.nim)
  and its [Reference page](https://pietroppeter.github.io/tabelline/api/), which this adapts.
- [Nim's documentation comments and `jsondoc`](https://nim-lang.org/docs/docgen.html).
"""

nbSave
