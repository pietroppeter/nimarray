## A plugin that changes nothing.
import plugins
proc same(): NifBuilder =
  result = createTree()
  var n = loadPluginInput()
  result.takeTree n
saveTree same()
