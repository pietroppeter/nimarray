## devlog: 24 Dec 2026 L research.6 | Docs that agents can read | What llms.txt is and who reads it, what Posit's Great Docs serves to agents and to people, what this site gives an agent today, and four options with a recommendation.
## kind: research
import std/[strutils, strformat, json, os, algorithm]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "docs_for_agents"
let site = parseFile(here / "site.json")
let sizes = parseFile(here / "sizes.json")
let served = parseFile(here / "served.json")
let greatDocs = parseFile(here / "great_docs.json")
let tools = parseFile(here / "tools.json")
let whoReads = parseFile(here / "who_reads.json")

proc thousands(n: int): string = insertSep($n, ',')
proc n(node: JsonNode, key: string): string = thousands(node[key].getInt)

proc fetched(page, what: string): string =
  ## What agent_fetch.txt wrote down for `what` under the page whose address ends with `page`.
  var inPage = false
  for line in readFile(here / "agent_fetch.txt").splitLines:
    if line.startsWith("https://"): inPage = line.endsWith(page)
    elif inPage and line.strip.startsWith(what & ":"):
      return line.strip[what.len + 1 .. ^1].strip
  doAssert false, "agent_fetch.txt has no " & what & " for " & page

let api = fetched("/api/", "page as text").split(' ')[0].parseInt
let apiRead = fetched("/api/", "read").split(' ')[0].parseInt
let lastLine = fetched("/api/", "last line received").strip(chars = {'"', ' '})
let gd = served["sites"]["Great Docs"]
let gt = served["sites"]["Great Tables"]
let page = served["page"]
let biggest = block:
  var best = ("", 0)
  for name, size in sizes["api_md_modules"]:
    if size.getInt > best[1]: best = (name, size.getInt)
  best
doAssert sizes["api_md_chars"].getInt > apiRead, "the text says one Markdown file is too long for one read"
doAssert biggest[1] < apiRead
for name, there in site["files"]: doAssert not there.getBool, name & " exists now: the post says it does not"

nbText: &"""
## What I found

Pietro asked for a standard setup for agents, "like a LLMs txt", and to look at how Great Docs
from Posit does it. This post is the research and a plan. It builds nothing on the site.

1. **Great Docs is Posit's site generator for Python packages**
   ([posit-dev/great-docs]({greatDocs["repository"].getStr}), {greatDocs["license"].getStr},
   {greatDocs["release"].getStr}, built on Quarto). Its own first line is "Beautiful
   documentation sites for Python packages, made to work with agents". Every site it builds
   serves the same content again in forms a program can read.
2. **llms.txt is a small Markdown file that says where the good pages are.** It is an index,
   and the pages it points to are meant to be Markdown too. It is a proposal by Jeremy Howard,
   now at version 2.1, and that version fits a site like ours, which lives under a path of
   `github.io`.
3. **It is read by agents at work, and by almost nothing else.** A coding agent that is
   given the address follows it. In a study of 137,000 sites, 97% of these files were not
   requested once in a month.
4. **Our site serves none of it today.** It has {site["count"].getInt} pages and no file for an agent.
   I gave the Reference to one agent's fetch tool: the page is {thousands(api)} characters as
   text, the tool read the first {thousands(apiRead)}, and the last module was cut off. The
   home page told it neither how to install nimarray nor one line of code.
5. **The Reference in one Markdown file would be cut off too**: {n(sizes, "api_md_chars")}
   characters. An index of {n(sizes, "api_index_chars")} characters and one file per module
   (the largest is {thousands(biggest[1])}) are each read whole.
6. **tabelline already does most of this**, in sixty lines of `docs/agents.nim`: an
   `llms.txt`, the reference as `api.md` and `api.json`, two skills, a plugin. nimarray's
   `tools/apidoc.nim` is a port of tabelline's, so the data is already there.
7. **My recommendation is option B below**: the index and the Reference in Markdown now, in
   one small step; a skill when the user guide exists; and search, for people.

## What llms.txt is

A web page is made for a person. Its HTML carries a menu, styles, scripts, drawings. An agent
that wants one fact has to fetch all of it and turn it back into text, and it can only hold so
much text at once. The proposal's answer has two parts:

- **A file named `llms.txt`**, in Markdown: a title, a short summary, a few notes, then
  sections of links, each with a line on what it leads to. It stays small enough to be read
  whole.
- **A Markdown version of each page an agent might need**, at the same address with `.md`.
  The links of `llms.txt` point to those.

The agent reads the index, picks what it needs, and fetches only that.
"""

nbMermaid """flowchart LR
  Q[An agent with a question] --> L[llms.txt, the index]
  L --> A[the Reference, in Markdown]
  L --> G[the guide, in Markdown]
  L --> D[data: coverage, roadmap]
  H[A page in HTML] -->|names its Markdown twin| G
""", "An agent reads the index first, then only the page it needs. A page in HTML can also say where its Markdown twin is."

nbText: &"""
This is the whole format, from the proposal:

```markdown
# Title

> Optional description goes here

Base URL: https://example.com/docs/

Optional details go here

## Section name

Optional short summary of what this section covers.

- [Link title](page.md): Optional link details
```

Three things in version 2.1 (November 2026) matter for us:

- **The file can sit at any path, and covers the pages under it.** Version 1 spoke of the
  root of a site. Ours is `pietroppeter.github.io/nimarray/`, and we do not own the root of
  `github.io`. The proposal names this case: "a GitHub Pages project site, for example, can
  publish files in its own directory".
- **A `Base URL:` line**, so the links can be short and still work when the file is read from
  a disk or pasted in a chat.
- **Two links in the head of a page**, so nobody has to guess: `rel="alternate"
  type="text/markdown"` names the page's Markdown twin, and `rel="describedby"` names the
  `llms.txt` that covers it.

There is also a second file many tools write, **`llms-full.txt`**: all the text in one file.
It is a habit of the tools, not part of the proposal, and the proposal moved away from it:
"The file itself stays small enough to fit in context. The detail lives behind the links."

## Who reads it

The honest answer has two halves.

**Agents at work read it.** The proposal says who it is for: an agent "assisting a user", at
the moment it needs to know something. The companies that make the agents publish one for
their own documentation (the proposal links those of OpenAI, Anthropic and Google), and the
documentation platforms write one for every site they host.

**Almost nothing else does.** Ahrefs looked at the logs of {n(whoReads, "domains")} sites for
{whoReads["month"].getStr} (Louise Linehan's study). {whoReads["publish_percent"].getInt}% of them
publish an `llms.txt`, and {whoReads["never_requested_percent"].getInt}% of those files were not
requested once in the month. All the requests went to about {n(whoReads, "domains_with_requests")}
sites, and most came from tools that audit websites. The AI tools together made
{whoReads["ai_bots_percent_of_requests"].getFloat}% of the requests, and the largest kind among
them, with {whoReads["ai_agents_percent_of_requests"].getFloat}%, was agents acting for a user:
Claude Code, a coding agent, asked for the file more than every AI search bot and assistant.
The study quotes Google's John Mueller, who calls the file "a temporary crutch, perhaps to
save some tokens" for coding tools that read developer documentation. That is our case.

Two neighbours of the idea are worth knowing:

- **Asking for Markdown.** Cloudflare can answer a request that says `Accept: text/markdown`
  with the page converted to Markdown. It is done by the server, for sites behind Cloudflare.
  GitHub Pages serves files as they are, so on our site the Markdown has to be a file of its
  own.
- **A check in the browser's tools.** Chrome's Lighthouse has an audit for `llms.txt`. It
  looks at the root of the site, and when there is no file it says "not applicable", since
  "providing the file is optional at the moment".
"""

nbNote("""
This is the fact that cuts against my own recommendation, so here it is plainly: **publishing
an `llms.txt` does not make agents find nimarray.** No agent I know of looks for the file when
it hears a library's name. It is read when something points to it: a person who pastes the
address, the README, a skill, a search result.

So what the file is worth is what is behind its links. A Reference that fits in one read is
worth a lot. The index alone is worth little.
""", nkWarning, "What an llms.txt does not do")

nbText: &"""
## What Great Docs serves to agents

I read its repository at the commit of {greatDocs["commit_date"].getStr}, and asked two of its
sites, its own and Great Tables', for the files. *Ours* says whether the nimarray site has
the same today.
"""

block:
  type Row = object
    what, isWhat, ours: string
  var rows: seq[Row]
  for r in greatDocs["for_agents"]:
    rows.add Row(what: r["what"].getStr, isWhat: r["is"].getStr, ours: r["ours"].getStr)
  let t = tabella(rows, rownameCol = "what"):
    tabHeader "What a Great Docs site serves to agents", "read from its README and user guide"
    colsLabel:
      isWhat: "what it is"
      ours: "ours"
    optCssTheme()
  nbTable t

block:
  type Row = object
    file: string
    docs, tables: int
  var rows: seq[Row]
  for f in ["llms.txt", "llms-full.txt", "skill.md"]:
    rows.add Row(file: f, docs: gd[f].getInt, tables: gt[f].getInt)
  let t = tabella(rows, rownameCol = "file"):
    tabHeader "What two of its sites really serve", "bytes, fetched on 24 December 2026"
    colsLabel:
      docs: "Great Docs"
      tables: "Great Tables"
    fmtInteger ["docs", "tables"]
    optCssTheme()
  nbTable t

nbText: &"""
What I take from reading it:

- **The index is small and its links are Markdown.** Great Docs' own `llms.txt` has
  {gd["llms_links"].getInt} links, {gd["llms_links_md"].getInt} of them to `.md` pages. Great
  Tables' has {gt["llms_links"].getInt}: one for every method of its API.
- **A page in Markdown is a twelfth of the page in HTML.** Its page on `llms.txt` is
  {n(page, "html")} bytes as HTML and {n(page, "markdown")} as Markdown, and the HTML names the
  twin in its head.
- **The full file is very large**: {n(gd, "llms-full.txt")} bytes for Great Docs,
  {n(gt, "llms-full.txt")} for Great Tables. The tool I tried below hands a model
  {thousands(apiRead)} characters of a page. A file of this size is for a program that
  searches in it, not for one read.
- **The skill is the part written by a person.** Great Docs can generate one, and says of it:
  "a hand-written skill will always produce better results because you can encode knowledge
  that can't be inferred from docstrings alone". Great Tables' is written by hand: a workflow,
  then "read `references/api.md` before you write any GT code". Its guide gives the shape: a
  table from *what I need* to *what to call*, the traps, under 500 lines.
- **Skills have an address, and GitHub Pages hides it by default.** They are served at
  `.well-known/agent-skills/`, and a folder that starts with a dot is dropped by the action
  that uploads a Pages site unless it is told `include-hidden-files: true`. Great Docs warns
  about it; our workflow uses the same action.
- **WebMCP is early.** It works in Chrome 149 behind a flag, and Great Docs keeps it off by
  default.

## What Great Docs gives a person that we lack

The same reading, for human readers.
"""

block:
  type Row = object
    what, ours, note: string
  var rows: seq[Row]
  for r in greatDocs["for_readers"]:
    rows.add Row(what: r["what"].getStr, ours: r["ours"].getStr, note: r["note"].getStr)
  let t = tabella(rows, rownameCol = "what"):
    tabHeader "What a Great Docs site gives a reader", "and whether ours has it"
    colsLabel:
      ours: "ours"
      note: "on our site"
    optCssTheme()
  nbTable t

nbText: &"""
Two of these are worth taking. **Search**: the Reference has {n(sizes, "names")} names on one
page and no way to find one but the browser's own. **Copy page as Markdown**: Pietro reviews
with an assistant at hand, and so will readers. Versions and a changelog belong to the first
release. The rest we have, or do not need.

## What other tools do

In 2026 this became ordinary. Each row is read from the tool's own repository.
"""

block:
  type Row = object
    tool, does, how: string
  var rows: seq[Row]
  for r in tools["tools"]:
    rows.add Row(tool: r["tool"].getStr & " (" & r["for"].getStr & ")", does: r["does"].getStr, how: r["how"].getStr)
  let t = tabella(rows, rownameCol = "tool"):
    tabHeader "Documentation tools and agents", "what each writes, and whether it is built in"
    colsLabel:
      does: "what it writes"
      how: "how"
    optCssTheme()
  nbTable t

nbText: &"""
The pattern is the same everywhere: an index, Markdown twins, a button to copy the page. The
tools that document a language's packages (ExDoc for Elixir, pkgdown for R) turned it on by
default this year. Nim's own `nim doc` writes HTML, and `nim jsondoc` writes JSON, which is
what our Reference is made from; I did not find a Nim tool that writes an `llms.txt`.

One more kind of reader: **Context7** keeps an index of libraries' documentation that agents
ask through a tool. Anyone can add a public repository; it reads the Markdown files in it, and
an `llms.txt` too. It is a service, and nothing to build: a line for later.

## What our site gives an agent today

`measure.py` walked the built site: {site["count"].getInt} pages, {n(site, "html_bytes")} bytes
of HTML, {n(site, "text_chars")} characters of text once the tags are gone. No page names a
Markdown twin, and none of the files in the tables above exists. Every page has a description.
These are the longest:
"""

block:
  type Row = object
    page: string
    html, text: int
  var rows: seq[Row]
  for i, r in site["pages"].getElems:
    if i >= 6: break
    rows.add Row(page: r["page"].getStr, html: r["html_bytes"].getInt, text: r["text_chars"].getInt)
  let t = tabella(rows, rownameCol = "page"):
    tabHeader "The longest pages of the site", "as HTML, and as the text left without tags"
    colsLabel:
      html: "HTML, bytes"
      text: "text, characters"
    fmtInteger ["html", "text"]
    optCssTheme()
  nbTable t

nbText: &"""
A page's text includes its folds: the notebook's source in the footer, and the files it was
built with. A person never opens most of them; a program gets them all.

Then I tried it for real, with the fetch tool of the agent writing this post (Claude Code's
WebFetch), on the live site. One tool on one day: an example, not a survey.

- **The Reference.** I asked for three names. It found `isdtype` and `matmul`, with their
  examples and outputs: the Reference is good material. For `setElementAt`, the last name of
  the page, it answered: {fetched("/api/", "setElementAt")} The page was
  {thousands(api)} characters and the tool stopped at {thousands(apiRead)}, in the middle of
  a line: `{lastLine}`.
- **The home page.** I asked how to install nimarray and for the least code that makes an
  array. Both answers: {fetched("github.io/nimarray/", "install")} That is fair today, since
  there is nothing to install yet; it is what the user guide is for.
"""

nbNote(&"""
The Reference will grow about three times as the standard is covered. It is already too long
for one read, as HTML and as one Markdown file ({n(sizes, "api_md_chars")} characters in the
sketch). So the rule for nimarray is not "add an `llms.txt`". It is: **every file meant for
an agent is read whole in one fetch**, and a check in CI says so.
""", nkDone, "What the measurement says")

nbText: &"""
## A sketch for nimarray

To make the options concrete, `sketch.py` wrote two things from what the repository has. They
are in this post's data folder and not on the site.

**An `llms.txt`**: {n(sizes, "llms_txt_chars")} characters, {sizes["llms_txt_links"].getInt}
links. Every line of it comes from data the site already has (the pin, the posts' first
lines, the list of pages).
"""

nbFold "The sketch of nimarray's llms.txt":
  nbText "```markdown\n" & readFile(here / "llms-sketch.txt") & "\n```"

nbText: &"""
**The Reference in Markdown**, from the same data as the page ({n(sizes, "names")} names,
{n(sizes, "examples")} examples): an index with one line per name, then a file per module.
"""

block:
  type Row = object
    file: string
    chars: int
  var rows = @[Row(file: "the index: one line per name", chars: sizes["api_index_chars"].getInt)]
  var mods: seq[Row]
  for name, size in sizes["api_md_modules"]:
    mods.add Row(file: name, chars: size.getInt)
  mods.sort(proc (a, b: Row): int = cmp(b.chars, a.chars))
  for i, m in mods:
    if i < 5: rows.add m
  rows.add Row(file: "all of it in one file", chars: sizes["api_md_chars"].getInt)
  let t = tabella(rows, rownameCol = "file"):
    tabHeader "The Reference as Markdown", &"characters; the tool above read {thousands(apiRead)} of a page"
    colsLabel:
      chars: "characters"
    fmtInteger ["chars"]
    optCssTheme()
  nbTable t

nbFold "Three names of the sketch, as an agent would read them":
  nbText "````markdown\n" & readFile(here / "api-excerpt.md") & "\n````"

nbText: &"""
## Four options

**A. The index only.** An `llms.txt` whose links go to the pages as they are, in HTML.
Cost: an hour. It gives an address to hand to an agent, and little else: the Reference is
still cut off.

**B. The index, and the Reference in Markdown.** The `llms.txt` of the sketch; the Reference
as an index and a file per module, and as JSON; the two links in the head of every page; a
check in CI that every link of `llms.txt` leads somewhere and that no file for agents is
longer than one read. Cost: one small step, since `tools/apidoc.nim` already holds the data
and tabelline shows the way.

**C. B, and every page in Markdown, with a button to copy it.** What Great Docs, ExDoc and
pkgdown do. nimib can write a notebook as Markdown, but each block of `docs/blocks.nim`
(notes, cards, folds, figures, tables) has to say how it is written there, and a figure made
to be pressed has no Markdown. Cost: a real step, and upkeep with every new block. The posts
are long and written for people; the pages an agent needs are the Reference and the guide.

**D. Everything Great Docs has.** Also `llms-full.txt`, skills at `.well-known`, an
inventory, WebMCP. The full file would be cut off by the first tool that reads it. The
inventory is in a format of Sphinx that no Nim tool reads. WebMCP is behind a flag. Skills
need something to say first.
"""

nbNote("""
Recommendation: **B now**, then two things when their time comes.

- **When the user guide exists**: its Markdown twin becomes the first link of `llms.txt`
  ("start here"), the one page besides the Reference that gets a twin.
- **The guide for agents is written as a skill.** The roadmap already has it, after the user
  guide. I propose it is one file, `skills/nimarray/SKILL.md`: the page *For agents using
  nimarray* is that file rendered, as *For agents building nimarray* is `AGENTS.md` rendered.
  The same file installs in an agent (the repository as a plugin, as tabelline). It holds what
  the Reference and the guide do not say, and each rule enters it with a case that fails
  without it: tabelline's rule.

And for people, one step: **search**. Copy as Markdown comes with the twins. Versions and a
changelog wait for the first release.

The decision record [0031](../../decisions/) proposes this, and waits for you. Which option:
A, B, C or D?

**Pietro's answer** (24 December 2026): option B, "index + Reference in Markdown". Decision
[0031](../../decisions/) is accepted, and the step that builds it is on the
[roadmap](../../roadmap/): *An llms.txt, and the Reference in Markdown*.
""", nkQuestion, "For Pietro: which option?")

nbText: &"""
## How it fits with the two guides

Three planned pages talk to three readers, and should not repeat each other:

| Page | Reader | Holds |
| --- | --- | --- |
| The user guide | a person starting | how to use nimarray, with examples that run |
| The Reference | a person or an agent looking something up | every name, from the source |
| The guide for agents (a skill) | an agent writing a program | what the other two do not say: the traps, what to call for what |

`llms.txt` is none of them. It is the door: a few lines on what nimarray is, and where those
three are, in Markdown.

## What was checked and what was not

- **Checked by reading.** Great Docs' README and its chapters on `llms.txt`, skills, WebMCP
  and configuration, at the commit in `great_docs.json`. The proposal for `llms.txt` and its
  page of changes. Ahrefs' study, Cloudflare's page and Chrome's. The Agent Skills specification and the draft on finding skills at a known
  address. The changelogs and READMEs behind each row of the table of tools.
- **Fetched.** What two Great Docs sites serve (`served.py`).
- **Measured.** Our built site (`measure.py`), and the sketches (`sketch.py`).
- **Tried once.** One fetch tool on two of our pages (`agent_fetch.txt`). Other agents read
  pages in other ways and with other limits; I did not try them.
- **Not checked.** Great Docs was not installed or run. Ahrefs' numbers are about the file at
  the root of every kind of site, not about documentation sites; the study says that a file
  fetched is not a file read. Whether Lighthouse finds a file under a path, as ours would be,
  was not tried. Whether nimib's Markdown output handles our pages was not tried: option C's
  cost is an estimate.

## What this changes for nimarray

1. **Decision [0031](../../decisions/)**: what the site serves to agents. Pietro chose
   option B.
2. **Three planned steps on the [roadmap](../../roadmap/)**, marked as proposed by this post:
   *An llms.txt, and the Reference in Markdown* (option B), *Search on the site*, and *Pages
   in Markdown, with a button to copy them* (option C, for the living pages, after the guide).
3. **The step *A guide for agents that use nimarray*** gets a note: written as a skill, one
   file for the page and for the agent.
4. **A rule to carry into option B's step**: a file meant for an agent is read whole in one
   fetch. The Reference in Markdown is split by module from the start, and by section when a
   module grows past the limit.
5. **Nothing in `src/`, and nothing on the site yet.**

## Sources

- [Great Docs]({greatDocs["repository"].getStr}), Posit, MIT: the README, `docs/user_guide/`
  (chapters 5, 38, 39, 47) and `docs/skills/`, at commit `{greatDocs["commit"].getStr[0 .. 6]}`;
  its sites, [Great Docs](https://posit-dev.github.io/great-docs/) and
  [Great Tables](https://posit-dev.github.io/great-tables/).
- Jeremy Howard, [The /llms.txt file, v2.1](https://llmstxt.org/), and its
  [changes](https://github.com/AnswerDotAI/llms-txt/blob/main/ship/changes.md).
- [Agent Skills: the specification](https://agentskills.io/specification), and Cloudflare's
  draft [Agent Skills Discovery via Well-Known URIs](https://github.com/cloudflare/agent-skills-discovery-rfc), version 0.2.0.
- [WebMCP](https://github.com/webmachinelearning/webmcp), W3C Web Machine Learning Community Group.
- The [skills CLI](https://github.com/vercel-labs/skills), Vercel Labs (`npx skills add`).
- [Context7: adding libraries](https://github.com/upstash/context7/blob/master/docs/adding-libraries.mdx), Upstash.
- The tools of the table: each row's source is in `tools.json`, in the fold below.
- tabelline's [docs/agents.nim](https://github.com/pietroppeter/tabelline/blob/main/docs/agents.nim)
  and its [llms.txt](https://pietroppeter.github.io/tabelline/llms.txt).
- Louise Linehan, [We Analyzed 137K Sites: 97% of llms.txt Files Never Get Read]({whoReads["source"].getStr}), Ahrefs, 15 June 2026.
- Cloudflare, [Markdown for Agents](https://developers.cloudflare.com/fundamentals/reference/markdown-for-agents/).
- Chrome for Developers, [Lighthouse: llms.txt](https://developer.chrome.com/docs/lighthouse/agentic-browsing/llms-txt).
"""

nbSave
