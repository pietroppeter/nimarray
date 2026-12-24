## The body of the macro declareBackends: `extra` is the list of the user's backends, "a,b".
# Only strings here: at the pin a Nimony macro is a program of its own and takes no seq.
proc capital(s: string): string =
  const lower = "abcdefghijklmnopqrstuvwxyz"
  const upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
  result = ""
  var i = 0
  while i < s.len:
    var c = s[i]
    if i == 0:
      var k = 0
      while k < 26:
        if lower[k] == c: c = upper[k]
        k = k + 1
    result.add c
    i = i + 1

proc count(list: string): int =
  result = 1
  var i = 0
  while i < list.len:
    if list[i] == ',': result = result + 1
    i = i + 1

proc nth(list: string; n: int): string =
  result = ""
  var at = 0
  var i = 0
  while i < list.len:
    if list[i] == ',': at = at + 1
    elif at == n: result.add list[i]
    i = i + 1

var list = "toy,tape"
if extra.len > 0: list = list & "," & extra
let total = count(list)
var code = ""
var i = 0
code = code & "type\n  Backend* = enum\n    "
i = 0
while i < total:
  if i > 0: code = code & ", "
  code = code & "bk" & capital(nth(list, i))
  i = i + 1
code = code & "\n  Array* = object\n    case bk*: Backend\n"
i = 0
while i < total:
  let n = nth(list, i)
  code = code & "    of bk" & capital(n) & ": " & n & ": " & capital(n) & "Array\n"
  i = i + 1
code = code & "proc asarray*(v: Values; b: Backend): Array =\n  case b\n"
i = 0
while i < total:
  let n = nth(list, i)
  let c = capital(n)
  code = code & "  of bk" & c & ":\n    result = Array(bk: bk" & c & ", " & n & ": default(" & c & "Array))\n"
  code = code & "    loadOn(result." & n & ", v)\n"
  i = i + 1
code = code & "proc values*(a: Array): Values =\n  case a.bk\n"
i = 0
while i < total:
  let n = nth(list, i)
  code = code & "  of bk" & capital(n) & ": result = valuesOn(a." & n & ")\n"
  i = i + 1
code = code & "proc binary*(op: BinaryOp; a, b: Array): Array =\n  case a.bk\n"
i = 0
while i < total:
  let n = nth(list, i)
  let c = capital(n)
  code = code & "  of bk" & c & ": result = Array(bk: bk" & c & ", " & n & ": binaryOn(op, a." & n & ", b." & n & "))\n"
  i = i + 1
result = parseStmt(code)
