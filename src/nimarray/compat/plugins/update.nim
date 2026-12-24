## A Nimony plugin: an operator in place, `x1 += x2`. With brackets on the left it becomes
## `updatePart(op, a, indices, x2)`, which writes the part back; otherwise `inPlace(op, x1, x2)`.
## It does what the macro `updating` of `compat/inplace.nim` does on Nim 2. The arguments are
## `x1`, `x2` and the operation. Internal: nothing here is for a user's program.
import plugins
include leftside

proc transform(input: NifCursor): NifBuilder =
  result = createTree()
  let left = callArgs(input)
  if refused(left): return errorTree(refusal, left)
  var right = left
  right.skip()
  var op = right
  op.skip()
  result.withTree CallX, input.info:
    if isBrackets(left):
      result.addIdent "updatePart"
      result.takeTree op
      var k = 0
      for c in unwrapped(left).children:
        if k == 1: addPlaced(result, c)
        elif k > 1:
          var x = c
          result.takeTree x
        k = k + 1
    else:
      result.addIdent "inPlace"
      result.takeTree op
      addPlaced(result, left)
    result.takeTree right

saveTree transform(loadPluginInput())
