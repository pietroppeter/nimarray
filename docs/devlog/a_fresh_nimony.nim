## devlog: 25 Dec 2026 AI tool.8 | A fresh Nimony, and fifty questions for two compilers | The pin moves to a Nimony of today and nothing breaks. What differs between Nim 2 and Nimony is now a folder of small programs, so that next time it takes a minute to ask again.
## kind: tooling
import std/[algorithm, json, os, strformat, strutils]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()
nb.builtWith("tools/differences.nim", "The tool that asks both compilers.")
nb.builtWith("reference/differences", "The programs, with the answers of the two compilers at the top of each.")

const folder = "reference/differences"
type Asked = object
  name, nim2, nimony, code: string
var programs: seq[Asked]
for path in walkFiles(docsDir.parentDir / folder / "*.nim"):
  let lines = readFile(path).splitLines
  programs.add Asked(name: path.splitFile.name, nim2: lines[0].split(": ", 1)[1], nimony: lines[1].split(": ", 1)[1],
                     code: lines[2 .. ^1].join("\n"))
programs.sort(proc(a, b: Asked): int = cmp(a.name, b.name))
proc runs(answer: string): bool = answer.startsWith("prints ")
proc count(keep: proc(p: Asked): bool): int =
  for p in programs:
    if keep(p): inc result
let
  silent = count(proc(p: Asked): bool = p.nim2.runs and p.nimony.runs and p.nim2 != p.nimony)
  alike = count(proc(p: Asked): bool = p.nim2.runs and p.nimony.runs and p.nim2 == p.nimony)
  onlyNim = count(proc(p: Asked): bool = p.nim2.runs and not p.nimony.runs)
  onlyNimony = count(proc(p: Asked): bool = p.nimony.runs and not p.nim2.runs)
  neither = count(proc(p: Asked): bool = not p.nimony.runs and not p.nim2.runs)
doAssert silent + alike + onlyNim + onlyNimony + neither == programs.len
let findings = parseFile(docsDir / "data" / "two_compilers.json")["findings"].len

let speed = parseFile(docsDir / "devlog" / "data" / "a_fresh_nimony" / "speed.json")
proc ratios(size: int): seq[float] =
  for r in speed["rows"]:
    if r[0].getInt == size: result.add r[3].getFloat / r[2].getFloat
  result.sort
proc middle(size: int): string =
  let r = ratios(size)
  formatFloat(r[r.len div 2], ffDecimal, 2)
proc ratio(size: int; name: string): string =
  for r in speed["rows"]:
    if r[0].getInt == size and r[1].getStr == name: return formatFloat(r[3].getFloat / r[2].getFloat, ffDecimal, 1)
  doAssert false, name

nbText: &"""
nimarray is one source for two compilers, Nim 2 and [Nimony](https://github.com/nim-lang/nimony), and
Nimony changes every day. We build with one commit of it, the pin, which was two days old. Pietro
asked for a fresh one, and for the habit of keeping it so.

- **Nothing broke.** The pin moved over 27 commits, from `26f2211` to `c50870a`, and no line of the library changed.
- **No difference is gone yet.** {programs.len} small programs give the same answers on the old commit and on the new one.
- **{silent} differences are silent**: both compilers run the program and print different things. They are the
  ones to look at first, by a user and by a compiler.
- **Next time it takes minutes.** The programs stay in the repository, with a tool that asks both compilers again.

## A list that could not be checked

The page [Nim 2 and Nimony](../../two-compilers/) had {findings} differences, each with a sentence on how
it was checked. That sentence was about the past. To know whether a difference is still there, someone
had to write the program again.

Now most rows name a program in `{folder}/`: a few lines that show one thing. The first two lines are what the
compilers answered. This one is whole:
"""

for p in programs:
  if p.name == "fraction_of_integers":
    nbText: "```nim\n## nim 2: " & p.nim2 & "\n## nimony: " & p.nimony & "\n" & p.code.strip & "\n```"

nbText: """
`nim r tools/differences.nim` compiles and runs each program with both, and prints the answers that are
no longer the ones written. To try a Nimony that is not the pin, `NIMONY_HOME` says where it is:

```sh
NIMONY_HOME=/tmp/nimony nim r tools/differences.nim
```

It takes a minute for all of them.

## What the two compilers answer
"""

block:
  type Row = object
    answer: string
    programs: int
  let t = tabella(@[
    Row(answer: "Only Nim 2 accepts it", programs: onlyNim),
    Row(answer: "Only Nimony accepts it", programs: onlyNimony),
    Row(answer: "Both run it, and print different things", programs: silent),
    Row(answer: "Both run it, and print the same", programs: alike),
    Row(answer: "Neither accepts it", programs: neither)]):
    colsLabel {"answer": "what happens", "programs": "programs"}
    optCssTheme()
  nbTable t

nbText: """
Most of the first group is Nimony being strict on purpose: a failure must be declared, a global variable
is not read without saying how, a `ref` is not `nil` by surprise. Others are things it does not have yet, such as
`insert` on a seq. A refusal costs a minute, because the compiler says where.

The silent ones cost more. These are all of them:
"""

block:
  type Row = object
    program, nim2, nimony: string
  var rows: seq[Row]
  for p in programs:
    if p.nim2.runs and p.nimony.runs and p.nim2 != p.nimony:
      rows.add Row(program: p.name.replace("_", " "), nim2: p.nim2[7 .. ^1], nimony: p.nimony[7 .. ^1])
  let t = tabella(rows):
    colsLabel {"program": "program", "nim2": "Nim 2 prints", "nimony": "Nimony prints"}
    optCssTheme()
  nbTable t

nbText: """
- **backwards end**: `"abcd"[0 ..< ^1]` should leave the last letter out. On Nimony it does not.
- **cast that widens**: `cast[int16](-1'i8)` keeps the sign on Nim 2 and fills with zeros on Nimony.
- **fraction of integers**: `1/3` has 32 bits on Nimony, also in a variable of 64.
- **sine**: each has a sine of its own, and the last digit differs. Both are good answers.
- **sink while lent**: here it is Nim 2 that is wrong. A value is lent and handed over in the same call, and is
  written over while it is still being read.
"""

nbNote("""
Two faults of Nimony stand between `oneLoop()` and being on for everybody (decision 0062): after a plugin
has read a module, an empty procedure stops the compiler, and `let v = e` in a template is refused. Both
are still there, so a module still asks for it.
""", nkNim, "One loop for a whole formula")

nbText: """
## Rows that were wrong

Writing a program for each row found some that said too much. The page said that two seqs of
`Complex[float]` cannot be compared on Nimony: they can, on the old commit too. It said *not tried* for a
constant that holds an empty seq of references: Nimony accepts it. Both rows are corrected. Three
more came from an experiment before this repository, and are now checked here.

## Is it as fast?
"""

nbText: &"""
We timed the same {ratios(1000).len} cases with nimarray built by each commit, five passes, keeping the fastest. In the
middle case the new one takes {middle(1000)} times as long at a thousand items, {middle(1_000_000)} at a million, and {middle(10)} at ten.
The machine was noisy, and single cases moved both ways.

Two were slower at every size: the remainder of two floats ({ratio(1000, "a % b")} times at a thousand items) and their floor
division ({ratio(1000, "a // b")} times). The C that the two commits write for `mod` is the same, letter for letter, and a loop
with nothing but `mod` in it takes about the same time with both. So we do not know the cause. The benchmark against NumPy,
which is being built now, will look at them again.

## What this changes for nimarray

- `reference/PIN` names `c50870a`, of 25 December 2026. nimarray 0.1.1 is released with it.
- The pin is refreshed with every release and when a phase opens: decision 0081, with the steps in *For agents building nimarray*.
- Whoever meets a new difference adds a program, not only a row.
- The programs are not run in CI. With both compilers pinned the answers cannot change.

What a compiler could do with the list is not for the library to say. nimarray opens no issue elsewhere: the list is
there, and each line of it can be run.

## Sources

- [Nimony](https://github.com/nim-lang/nimony), read and built at `26f2211` and `c50870a`:
  [the commits between them](https://github.com/nim-lang/nimony/compare/26f2211...c50870a).
- The tests of nimarray on Nimony, on the new commit: as it is, with `-d:nimarrayStop`, with a backend from outside, with one loop per
  formula, the examples of the user guide, and the comparison with NumPy's values. All pass.
"""

nbSave
