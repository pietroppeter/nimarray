## A Nimony plugin: the array on the left of a write, `a` in `a[i] = x`. It does what the macro
## `placed` of `compat/syntax.nim` does on Nim 2. Internal: nothing here is for a user's program.
import plugins
include leftside

proc transform(input: NifCursor): NifBuilder =
  result = createTree()
  let left = callArgs(input)
  if refused(left): return errorTree(refusal, left)
  addPlaced(result, left)

saveTree transform(loadPluginInput())
