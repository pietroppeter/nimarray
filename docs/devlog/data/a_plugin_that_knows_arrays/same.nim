## A plugin that changes nothing, for the post *A plugin that knows arrays*: what goes wrong with it goes
## wrong with every plugin that reads a whole module (Nimony at the pin). See empty.nim and untyped.nim.
import plugins
proc same(): NifBuilder =
  result = createTree()
  var n = loadPluginInput()
  result.takeTree n
saveTree same()
