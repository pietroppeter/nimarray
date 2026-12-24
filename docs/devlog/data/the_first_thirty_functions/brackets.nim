## A try-out of indexing with brackets, for the choice the post asks Pietro (decision 0026):
## `a[1, 0 ..< 2]`, written with the library's `slice` and `squeeze`. Not in the library.
## Run it with `nim r`, `nim js -d:nodejs -r` and `sh tools/nimonytest.sh <this file>`.
when defined(nimony):
  import std/syncio
import nimarray

include nimarray/compat/canfail

type
  IndexKind = enum ikOne, ikRange, ikAll
  Index = object
    kind: IndexKind
    first, last, step: int      # `last` is not included

const whole = Index(kind: ikAll, first: 0, last: 0, step: 1)

proc toIndex(i: int): Index = Index(kind: ikOne, first: i, last: i + 1, step: 1)
proc toIndex(s: HSlice[int, int]): Index = Index(kind: ikRange, first: s.a, last: s.b + 1, step: 1)
proc toIndex(i: Index): Index = i
# `|` binds tighter than `..<`, so `0 ..< 4 | 2` is `0 ..< (4 | 2)`: the end and its step
# travel together (Arraymancer's way)
type Stepped = object
  stop, step: int
proc `|`(stop, step: int): Stepped = Stepped(stop: stop, step: step)
proc `..<`(first: int; s: Stepped): Index = Index(kind: ikRange, first: first, last: s.stop, step: s.step)
proc `..`(first: int; s: Stepped): Index = Index(kind: ikRange, first: first, last: s.stop + 1, step: s.step)

proc index(a: Array; indices: openArray[Index]): Array {.canFail.} =
  result = a
  var axis = 0
  for i in indices:
    case i.kind
    of ikAll: axis = axis + 1
    of ikRange:
      result = slice(result, axis, i.first, i.last, i.step)
      axis = axis + 1
    of ikOne:
      # a whole number takes one item along the axis, and the axis goes
      let at = if i.first < 0: i.first + shape(result)[axis] else: i.first
      result = squeeze(slice(result, axis, at, at + 1, 1), axis)

proc `[]`(a: Array; i: int): Array {.canFail.} = index(a, [toIndex(i)])
proc `[]`(a: Array; i: HSlice[int, int]): Array {.canFail.} = index(a, [toIndex(i)])
proc `[]`(a: Array; i: Index): Array {.canFail.} = index(a, [i])
# two indices of any kind: a template, because Nimony checks a generic when it is declared and
# cannot yet know which `toIndex` an unknown type would take
template `[]`(a: Array; i, j: untyped): Array = index(a, [toIndex(i), toIndex(j)])

proc main() {.canFail.} =
  let a = reshape(arange(12), @[3, 4])
  echo $(a[1])                    # a row: the axis goes
  echo $(a[1, 2])                 # one number, as an array with no axes
  echo $(a[0 ..< 2, 1 ..< 3])     # a block
  echo $(a[whole, 0])               # a column
  echo $(a[whole, 0 ..< 4 | 2])     # every second column
  echo $(a[-1, 1 .. 2])           # the last row; `..` includes its end, as in Nim

try: main()
except ArrayError as e: echo e.msg
