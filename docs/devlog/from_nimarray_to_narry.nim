## devlog: 26 Dec 2026 08:30 tool.9 | From nimarray to narry | The library has a new name. Where it comes from, how many things had to change, and the snowflake that could not.
## kind: tooling
import std/[json, strformat, strutils]
import nimib
import ../blocks
import data/what_does_a_plus_b_times_c_cost/chart
import data/a_snowflake_with_a_crank/still

nbInit
nb.usePost()
let counts = parseFile(docsDir / "devlog" / "data" / "from_nimarray_to_narry" / "counts.json")
func n(j: JsonNode): string = insertSep($j.getInt, ',')
proc areas(names: varargs[string]): float =
  for name in names: result += counts["areas"][name].getInt.float
proc kept(name: string): string = $counts["kept"][name].getInt
var keptAll = 0
for _, k in counts["kept"]: keptAll += k.getInt

nbText: &"""
**nimarray is now called narry.** Same library, same numbers, three letters fewer.

"""

nbCode:
  import narry
  echo asarray([1, 2, 3]) + 10

nbText: &"""
- The old name was written **{n(counts["times"])} times**, in {n(counts["files"])} of the {n(counts["allFiles"])} files of the repository. A program changed them all, in seconds.
- It is still written {keptAll} times, on purpose: that is history.
- One thing refused the new name, and it is a snowflake.

## Why narry

*Nary* is an old word of English dialect, and it means [not one](https://www.merriam-webster.com/dictionary/nary). It comes from *ne'er a*, and people mostly say *nary a*: they came home with nary a scratch.
So the name is also a motto. With narry you write **nary a loop**, and the library brings **nary a dependency**.

It is also *n* and *array*, with one *a* lost on the way. The *n* is for Nim, or for as many dimensions as you like.

That makes the other Narry funnier. Fans of the band One Direction join the names of its members in pairs, and [Narry](https://fanlore.org/wiki/Narry) is Niall and Harry. So a library for
any number of dimensions shares its name with a piece of **One Direction**. Whoever searches the web for narry will meet them first, and we wish them a good time. Add *nim* to the search to find us.

It had rivals, all free among Nim's packages on 26 December 2026:

| Name | For it | Against it |
| --- | --- | --- |
| **narry** | the motto | the band |
| nary | the real word, and *n-ary* in mathematics | a common word is hard to search for |
| nray | an X-ray in n dimensions | says little about arrays |
| snarray | snow and array, for our ❄️ | sounds like a sneeze |
| inarray | what a telephone hears when you say nimarray | that is the only reason |

## How many things changed

"""

nbSvg(barChart(@[
  Bar(name: "posts of this devlog", value: areas("docs/devlog"), colour: 1),
  Bar(name: "the library, src/", value: areas("src"), colour: 2),
  Bar(name: "data of the living pages", value: areas("docs/data"), colour: 1),
  Bar(name: "tests", value: areas("tests"), colour: 2),
  Bar(name: "NumPy's values", value: areas("reference/values"), colour: 2),
  Bar(name: "tools", value: areas("tools"), colour: 2)],
  "times", "Bar chart: how many times the old name was written, in six parts of the repository"),
  "How many times the old name was written, in the six parts that had most of it. We wrote about the library far more often than the library wrote about itself.")

nbText: &"""
| What | How many |
| --- | --- |
| times the name was written | {n(counts["times"])} |
| lines changed | {n(counts["lines"])} |
| files changed | {n(counts["files"])} |
| files that changed their own name, or their folder's | {n(counts["moved"])} |
| links to the repository or the site | {n(counts["links"])} |
| different words with the name inside | {n(counts["words"])} |

The last row is the surprise. A name does not stay a name: it becomes `import narry/draw`, `-d:narryStop`, `narry_backends`, `libnarry.a`, `NARRY_ABI`, and a function in C for each thing a backend can do.
One file even got shorter: the codes in `narry.h` are written by a program that fills its lines, and three letters fewer in each code save two lines.

narry has no release yet, so for now it is installed from its repository, as the [user guide](../../guide/) says. The releases up to 0.1.2 are still nimarray's.

For a program that uses the library the change is one word, wherever it stands. There is no module with the old name that hands on to the new one: a few people have installed 0.1, and a second name would be with us for years.
**An old switch is the one to watch**: `-d:nimarrayStop` is not an error, it is simply no longer read.

## What kept the old name

| What | Times | Why |
| --- | --- | --- |
| decision records | {kept("decision records")} | a record is not rewritten |
| the human decisions, and the side quests that left | {parseInt(kept("human decisions")) + parseInt(kept("side quests that left"))} | they say what was decided then |
| addresses of posts, titles of threads, releases, a snowflake | {kept("addresses of posts, titles of threads, releases, a snowflake")} | they are the names of something else |
| patches | {kept("patches for an old commit")} | they fit a commit that says nimarray |
| the changelog up to 0.1.2 | {kept("releases")} | those releases are nimarray's |

The posts of this devlog did change, though they are dated and we do not rewrite them. Their code runs every time the site is built, and a reader copies it: a post that says `import nimarray` would be wrong twice.

## The snowflake that refused

In [A snowflake with a crank](../a-snowflake-with-a-crank/) every name grows a crystal of its own, because the name is the seed of the random weather around it. The first name on its screen is the library's.
Rename the library there, and another flake falls. So that post keeps its old flake, and here is the new one:
"""

nbSvg(still(grownTo("nimarray", 4000)), "The crystal of *nimarray*.")
nbSvg(still(grownTo("narry", 4000)), "The crystal of *narry*. Same rules, other weather.")

nbHowMade """
Both are grown when this page is built, by the code of [A snowflake with a crank](../a-snowflake-with-a-crank/): the letters of the name choose the weather, and `grow` is repeated until the crystal reaches the edge.
The model is Clifford A. Reiter's, *A Local Cellular Model for Snow Crystal Growth*, 2005.
""" & codeOf("../a_snowflake_with_a_crank/crystal.nim", "weatherOf", "grow") & codeOf("../a_snowflake_with_a_crank/still.nim", "grownTo")

nbText: """
## A rename that can be run twice

Several threads work on this library at once, and a change to eight hundred files collides with all of them. So the rename is not an edit but a program, `rename.py`, in the fold at the end of this page.
When others move `main` forward, it runs again on the newer one.

A branch that began before the rename has the opposite problem: to git, nearly every file changed under it. The way across is to rename all three sides first, and compare only then:

"""
nbMermaid("""flowchart TD
  A[where the branch began] -->|rename| A2[the same, says narry]
  B[the branch] -->|rename| B2[the same, says narry]
  C[main, after the rename] --> M
  A2 --> M{merge}
  B2 --> M
  M --> D[the branch, on the new main]
""", "How a branch crosses the rename. After the first step the name is equal on every side, so git sees only what people really wrote.")

nbText: """
We tried it on the pull request that was open while this post was written: 18 files, 344 new lines. A plain merge stopped at conflicts in 6 files. This way there were none, and the same 344 lines arrived.
"""

nbText: """
## Old addresses

- **The repository** leads from its old address to the new one by itself: [GitHub redirects](https://docs.github.com/en/repositories/creating-and-managing-repositories/renaming-a-repository) links, clones and pushes,
  until somebody makes a new repository with the old name. We will not.
- **The site does not.** The same page of GitHub says that the address of a project's site is the exception. A second program, `redirects.py`, writes a small page for each old address that sends the
  reader to the new one, with the section they were going to. Those pages have to live in a repository named `pietroppeter.github.io`, which can serve the old folder without taking the old repository's name.

## What this changes for narry

- The name, in every place where it is typed ([decision 0113](../../decisions/#0113-nimarray-is-renamed-narry)).
- The working rules say what keeps the old name, so that nobody tidies up history.
- Measurements that take an older library out of git, to time it beside the new one, now have to be run from a checkout of their time.

## Sources

- [nary](https://www.merriam-webster.com/dictionary/nary), Merriam-Webster, for the word; and [Narry](https://fanlore.org/wiki/Narry), Fanlore, for the pair. Both were read through a search engine, not on their own pages.
- [Renaming a repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/renaming-a-repository), GitHub's documentation.
- [Nim's list of packages](https://github.com/nim-lang/packages), for the names that are free.
"""

nbSave
