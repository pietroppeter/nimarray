## A new array lies in memory in the order its arguments do, as NumPy's does: the strides of
## 700 answers, and a sum over each, which adds in that order (reference/orders.nim, written by
## tools/orders.py).
import std/assertions
import nimarray
import ../tools/referee
import ../reference/orders

include nimarray/compat/canfail

proc splitOn(s: string; sep: char): seq[string] =
  result = @[]
  var word = ""
  for ch in s:
    if ch == sep:
      result.add word
      word = ""
    else: word.add ch
  result.add word

proc numbers(s: string): seq[int] =
  ## The integers of a text, wherever they are: what is not a digit or a minus separates them.
  result = @[]
  var value = 0
  var negative = false
  var inside = false
  for ch in s & " ":
    if ch >= '0' and ch <= '9':
      value = value * 10 + (ord(ch) - ord('0'))
      inside = true
    else:
      if inside: result.add (if negative: -value else: value)
      value = 0
      inside = false
      negative = ch == '-'

proc argument(text: string): Array {.canFail.} =
  let parts = splitOn(text, '/')
  let memory = numbers(parts[0])
  let steps = numbers(parts[2])
  var n = 1
  for length in memory: n = n * length
  result = permuteDims(reshape(arange(n) * 7919 % 1009 / asarray(1000.0), memory), numbers(parts[1]))
  for k in 0 ..< steps.len: result = slice(result, k, step = steps[k])

proc main() {.canFail.} =
  var checked = 0
  for line in splitOn(memoryOrders, '\n'):
    let parts = splitOn(line, '|')
    if parts.len < 4: continue
    let x = argument(parts[1])
    let axes = numbers(parts[0])
    var y = x
    if parts[0][0] == 'a': y = x + argument(parts[2])
    elif parts[0][0] == 'c':
      var joined = @[x]
      for k in 2 ..< parts.len - 2: joined.add argument(parts[k])
      y = concat(joined, axes[0])
    elif parts[0][0] == 'r': y = roll(x, axes[0], axes[1])
    elif parts[0][0] == 'w': y = where(x > 0.5, argument(parts[2]), argument(parts[3]))
    elif parts[0][0] == 'v': y = variance(x, axes, keepdims = true)
    elif parts[0][1] == 'u': y = sum(x, axes, keepdims = true)
    else: y = sqrt(x)
    let wanted = numbers(parts[parts.len - 2])
    for k in 0 ..< wanted.len:
      assert shape(y)[k] == 1 or strides(y)[k] == wanted[k], line
    assert " " & hexOfFloat(toFloat(sum(y)), false) == parts[parts.len - 1], line
    checked = checked + 1
  assert checked == 700

try:
  main()
except ArrayError as e:
  assert false, e.msg
