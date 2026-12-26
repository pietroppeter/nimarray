## The body of the macro `declareBackends` (`compat/backends.nim`): it writes Nim as text and
## hands it to the compiler. `extra` is the list of the program's own backends, `"a,b"`.
##
## A backend is a name, `tally`, and everything else follows from the name: its array type
## is `TallyArray`, its place in the enum `bkTally`, its field in `Array` `tally`, what it
## can do `tallyCapabilities`, an array to load values into `emptyTallyArray()`.
##
## Only strings and integers here, and no procedure of another module: at the pin a Nimony
## macro is a program of its own, and it takes no seq.

proc capital(s: string): string =
  ## The name with its first letter in upper case.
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
  ## How many names the list has.
  result = 1
  var i = 0
  while i < list.len:
    if list[i] == ',': result = result + 1
    i = i + 1

proc nth(list: string; n: int): string =
  ## The name number `n` of the list.
  result = ""
  var at = 0
  var i = 0
  while i < list.len:
    if list[i] == ',': at = at + 1
    elif at == n and list[i] != ' ': result.add list[i]
    i = i + 1

proc filled(pattern, name: string; indent: int): string =
  ## The pattern with the backend's name in it, each line indented: `$f` is the name (the
  ## field of `Array`), `$T` its array type, `$K` its place in the enum.
  result = ""
  var k = 0
  while k < indent:
    result.add ' '
    k = k + 1
  var i = 0
  while i < pattern.len:
    let c = pattern[i]
    if c == '$' and i + 1 < pattern.len:
      let d = pattern[i + 1]
      if d == 'f': result.add name
      elif d == 'T': result.add capital(name) & "Array"
      elif d == 'K': result.add "bk" & capital(name)
      i = i + 1
    elif c == '\n':
      result.add c
      k = 0
      while k < indent:
        result.add ' '
        k = k + 1
    else:
      result.add c
    i = i + 1
  result.add '\n'

proc request(code: var string; list, header, chosenBy, capability, yes, no: string) =
  ## One procedure with a branch per backend. A backend that says it has the capability gets
  ## the branch `yes`, which calls it; one that does not gets `no`, which fails by name.
  var starred = ""
  var at = 0
  var done = false
  while at < header.len:
    if header[at] == '(' and not done:
      starred.add '*'
      done = true
    starred.add header[at]
    at = at + 1
  code.add "proc " & starred & " =\n  case " & chosenBy & "\n"
  var i = 0
  while i < count(list):
    let name = nth(list, i)
    code.add filled("of $K:", name, 2)
    if capability.len == 0:
      code.add filled(yes, name, 4)
    else:
      code.add filled("when " & capability & " in $fCapabilities:", name, 4)
      code.add filled(yes, name, 6)
      code.add "    else:\n"
      code.add filled(no, name, 6)
    i = i + 1

var list = "cpu,tape"
if extra.len > 0: list = list & "," & extra
let total = count(list)
var code = ""
var i = 0

# the enum and the array type
code.add "type\n  Backend* = enum\n    "
while i < total:
  if i > 0: code.add ", "
  code.add "bk" & capital(nth(list, i))
  i = i + 1
code.add "\n  Array* = ref object\n    case bk: Backend\n"
i = 0
while i < total:
  code.add filled("of $K: $f: $T", nth(list, i), 4)
  i = i + 1

request(code, list, "nameAt(b: Backend): string", "b", "", "result = \"$f\"", "")
request(code, list, "dtypesAt(b: Backend): set[DType]", "b", "",
  "when declared($fDTypes): result = $fDTypes\nelse: result = {dtBool .. dtComplex128}", "")
request(code, list, "hasAt(b: Backend; c: Capability): bool", "b", "", "result = c in $fCapabilities", "")
code.add "proc backendAt*(a: Array): Backend =\n  result = a.bk\n"
code.add "proc lacks(b: Backend; what: string) {.canFail.} =\n" &
         "  fail(\"the backend \" & nameAt(b) & \" has no \" & what)\n"

# a backend's own array out of an Array, and into one
i = 0
while i < total:
  code.add filled("proc own*(a: Array; T: typedesc[$T]): $T {.canFail.} =\n" &
    "  if a.bk != $K: fail(\"an array on the backend \" & nameAt(a.bk) & \" is not on $f\")\n" &
    "  result = a.$f", nth(list, i), 0)
  code.add filled("proc asarray*(own: $T): Array =\n  result = Array(bk: $K, $f: own)", nth(list, i), 0)
  i = i + 1

# every backend is Stored. In every request below that makes an array, the backend's answer has a line of
# its own: when it fails between the brackets of `Array(...)`, Nim 2 has already made the new object and never gives it back.
request(code, list, "dtypeAt(a: Array): DType", "a.bk", "", "result = dtypeOn(a.$f)", "")
request(code, list, "shapeAt(a: Array): seq[int]", "a.bk", "", "hand(result, shapeOn(a.$f))", "")
request(code, list, "loadAt(v: Values; b: Backend): Array {.canFail.}", "b", "",
  "result = Array(bk: $K, $f: empty$T())\nloadOn(result.$f, v)", "")
request(code, list, "valuesAt(a: Array): Values {.canFail.}", "a.bk", "", "hand(result, valuesOn(a.$f))", "")
request(code, list, "copyAt(a: Array): Array {.canFail.}", "a.bk", "",
  "let made = copyOn(a.$f)\nresult = Array(bk: $K, $f: made)", "")
# between a backend and the CPU backend: straight, when the backend's module says how, or else through `Values`
request(code, list, "toCpuAt(a: Array): Array {.canFail.}", "a.bk", "",
  "when declared($fFromCpu):\n  let made = $fToCpu(a.$f)\n  result = Array(bk: bkCpu, cpu: made)\nelse: result = loadAt(valuesAt(a), bkCpu)", "")
request(code, list, "fromCpuAt(a: Array; b: Backend): Array {.canFail.}", "b", "",
  "when declared($fFromCpu):\n  let made = $fFromCpu(a.cpu)\n  result = Array(bk: $K, $f: made)\nelse: result = loadAt(valuesAt(a), $K)", "")
request(code, list, "filledAt(dtype: DType; shape: seq[int]; s: Scalar; b: Backend): Array {.canFail.}", "b", "",
  "result = Array(bk: $K, $f: empty$T())\nfillOn(result.$f, dtype, shape, s)", "")

# Elementwise
request(code, list, "unaryAt(op: UnaryOp; a: Array): Array {.canFail.}", "a.bk", "capElementwise",
  "let made = unaryOn(op, a.$f)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"elementwise operations\")")
request(code, list, "binaryAt(op: BinaryOp; a, b: Array): Array {.canFail.}", "a.bk", "capElementwise",
  "let made = binaryOn(op, a.$f, b.$f)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"elementwise operations\")")
request(code, list, "astypeAt(a: Array; to: DType; copy: bool): Array {.canFail.}", "a.bk", "capElementwise",
  "let made = astypeOn(a.$f, to, copy)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"elementwise operations\")")
request(code, list, "selectAt(c, a, b: Array): Array {.canFail.}", "a.bk", "capElementwise",
  "let made = selectOn(c.$f, a.$f, b.$f)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"elementwise operations\")")

# Indexed
request(code, list, "itemAt(a: Array; index: openArray[int]): Scalar {.canFail.}", "a.bk", "capIndexed",
  "hand(result, itemOn(a.$f, index))",
  "result = scalar(false)\nlacks($K, \"indexing: read its values first\")")
request(code, list, "setItemAt(a: Array; index: openArray[int]; s: Scalar) {.canFail.}", "a.bk", "capIndexed",
  "setItemOn(a.$f, index, s)",
  "lacks($K, \"indexing: its arrays are not written to\")")
request(code, list, "writeAt(a, b: Array) {.canFail.}", "a.bk", "capIndexed",
  "writeOn(a.$f, b.$f)",
  "lacks($K, \"indexing: its arrays are not written to\")")
request(code, list, "scatterAt(a, places: Array; axis, axes: int; b: Array) {.canFail.}", "a.bk", "capIndexed",
  "scatterOn(a.$f, places.$f, axis, axes, b.$f)",
  "lacks($K, \"indexing: its arrays are not written to\")")
request(code, list, "writeableAt(a: Array): bool", "a.bk", "capIndexed",
  "result = writeableOn(a.$f)", "result = false")
request(code, list, "lockAt(a: Array)", "a.bk", "",
  "when capIndexed in $fCapabilities: lockOn(a.$f)\nelif capMasked in $fCapabilities: lockMaskedOn(a.$f)\nelse: discard", "")

# Viewed
request(code, list, "stridesAt(a: Array): seq[int] {.canFail.}", "a.bk", "capViews",
  "result = stridesOn(a.$f)", "result = @[]\nlacks($K, \"strides\")")
request(code, list, "offsetAt(a: Array): int {.canFail.}", "a.bk", "capViews",
  "result = offsetOn(a.$f)", "result = 0\nlacks($K, \"strides\")")
request(code, list, "sharesMemoryAt(a, b: Array): bool", "a.bk", "capViews",
  "result = sharesMemoryOn(a.$f, b.$f)", "result = false")
request(code, list, "memoryAt(a: Array): Values {.canFail.}", "a.bk", "capViews",
  "result = memoryOn(a.$f)",
  "result = emptyValues(dtypeOn(a.$f), @[0])\nlacks($K, \"strides\")")

# Shaped
request(code, list, "reshapeAt(a: Array; shape: seq[int]; mode: CopyMode): Array {.canFail.}", "a.bk", "capShaped",
  "let made = reshapeOn(a.$f, shape, mode)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"other shapes: read its values first\")")
request(code, list, "permuteAt(a: Array; axes: seq[int]): Array {.canFail.}", "a.bk", "capShaped",
  "let made = permuteOn(a.$f, axes)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"other shapes: read its values first\")")
request(code, list, "sliceAt(a: Array; axis, start, stop, step: int): Array {.canFail.}", "a.bk", "capShaped",
  "let made = sliceOn(a.$f, axis, start, stop, step)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"other shapes: read its values first\")")
request(code, list, "pickAt(a: Array; axis, at: int): Array {.canFail.}", "a.bk", "capShaped",
  "let made = pickOn(a.$f, axis, at)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"other shapes: read its values first\")")
request(code, list, "broadcastToAt(a: Array; shape: seq[int]): Array {.canFail.}", "a.bk", "capShaped",
  "let made = broadcastToOn(a.$f, shape)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"other shapes: read its values first\")")
request(code, list, "diagonalAt(a: Array; offset: int): Array {.canFail.}", "a.bk", "capShaped",
  "let made = diagonalOn(a.$f, offset)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"other shapes: read its values first\")")

# Reduced
request(code, list, "reduceAt(op: ReduceOp; a: Array; axes: seq[int]; keepdims: bool): Array {.canFail.}", "a.bk", "capReduced",
  "let made = reduceOn(op, a.$f, axes, keepdims)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"reductions\")")
request(code, list, "scanAt(op: ReduceOp; a: Array; axis: int): Array {.canFail.}", "a.bk", "capReduced",
  "let made = scanOn(op, a.$f, axis)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"reductions\")")

# Arranged. `join` is called by name, not through a concept: see concepts.nim
request(code, list, "joinAt(parts: openArray[Array]; axis: int): Array {.canFail.}", "parts[0].bk", "capArranged",
  "var own: seq[$T] = @[]\nfor p in parts: own.add p.$f\nlet made = join(own, axis)\nresult = Array(bk: $K, $f: made)",
  "result = parts[0]\nlacks($K, \"joining, taking or sorting\")")
request(code, list, "takeAt(a, indices: Array; axis: int): Array {.canFail.}", "a.bk", "capArranged",
  "let made = takeOn(a.$f, indices.$f, axis)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"joining, taking or sorting\")")
request(code, list, "sortAt(a: Array; axis: int; descending: bool): Array {.canFail.}", "a.bk", "capArranged",
  "let made = sortOn(a.$f, axis, descending)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"joining, taking or sorting\")")
request(code, list, "argsortAt(a: Array; axis: int; descending: bool): Array {.canFail.}", "a.bk", "capArranged",
  "let made = argsortOn(a.$f, axis, descending)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"joining, taking or sorting\")")
request(code, list, "searchAt(a, probes: Array; right: bool): Array {.canFail.}", "a.bk", "capArranged",
  "let made = searchOn(a.$f, probes.$f, right)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"joining, taking or sorting\")")

# Multiplied
request(code, list, "matrixProductAt(a, b: Array): Array {.canFail.}", "a.bk", "capMultiplied",
  "let made = matrixProductOn(a.$f, b.$f)\nresult = Array(bk: $K, $f: made)",
  "result = a\nlacks($K, \"matrix product\")")

# Masked
request(code, list, "writeWhereAt(a, mask, b: Array) {.canFail.}", "a.bk", "capMasked",
  "writeWhereOn(a.$f, mask.$f, b.$f)",
  "lacks($K, \"writing through a mask\")")

# Reused. The count of owners is asked for the operands the caller will not look at again
request(code, list, "binaryOverAt(op: BinaryOp; a, b: Array; first, second: bool): Array {.canFail.}", "a.bk", "capReused",
  "var place = onNew\nlet own = binaryOverOn(op, a.$f, b.$f, first and alone(a), second and alone(b), place)\n" &
  "case place\nof onNew: result = Array(bk: $K, $f: own)\nof onFirst: result = a\nof onSecond: result = b",
  "result = binaryAt(op, a, b)")
request(code, list, "updateAt(op: BinaryOp; a, b: Array): bool {.canFail.}", "a.bk", "capReused",
  "result = updateOn(op, a.$f, b.$f)", "result = false")

result = parseStmt(code)
