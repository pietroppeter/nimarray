import std/macros

const nimarrayBackends* {.strdefine.} = ""

when defined(nimony):
  macro declareBackends*(): untyped =
    # a Nimony macro is a program of its own: it reads the switch itself
    const extra {.strdefine: "nimarrayBackends".} = ""
    include genbody
else:
  macro declareBackends*(): untyped =
    let extra = nimarrayBackends
    include genbody
