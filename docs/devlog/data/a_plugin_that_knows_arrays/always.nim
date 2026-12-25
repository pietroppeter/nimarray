## The plugin of the prototype that is on by default, for the post *A plugin that knows arrays*. The type
## `Array` carries it, so Nimony runs it on every module that uses an array. It only asks whether the
## module has an operator on the answer of another; if it has, it writes `oneLoop()`'s line into it, and
## the compiler runs `joined.nim` next.
##
## Two plugins and not one, because a module on which a plugin runs needs every module that the plugin
## imports. `joined.nim` imports the operators, and the library's own modules are compiled before them. This
## one imports nothing.
import plugins

proc isOperator(n: NifCursor): bool =
  ## Whether `n` calls `+ - * / ^` of a module `ope...`: a guess, which `joined.nim` checks.
  result = false
  if n.exprKind == InfixX or n.exprKind == PrefixX or n.exprKind == CallX:
    let f = firstChild(n)
    if f.kind == Symbol:
      let name = symBasename(f.symId)
      if name == "+" or name == "-" or name == "*" or name == "/" or name == "^":
        let whole = symText(f)
        var at = 0
        for k in 0 ..< whole.len:
          if whole[k] == '.': at = k + 1
        result = whole.len > at + 3 and whole[at] == 'o' and whole[at + 1] == 'p' and whole[at + 2] == 'e'

proc hasChain(n: NifCursor; inside: bool): bool =
  ## Whether an operator works on what a call or another operator gives.
  result = false
  if n.kind != TagLit: return
  let operator = isOperator(n)
  if inside and (operator or n.exprKind == CallX): return true
  let below = operator or (inside and n.exprKind == ParX)
  for c in n.children:
    if hasChain(c, below): return true

proc transform(): NifBuilder =
  result = createTree()
  var n = loadPluginInput()
  if not hasChain(n, false): result.takeTree n
  else:
    let info = n.info
    result.copyInto(n):
      while n.hasMore: result.takeTree n
      result.withTree PragmasS, info:
        result.withTree PluginP, info:
          result.addStrLit "nimarray/compat/plugins/joined"

saveTree transform()
