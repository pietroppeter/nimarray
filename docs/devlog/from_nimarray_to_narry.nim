## devlog: 26 Dec 2026 08:30 tool.9 | From nimarray to narry | The library has a new name. Where it comes from, how many things had to change, and the snowflake that was not itself afterwards.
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
- The old name stays in {keptAll} places, on purpose, and it leaves Nim's list of packages.
- One thing took the new name and was not itself afterwards: a snowflake.

## Why narry

It is *n* and *array*, with one *a* lost on the way. The *n* is for Nim, or for as many dimensions as you like.

*Nary* is also an old word of English dialect, and it means [not one](https://www.merriam-webster.com/dictionary/nary). It comes from *ne'er a*, and people mostly say *nary a*: they came home with nary a scratch.
So the name is a motto too. With narry you write **nary a loop**, and the library brings **nary a dependency**.

And then there is the other Narry. Fans of the band **One Direction** join the names of its members in pairs, and [Narry](https://fanlore.org/wiki/Narry) is Niall and Harry. It fits better than it seems. An array may have as many
dimensions as you like, but in memory its numbers stand in a single row, one after the other. Every array has one direction. The secret is out.

Whoever searches the web for narry will meet the band first, and we wish them a good time. Add *nim* to the search to find us.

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

For a program that uses the library the change is one word, wherever it stands. There is no module with the old name that hands on to the new one: a few people have installed 0.1, and a second name would be with us for years.
**An old switch is the one to watch**: `-d:nimarrayStop` is not an error, it is simply no longer read.

## What happens to nimarray

**It leaves Nim's list of packages.** At the next release, the first one called narry, the entry *nimarray* becomes *narry*, and `nimble install narry` works. Until then narry is installed from its repository, as the [user guide](../../guide/) says.
We leave no alias behind. The name nimarray had a short life, nobody depends on it, and whoever has a use for it can take it. Version 0.1 stays in the repository, at its tag.

In our own pages nothing is called nimarray any more, whatever its date: not the decision records, not the posts, not the titles of the threads that built it. The old name stays only here:

| What | Times | Why |
| --- | --- | --- |
| patches | {kept("patches for an old commit")} | they fit a commit that says nimarray |
| the changelog up to 0.1.2 | {kept("releases")} | those releases are nimarray's |
| words about the rename, links to an old commit | {kept("words about the rename, and links to an old commit")} | they would be wrong with the new name |

And on this page, of course, which cannot tell the story without it.

## The snowflake that changed with its name

In [A snowflake with a crank](../a-snowflake-with-a-crank/) every name grows a crystal of its own, because the letters of the name choose the weather around it. The first name on its screen is the library's.
We renamed it like everything else, and another flake fell. Here is the one that post had until today, and the one it has now:
"""

nbSvg(still(grownTo("nimarray", 4000)), "The crystal of *nimarray*, in its last appearance.")
nbSvg(still(grownTo("narry", 4000)), "The crystal of *narry*. Same rules, other weather.")

nbText: """
It is the only place where the rename changed a result. The numbers we had measured with the old flake were for the wrong crystal, so NumPy grew the new one again, and so did the emulated processor of [How small can narry get?](../how-small-can-narry-get/).
The flake of narry reaches the edge in 510 steps, where nimarray's took 650. A shorter name is not the reason, but we like to think so.
"""

nbHowMade """
Both are grown when this page is built, by the code of [A snowflake with a crank](../a-snowflake-with-a-crank/): the letters of the name choose the weather, and `grow` is repeated until the crystal reaches the edge.
The model is Clifford A. Reiter's, *A Local Cellular Model for Snow Crystal Growth*, 2005.
""" & codeOf("../a_snowflake_with_a_crank/crystal.nim", "weatherOf", "grow") & codeOf("../a_snowflake_with_a_crank/still.nim", "grownTo")

nbText: """
## A rename that can be run twice

Several threads work on this library at once, and a change to nine hundred files collides with all of them. So the rename is not an edit but a program, `rename.py`, in the fold at the end of this page.
When others move `main` forward, it runs again on the newer one.

It did run twice for good. The first time it left history alone: decision records, titles of threads, the addresses of three posts. Then we read the result, and a record that says nimarray beside a page that says narry is only
harder to read. So the program lost its exceptions and ran again. The counts on this page are of the whole change.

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
- **The site does not.** The same page of GitHub says that the address of a project's site is the exception, so a link to a page of the old site no longer works. Every page is at the new address,
  under the same path, except three posts that had the old name in their address. We could have put a page at each old address to lead readers on, and did not: the site had been there for three days, and nobody had announced it.

## What this changes for narry

- The name, in every place where it is typed ([decision 0113](../../decisions/#0113-nimarray-is-renamed-narry)).
- One name in everything we wrote, whatever its date. The few places that keep the old one are in the working rules.
- At the next release, one entry less for nimarray in Nim's list of packages, and one for narry.
- Measurements that take an older library out of git, to time it beside the new one, now have to be run from a checkout of their time.

## Sources

- [nary](https://www.merriam-webster.com/dictionary/nary), Merriam-Webster, for the word; and [Narry](https://fanlore.org/wiki/Narry), Fanlore, for the pair. Both were read through a search engine, not on their own pages.
- [Renaming a repository](https://docs.github.com/en/repositories/creating-and-managing-repositories/renaming-a-repository), GitHub's documentation.
- [Nim's list of packages](https://github.com/nim-lang/packages), for the names that are free.
"""

nbSave
