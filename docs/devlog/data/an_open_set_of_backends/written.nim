## Prints what the macro declareBackends writes for a list of backends: the same body
## (src/nimarray/compat/backendsbody.nim), with a `parseStmt` that keeps the text.
##   nim r written.nim tally
import std/os

proc parseStmt(code: string): string = code

proc written(extra: string): string =
  include ../../../../src/nimarray/compat/backendsbody

echo written(if paramCount() > 0: paramStr(1) else: "")
