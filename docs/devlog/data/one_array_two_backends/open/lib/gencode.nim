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

proc generate*(extra: string): string =
  var names = @["toy", "tape"]
  var cur = ""
  var j = 0
  while j < extra.len:
    if extra[j] == ',':
      if cur.len > 0: names.add cur
      cur = ""
    else: cur.add extra[j]
    j = j + 1
  if cur.len > 0: names.add cur
  var code = ""
  var i = 2
  while i < names.len:
    code = code & "import " & names[i] & "\n"
    i = i + 1
  code = code & "type\n  Backend* = enum\n    "
  i = 0
  while i < names.len:
    if i > 0: code = code & ", "
    code = code & "bk" & capital(names[i])
    i = i + 1
  code = code & "\n  Array* = object\n    case bk*: Backend\n"
  for n in names:
    code = code & "    of bk" & capital(n) & ": " & n & ": " & capital(n) & "Array\n"
  code = code & "proc asarray*(v: Values; b: Backend): Array =\n  case b\n"
  for n in names:
    let c = capital(n)
    code = code & "  of bk" & c & ":\n    result = Array(bk: bk" & c & ", " & n & ": default(" & c & "Array))\n"
    code = code & "    loadOn(result." & n & ", v)\n"
  code = code & "proc values*(a: Array): Values =\n  case a.bk\n"
  for n in names:
    code = code & "  of bk" & capital(n) & ": result = valuesOn(a." & n & ")\n"
  code = code & "proc binary*(op: BinaryOp; a, b: Array): Array =\n  case a.bk\n"
  for n in names:
    let c = capital(n)
    code = code & "  of bk" & c & ": result = Array(bk: bk" & c & ", " & n & ": binaryOn(op, a." & n & ", b." & n & "))\n"
  result = code

