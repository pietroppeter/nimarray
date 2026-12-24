## Internal: the macro that writes the part of `backend.nim` that names the backends: the enum
## `Backend`, the type `Array`, and one procedure per request with a branch per backend. It
## writes them from a list: the library's own backends, `cpu` and `tape`, then the ones the
## program was built with (`-d:nimarrayBackends=tally,other`; decision 0037).
##
## A compatibility module (decision 0006) because the two compilers run a macro differently:
## on Nim 2 it runs inside the compiler and reads the switch as a constant; on Nimony it is a
## program of its own, which sees the name of a constant and not its value, so it declares
## the switch itself. Both include the same body, `backendsbody.nim`. Internal: `backend.nim`
## calls it once, and a program never does (on Nimony at the pin a macro called from two
## modules compiled at once mixes their answers: the page Nim 2 and Nimony).
import std/macros

const nimarrayBackends* {.strdefine.} = ""
  ## The backends a program adds to the library's own, by name, with commas between them:
  ## the value of `-d:nimarrayBackends=...` (empty when the switch is not given).

when defined(nimony):
  macro declareBackends*(): untyped =
    ## Writes `Backend`, `Array` and the procedures of `backend.nim` that have a branch per
    ## backend. Internal.
    const extra {.strdefine: "nimarrayBackends".} = ""
    include backendsbody
else:
  macro declareBackends*(): untyped =
    ## Writes `Backend`, `Array` and the procedures of `backend.nim` that have a branch per
    ## backend. Internal.
    let extra = nimarrayBackends
    include backendsbody
