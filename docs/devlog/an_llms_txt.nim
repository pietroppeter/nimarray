## devlog: 24 Dec 2026 Q tool.5 | An llms.txt, and the Reference in Markdown | The site now serves a small map for coding agents and the Reference as Markdown and JSON, a file per module; all of it is rebuilt from the source, and a check fails when a file is too long to be read whole.
## kind: tooling
import std/[strutils, strformat, os, tables, sequtils]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import ../../tools/[apidoc, agentfiles]

nbInit
nb.usePost()
nb.builtWith("docs/llms.nim", "The module that writes the files for agents when the site is built.")
nb.builtWith("tools/agentfiles.nim", "The check that runs in CI.")

let here = docsDir / "devlog" / "data" / "an_llms_txt"

# the files and their lengths, as the check printed them on the site built for this post
type Row = object
  file: string
  chars: int
var rows: seq[Row]
for line in readFile(here / "sizes.txt").splitLines:
  let parts = line.splitWhitespace
  if parts.len == 2 and parts[0].allCharsInSet(Digits): rows.add Row(file: parts[1], chars: parts[0].parseInt)
let total = rows.mapIt(it.chars).foldl(a + b)
let longest = rows[0]
let llmsRow = rows.filterIt(it.file == "llms.txt")[0]
let nMarkdown = rows.countIt(it.file.endsWith(".md"))
doAssert longest.chars < limit, "the text says every file is under the limit"

func n(x: int): string = insertSep($x, ',')

nbText: &"""
## The finding

The site has a new front door for readers that are programs. Pietro chose it this afternoon
among the four options of [Docs that agents can read](../docs-for-agents/) (option B, decision
0031), and this step builds it:

- **[llms.txt](../../llms.txt)**, at the root of the site: a map in Markdown,
  {n(llmsRow.chars)} characters, that says what nimarray is and where to read about it.
- **The Reference in Markdown**: [an index](../../api/index.md) with one line per exported
  name, and a file per module, such as [nimarray/functions](../../api/nimarray-functions.md).
  The same as JSON, beside each.
- **The coverage map in Markdown**: [one line per function](../../coverage/index.md) of the
  standard, with its status.

That is {rows.len} files an agent can reach from `llms.txt`, {nMarkdown} of them Markdown. The
longest is `{longest.file}`, {n(longest.chars)} characters. The research post had found that
one agent's fetch tool hands over 100,000 characters of a page and drops the rest, so the
Reference page lost its last module. Now no file is longer than {n(limit)}, and CI fails when
one is.

Pietro added one thing while this was being built: **"LLMs.txt needs to be kept updated while
the library progresses"**. Most of this post is about how that is done.
"""

nbMermaid """
flowchart TD
  S[the source: src/] --> A[tools/apidoc.nim]
  A --> R[Reference, the page for people]
  A --> M[Reference in Markdown and JSON]
  P[the list of pages, the posts, the pin, the coverage map] --> L[llms.txt]
  M --> L
  L --> C[tools/agentfiles.nim, the check in CI]
""", "Everything an agent reads is made from what the site already has, when the site is built. The check reads the result."

nbText: """
## What an agent gets

An agent that is told "the docs are at `llms.txt`" fetches that file first. It is short, and
its links lead to Markdown. This is the one built for this post, whole:
"""

nbFold "llms.txt, as built on 24 December 2026":
  nbText "````markdown\n" & readFile(here / "llms-24-dec.txt") & "\n````"

nbText: """
Its shape is the one of the [llms.txt proposal](https://llmstxt.org/), version 2.1: a title, a
summary in a quote, a `Base URL:` line, then sections of links. The section called *Optional*
has a meaning in the proposal: a reader short of room can skip it. The dated posts are there.

The links of *Use it* lead to the Reference. The index has one line per name, so an agent
finds a name without reading every module. This is how it starts:
"""

block:
  let index = readFile(docsDir / "api" / "index.md").splitLines
  var cut = 0
  for i, line in index:
    if line.startsWith("- `"): cut = i; break
  nbText "```markdown\n" & index[0 ..< min(cut + 6, index.len)].join("\n") & "\n...\n```"

nbText: """
And a module's file has, for each name, what the Reference page has: the signatures, the doc
comment, the example and what it prints. This is the smallest module, whole:
"""

nbText "````markdown\n" & readFile(docsDir / "api" / "nimarray-version.md").strip & "\n````"

nbText: &"""
## Every file, and how long it is

A length is counted in characters, as the fetch tool counted.
"""

block:
  let t = tabella(rows):
    colsLabel {"file": "File", "chars": "Characters"}
    fmtInteger "chars"
    grandSummaryRows:
      total: agg.sum
    optCssTheme()
  nbTable t

nbNote(&"""
The whole Reference is now about {n(total - llmsRow.chars)} characters across the files, more
than one fetch could ever hold. Split by module, an agent that wants `sum` reads the index
and one module.
""", nkDone, "Read whole")

nbText: """
## How it stays up to date

A file that somebody has to remember to edit falls behind. So almost nothing in these files
is typed: `docs/llms.nim` writes them every time the site is built, and each part is read
from the place that already has it.

| Part of `llms.txt` | Read from |
|---|---|
| the version | `src/nimarray/version.nim` |
| the standard and NumPy it is measured against | `reference/PIN` |
| how many names of the standard are done | `docs/data/coverage.json` |
| the modules and what each is | the source, by `tools/apidoc.nim` |
| the living pages | `sitePages` in `docs/site.nim` |
| the posts | the first two lines of each post |
| the summary and the things to know first | written by hand, in `docs/llms.nim` |

Two pieces of this are new.

**One list of pages.** The home page had its cards written in the page, and `llms.txt` would
have needed the same list again. Now both read `sitePages`:
"""

block:
  let source = readFile(docsDir / "site.nim")
  let a = source.find("  SitePage* = object")
  let b = source.find("const sitePages*")
  let c = source.find("\n", source.find("SitePage(group: \"Use it\", title: \"Coverage map\""))
  let d = source.find("\n", c + 1)
  nbText "```nim\n" & source[a ..< b].strip(leading = false) & "\n\n" & source[b .. d].strip(leading = false) & "\n  ...\n]\n```"

nbText: """
A new living page adds a line there and gets its card and its line in `llms.txt` at once. If
it does not, the check below fails, because it finds a page that `llms.txt` does not name.

**The first sentence.** A line of an index is the first sentence of a doc comment. The
function that takes it is small, and runs here on a doc comment written for this page:
"""

nbCode:
  echo firstSentence("""
The sum of the elements: of all of them, or along an axis. Small
integers are added as `int64`, so the sum does not wrap around.""")
  echo fileName("nimarray/backends/cpu")

nbText: """
What is still written by hand is short: the summary and a few lines an agent should know
before it writes a program. They are in `docs/llms.nim`, and the rule for them is now in
AGENTS.md: a pull request that changes the public interface reads them and changes what is no
longer true. The rule was needed before this was merged: the step *Operators and brackets*
landed while this post was being written, and the lines on operators and on brackets were
added here by hand.

## The check

`tools/agentfiles.nim` runs in CI after the pages are built. It starts from `llms.txt` and
follows every link of every Markdown file it reaches. It finds the links with this function,
which skips code fences, where a bracket is Nim and not a link:
"""

nbCode:
  echo markdownLinks("""
- [Reference](api/index.md): start here
```nim
echo a[1](2)
```
See the [coverage map](coverage/index.md#sets).""")

nbText: &"""
It fails in five cases: `llms.txt` is missing or has no `Base URL:`; a link leads nowhere; a
file is longer than {n(limit)} characters; a page of the site is not in `llms.txt`; a page
does not name `llms.txt` in its head, or has a Markdown twin its head does not name. This is
what it prints when the built files are broken on purpose, three ways:
"""

nbText "```text\n" & readFile(here / "broken.txt").splitLines.filterIt(not it.startsWith("#")).join("\n").strip & "\n```"

nbNote(&"""
The one tool that was tried gives a model 100,000 characters. The limit is {n(limit)}: a fifth
is left for what a tool adds around the text, and for tools that give less. It is one number
from one tool, so it is a guess with a reason. When a module passes it, the answer is to split
that module's file by section; `nimarray/functions`, the largest, is at less than half.
""", nkNim, "Why 80,000")

nbText: """
## What a page says in its head

The proposal asks a page to say two things to a program that lands on it: where the
`llms.txt` that covers it is, and where its Markdown twin is, when it has one. Every page now
has the first line, and the Reference and the coverage map the second:

```html
<link rel="describedby" type="text/markdown" href="../llms.txt" title="llms.txt">
<link rel="alternate" type="text/markdown" href="index.md">
```

`usePage` writes them, so no page does anything; a page with a twin passes
`markdown = "index.md"`.

## The test: an agent with only the address

The step is done when an agent given only the address of `llms.txt` answers three questions
about the API, the last name of the Reference among them: the part the fetch tool had cut.

A fresh agent got the address and nothing else, and read the site built from this pull
request. It fetched five files, `llms.txt`, the index, two modules and the coverage map, and
answered the three questions correctly:

1. The last name of the Reference is `nimarrayVersion`, a constant that holds the version.
2. `sum(asarray(@[100, 100], dtInt8))` prints `200` and its dtype is `dtInt64`, because small
   integers are added as `int64`, as in NumPy.
3. `unique_values` is `uniqueValues`, done, and it returns the values sorted.

It was also asked what confused it, and it said three things. Each got an answer:

- **The `Base URL:` line names the site while the links are relative.** `llms.txt` now says
  in words that its links are relative to the file itself.
- **"The last module" can be read two ways**, since `llms.txt` lists the modules a user needs
  first and the ones the library is made of after. The index is the one in order; nothing to
  change.
- **`uniqueValues` returns sorted values, and only the coverage map says that this is not
  NumPy's order.** That is a doc comment to fix in `src/`, and it is on the roadmap now, with
  the step that finishes the functions.
"""

nbFold "The prompt, what the server logged, and the answers as written":
  nbText "```text\n" & readFile(here / "agent_test.txt") & "\n```"

nbText: """
## What it costs in CI

One new step, *The files for agents*: it compiles one small program and walks `docs/`. On
the machine this was written on it takes about one second from an empty cache (measured three
times: 1.13, 1.14 and 1.13 seconds). Building the files themselves adds nothing that can be
measured to the build of the pages: the API was already read for the Reference page, and is
kept in a cache.

What it catches: a link of `llms.txt` that leads nowhere, a file an agent would read without
its end, a page that was added and not listed. A cheaper way was to add these checks to
`tools/links.nim`, which already walks the pages; it reads HTML only, and the rule on length
has nothing to do with links, so it is a tool of its own.

## What was checked and what was not

- **Checked.** Every link of the files (the check). The length of every file. The three
  answers of one agent, against the source.
- **Tried once.** One agent, one run, the same model as the one that built the step, started
  with only the prompt. It read with `curl` from a server on the same machine, because the
  site with these files was not on the web yet.
- **Not checked.** The fetch tool that cut the Reference page, on the new files: it reads
  the web, so it can only be tried after this is merged. Other agents and other tools.
  Whether any agent finds `llms.txt` without being told: the research post says that mostly
  they do not, so the address has to be given, by the README or by a person.

## What this changes for nimarray

1. **The step `llms-txt` is done**: the site serves `llms.txt`, the Reference in Markdown and
   JSON and the coverage map in Markdown, and CI checks them.
2. **AGENTS.md has the rules**: what the site serves to agents, that `llms.txt` is kept up to
   date as the library moves (Pietro, 24 December 2026) and how, and what the check fails on.
3. **The home page's cards and `llms.txt` share one list**, `sitePages`.
4. **For the steps that follow.** The user guide becomes the first link of `llms.txt` and gets
   a Markdown twin. The doc comment of `uniqueValues` should say its order is not NumPy's (noted on the roadmap).
5. **Nothing in `src/`.**

## Sources

- Jeremy Howard, [The /llms.txt file, v2.1](https://llmstxt.org/): the format, the `Base URL:`
  line and the two links in a page's head.
- [Docs that agents can read](../docs-for-agents/): the research this step builds on, with
  its sources, and decision 0031 on the page [Decisions](../../decisions/).
- [tabelline](https://github.com/pietroppeter/tabelline)'s `docs/agents.nim` and
  `tools/apidoc.nim` (MIT, the same author): the model for an `llms.txt` written by the build
  and for the Reference as Markdown and JSON.
"""

nbSave
