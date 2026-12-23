## Switches, docs/switches/index.html: the compile switches the library reads, from
## docs/data/switches.json, and the combinations CI runs. Kept up to date: a pull request that
## adds a switch adds its row (decision 0006).
import std/[json, os, strformat]
import nimib
import tabelline, tabelline/nimib
import blocks

let data = parseFile(docsDir / "data" / "switches.json")

nbInit
nb.doc.filename = docsDir / "switches" / "index.html"
nb.usePage(section = "Switches", cadence = "kept up to date", title = "Switches · nimarray", homeHref = "../",
           description = "The compile switches nimarray reads, what each one chooses, and the combinations that are tested.")

nbTitle "Switches · kept up to date", "Switches", """
nimarray is one core that two compilers and three targets compile. Where they differ, the code
asks a compile switch (`when defined(name)`) and takes one branch. This page lists the main
switches, so that nobody has to search the code for them.
"""

nbToc

nbMermaid """flowchart LR
  S[one source] --> N2[Nim 2]
  S --> NY[Nimony]
  N2 --> C1[C]
  N2 --> JS[JavaScript, in the browser]
  NY --> C2[C]
""", "One source, two compilers, three targets. Each arrow is a place where a switch may be needed."

nbText: &"""
## The switches

{data["switches"].len} today, and the library does not have an array yet. The list grows with
the compatibility modules and the backends ([decision 0006](../decisions/)).
"""

block:
  type Row = object
    name, chooses: string
  var rows: seq[Row]
  for s in data["switches"]:
    rows.add Row(name: "`" & s["name"].getStr & "`<br>set " & s["set"].getStr,
                 chooses: s["chooses"].getStr & "<br>*Read in:* " & s["read"].getStr & "<br>*Tested by:* " & s["ci"].getStr)
  let t = tabella(rows):
    colsLabel {"name": "switch, and who sets it", "chooses": "what it chooses"}
    fmtMarkdown "name"
    fmtMarkdown "chooses"
    colsWidth {"name": "8.5em"}
    optCssTheme()
  nbTable t

nbText: &"""
## What is tested

Not every combination of switches is tested: some switches have nothing to do with each
other, and the number of combinations doubles with each one. These {data["combinations"].len}
run on every pull request.
"""

block:
  type Row = object
    what, command: string
  var rows: seq[Row]
  for c in data["combinations"]:
    rows.add Row(what: c["what"].getStr, command: "`" & c["command"].getStr & "`")
  let t = tabella(rows):
    colsLabel {"what": "combination", "command": "how to run it"}
    fmtMarkdown "command"
    optCssTheme()
  nbTable t

nbNote("""
JavaScript is for the browser, and no test runs in a browser yet: Node runs the same
JavaScript, but it is not a page. A test in a headless browser is a step of the
[roadmap](../roadmap/).

Nimony on JavaScript is not in the list: decision 0008 asks for Nim 2's `nim js`, and Nimony's
own JavaScript backend was not tried.
""", nkWarning, "Not tested")

nbText: """
## Adding a switch

- A switch is a cost: every one is a branch somebody has to keep working. Add one when the
  compilers or the targets really differ, not for taste.
- Its row goes in `docs/data/switches.json` in the same pull request, with what tests it.
- A switch that two others already decide is not a new switch.
- A switch that borrows something fast is asked for, never the default: with no switch set
  the library uses its own plain version, and the fast one is tested against it.
"""

nbSave
