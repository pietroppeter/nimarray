## The plugin of `update_nimony.nim`: writes a call that prints what the left side was.
import plugins

proc transform(input: NifCursor): NifBuilder =
  result = createTree()
  let left = callArgs(input)
  result.withTree CallX, left.info:
    result.addIdent "told"
    result.addIntLit ord(left.exprKind)

saveTree transform(loadPluginInput())
