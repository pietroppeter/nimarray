## How close is numpy-ts to NumPy? Every case of nimarray's referee (reference/values/), with every request sent to
## numpy-ts that has a function for it. One line per function and dtype:
## what was asked, the cases, the cases with a wrong answer, the farthest value in units in the last place, an example.
##
##   nim js -d:nodejs --path:. -d:nimarrayBackends=numpyts -d:numpytsEverything -d:numpytsCount closeness.nim
##   node closeness.js            # numpy-ts as it is: small arrays are answered in JavaScript
##   KERNELS=all node closeness.js   # its WebAssembly loops for every size
import std/[tables, strutils]
import nimarray
import ../../../../tools/[referee, conformance]
import ../../../../reference/values/index

{.emit: "if (process.env.KERNELS === 'all') { numpyts.wasmConfig.thresholdMultiplier = 0; }".}
proc theirAsked(): cstring {.importjs: "Object.keys(globalThis.numpytsAsked.theirs).join(' ')".}
proc forget() {.importjs: "(globalThis.numpytsAsked.theirs = {})".}

type Row = object
  asked: string
  cases, wrong: int
  farthest: float
  example: string

var rows = initOrderedTable[string, Row]()
for item in referenceValues():
  if item[0] == "result_type": continue
  for c in parseReference(item[1]).cases:
    var got = RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[])
    var notYet, lacking = false
    var failure = ""
    forget()
    let done = answer(c, bkNumpyts, got, notYet, lacking, failure)
    let asked = $theirAsked()
    if asked.len == 0 or notYet or lacking: continue
    var dtype = ""
    for a in c.args:
      if a.kind == "array" and dtype.len == 0: dtype = a.arr.dtype
    let key = item[0] & "\t" & dtype
    var row = rows.getOrDefault(key)
    inc row.cases
    for name in asked.splitWhitespace:
      if name notin row.asked.splitWhitespace: row.asked = strip(row.asked & " " & name)
    if done:
      let v = compare(c, got)
      row.farthest = max(row.farthest, v.maxUlp)
      if not v.ok:
        inc row.wrong
        if row.example.len == 0: row.example = v.messages[0]
    else:
      inc row.wrong
      if row.example.len == 0: row.example = c.label & ": " & failure
    rows[key] = row
for key, row in rows:
  echo key, "\t", row.asked, "\t", row.cases, "\t", row.wrong, "\t", (if row.farthest >= 1e15: "far" else: $int64(row.farthest)), "\t", row.example
