## The macro that writes the dispatch, under two headers: one for Nim 2, one for Nimony.
import std/macros

const narryBackends* {.strdefine.} = ""

when defined(nimony):
  macro declareBackends*(): untyped =
    # a Nimony macro is a program of its own: it reads the switch itself
    const extra {.strdefine: "narryBackends".} = ""
    include genbody
else:
  macro declareBackends*(): untyped =
    let extra = narryBackends
    include genbody
