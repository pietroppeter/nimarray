## Coverage map, docs/coverage/index.html: every function of the Array API standard and where
## nimarray stands on it, from docs/data/coverage.json (written by tools/coverage.py from the
## standard's stubs), joined with the cases NumPy answered in reference/values/. Kept up to
## date: the pull request that starts or finishes a function changes its `status` there.
import std/[json, os, strformat, tables]
import nimib
import tabelline, tabelline/nimib
import blocks
import ../tools/referee
import ../reference/values/index

let data = parseFile(docsDir / "data" / "coverage.json")
let functions = data["functions"]

# how many cases, and values, NumPy answered for each function
var cases, values: Table[string, int]
var totalCases, totalValues = 0
for item in referenceValues():
  let file = parseReference(item[1])
  doAssert file.problems.len == 0, "reference/values/" & item[0] & ": " & file.problems[0]
  cases[item[0]] = file.cases.len
  for c in file.cases: values.mgetOrPut(item[0], 0) += c.expected.len
  totalCases += file.cases.len
  totalValues += values[item[0]]

var sections: seq[string]
var perSection, donePerSection: Table[string, int]
var done, started, leftOut, withCases = 0
for f in functions:
  let s = f["section"].getStr
  if s notin perSection: sections.add s
  perSection.mgetOrPut(s, 0) += 1
  case toStatus(f["status"].getStr)
  of stDone:
    inc done
    donePerSection.mgetOrPut(s, 0) += 1
  of stStarted: inc started
  of stLeftOut: inc leftOut
  else: discard
  if f["name"].getStr in cases and f["kind"].getStr == "function": inc withCases

nbInit
nb.doc.filename = docsDir / "coverage" / "index.html"
nb.usePage(section = "Coverage map", cadence = "kept up to date", title = "Coverage map · nimarray", homeHref = "../",
           description = "Every function of the Array API standard, and where nimarray stands on it.",
           markdown = "index.md")

nbTitle "Coverage map · kept up to date", "Coverage map", &"""
The [Array API standard](https://data-apis.org/array-api/{data["standard"].getStr}/) says which
functions an array library has. This page lists every one, and where nimarray stands on it.
"""

nbToc

nbText: &"""
## Where it stands

- The standard {data["standard"].getStr} has **{functions.len}** entries: functions, the
  methods and operators of the array, and constants. The list is read from the
  [stubs the standard publishes]({data["source"].getStr}), not typed by hand.
- nimarray has **{done}** done and {started} started. Started means that it returns NumPy's
  values for a part of what the standard asks of it; its note says what is missing.
- **{leftOut}** is left out, by a decision that its note names.
- NumPy {data["numpy"].getStr} has answered **{totalCases}** cases ({totalValues} values) for
  **{withCases}** of the functions. They are in `reference/values/`, and
  [the referee](../devlog/the-referee/) compares nimarray with them on Nim, on Nimony and on
  JavaScript.
"""

block:
  type Row = object
    section: string
    entries, done: int
  var rows: seq[Row]
  for s in sections: rows.add Row(section: &"[{s}](#{slugify(s)})", entries: perSection[s], done: donePerSection.getOrDefault(s))
  let t = tabella(rows):
    fmtMarkdown "section"
    grandSummaryRows:
      total: agg.sum
    optCssTheme()
  nbTable t

nbNote("""
- **status**: `planned`, `started`, `done` or `left out`. Done means that the function is in the library
  and returns NumPy's values on Nim, on Nimony and on JavaScript, for every case NumPy
  answered. Left out means that nimarray will not have it, and a decision record says why.
- **cases**: how many calls NumPy has answered for it in `reference/values/`. A function can
  have cases before it has code: the referee is ahead of the library on purpose.
- **exact**: the standard asks for a correctly rounded result, so the bits are compared. For
  the other functions on floats the standard lets a library approximate
  ([decision 0009](../decisions/)).
""", nkInfo, "How to read the tables")

for s in sections:
  nbText: &"## {s}\n"
  type Row = object
    name, cases, status: string
  var rows: seq[Row]
  for f in functions:
    if f["section"].getStr != s: continue
    let name = f["name"].getStr
    let nim = f["nim"].getStr
    var cell = &"`{nim}`"
    if nim != name: cell.add &" · `{name}` in the standard"
    if f["accuracy"].getStr == "exact": cell.add " · exact"
    if f["kind"].getStr != "function": cell.add " · " & f["kind"].getStr
    if f["note"].getStr.len > 0: cell.add "<br>" & f["note"].getStr
    # the brackets have cases under the names the referee gives them
    let n = if f["kind"].getStr == "function": cases.getOrDefault(name)
            elif name == "__getitem__": cases.getOrDefault("getitem")
            elif name == "__setitem__": cases.getOrDefault("setitem") + cases.getOrDefault("setitem_overlap")
            else: 0
    rows.add Row(name: cell, cases: (if n > 0: $n else: ""), status: status(toStatus(f["status"].getStr)))
  let t = tabella(rows):
    colsLabel {"name": "in nimarray"}
    fmtMarkdown "name"
    fmtPassthrough "status", escape = false
    colsWidth {"cases": "4em", "status": "5.5em"}
    optCssTheme()
  nbTable t

nbText: """
## How the map changes

- The list comes from the standard: `uv run tools/coverage.py` reads the stubs of the version
  of `reference/PIN` and rewrites `docs/data/coverage.json`, keeping `status` and `note`.
  Run it when the pin moves.
- A pull request that starts a function sets its `status` to `started`, and to `done` when
  `nim r tools/difftest.nim` finds NumPy's values on the three targets.
- New cases for a function are added in `tools/reference.py`, and `uv run tools/reference.py`
  writes them to `reference/values/`.
"""

nbSave
