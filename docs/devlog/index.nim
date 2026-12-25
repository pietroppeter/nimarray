## The devlog's index, docs/devlog/index.html: every dated post, newest first, found by reading
## the first lines of each notebook in this folder (`blocks.devlogPosts`). A new post needs no
## entry here.
import std/[strformat, strutils, tables]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import ../site

let posts = devlogPosts()

nbInit
nb.doc.filename = docsDir / "devlog" / "index.html"
nb.usePage(section = "Devlog", cadence = "dated posts", title = "Devlog · nimarray", homeHref = "../",
           description = "Every step of building nimarray, explained.")

nbTitle "Devlog", "Every step, explained", """
nimarray is built one well defined step at a time, and every step ships with a post that says
what was found and what was done. Some steps are research, some are plans, some are code. A post
is dated and not rewritten afterwards (a typo or a link gets fixed); what must stay true lives
in the [roadmap](../roadmap/) and the [decisions](../decisions/).
"""

nbText: """
Every post has a number: a code for its kind, and its place among the posts of that kind. So `side.3` is the third side quest, and
its full reference is `side.3 · 24 Dec 2026`. A number never changes. These are the codes: press one to see only its posts.
"""
nbKindFilter(posts, legend = true)

# the numbers below are counted when the page is built, from the posts and from the roadmap
let phaseOf = postPhases()
for p in posts:
  doAssert p.slug in phaseOf, p.file & ": no step of the roadmap has this post (`post` in roadmap.json)"

func times(n: int, what: string): string = $n & " " & what & (if n == 1: "" else: "s")

block:
  type Row = object
    group, what: string
    all, research, plan, build, tooling, performance, side, release: int
  func add(r: var Row, kind: string) =
    case kind
    of "research": inc r.research
    of "plan": inc r.plan
    of "build": inc r.build
    of "tooling": inc r.tooling
    of "performance": inc r.performance
    of "side": inc r.side
    of "release": inc r.release
    else: raiseAssert "a kind without a column: " & kind
    inc r.all
  var rows: seq[Row]
  for phase in loadRoadmap():
    var r = Row(group: "By phase", what: &"[{phase.id}. {phase.title.split(':')[0]}](../roadmap/#{slugify(\"Phase \" & phase.id & \": \" & phase.title)})")
    for p in posts:
      if phaseOf[p.slug] == phase.id: r.add p.kind
    if r.all > 0: rows.add r
  var days: seq[Row]
  for i in countdown(posts.high, 0):
    if days.len == 0 or days[^1].what != posts[i].date: days.add Row(group: "By day", what: posts[i].date)
    days[^1].add posts[i].kind
  var total = Row(group: "All", what: "**Every post**")
  for p in posts: total.add p.kind
  nbText: &"""
## The posts in numbers

{times(posts.len, "post")} in {times(days.len, "day")} of writing. The busiest day has {(var most = 0; (for d in days: most = max(most, d.all)); most)}.
"""
  let t = tabella(rows & days & @[total], rownameCol = "what", groupnameCol = "group"):
    optHorizontalPadding 0.6
    tabOptions(columnLabelsFontSize = "80%")
    colsWidth {"what": "24%", "all": "7%", "research": "14%", "plan": "8%", "build": "9%", "tooling": "12%", "performance": "8%", "side": "7%", "release": "11%"}
    colsLabel {"performance": "perf."}
    fmtMarkdown "what"
    subZero zeroText = "·"
    optCssTheme()
  nbTable t

nbText: """
A side quest counts in the phase it ran beside. The same posts day by day, each a tile with its number, in the colour of its code: press one to open it.
"""
nbPostDays posts

nbText: "## The posts, newest first"
nbKindFilter posts

nbCards "the posts, newest first":
  for p in posts:
    nbPostCard(p, "")
nbSave
