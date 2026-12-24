## A try-out of indexing with brackets, for decision 0026: Nim's own syntax and meaning
## (Pietro, 24 December 2026). `a[1, 0 .. 1]`, `a[^1]`, `a[0 .. ^1, 0]`, written with the
## library's `slice` and `squeeze`. Not in the library.
## Run it with `nim r`, `nim js -d:nodejs -r` and `sh tools/nimonytest.sh <this file>`.
when defined(nimony):
  import std/syncio
import nimarray

include nimarray/compat/canfail

type
  IndexKind = enum ikOne, ikRange
  Index = object
    kind: IndexKind
    first, last, step: int          # `last` is included, as in Nim
    firstFromEnd, lastFromEnd: bool # written with `^`

proc toIndex(i: int): Index = Index(kind: ikOne, first: i, step: 1)
proc toIndex(i: BackwardsIndex): Index = Index(kind: ikOne, first: int(i), step: 1, firstFromEnd: true)
proc toIndex(s: HSlice[int, int]): Index = Index(kind: ikRange, first: s.a, last: s.b, step: 1)
proc toIndex(s: HSlice[int, BackwardsIndex]): Index =
  Index(kind: ikRange, first: s.a, last: int(s.b), step: 1, lastFromEnd: true)
proc toIndex(s: HSlice[BackwardsIndex, BackwardsIndex]): Index =
  Index(kind: ikRange, first: int(s.a), last: int(s.b), step: 1, firstFromEnd: true, lastFromEnd: true)
proc toIndex(i: Index): Index = i

proc index(a: Array; indices: openArray[Index]): Array {.canFail.} =
  result = a
  var axis = 0
  for i in indices:
    let n = shape(result)[axis]
    let first = if i.firstFromEnd: n - i.first else: i.first
    if i.kind == ikOne:
      # a whole number takes one item along the axis, and the axis goes
      if first < 0 or first >= n: fail("index " & $first & " is out of bounds for an axis of length " & $n)
      result = squeeze(slice(result, axis, first, first + 1, 1), axis)
    else:
      let last = if i.lastFromEnd: n - i.last else: i.last
      if first < 0 or last >= n: fail("slice " & $first & " .. " & $last & " is out of bounds for an axis of length " & $n)
      result = slice(result, axis, first, last + 1, i.step)
      axis = axis + 1

proc `[]`(a: Array; i: int): Array {.canFail.} = index(a, [toIndex(i)])
proc `[]`(a: Array; i: BackwardsIndex): Array {.canFail.} = index(a, [toIndex(i)])
proc `[]`(a: Array; i: HSlice[int, int]): Array {.canFail.} = index(a, [toIndex(i)])
proc `[]`(a: Array; i: HSlice[int, BackwardsIndex]): Array {.canFail.} = index(a, [toIndex(i)])
# two indices of any kind: a template, because Nimony checks a generic when it is declared and
# cannot yet know which `toIndex` an unknown type would take
template `[]`(a: Array; i, j: untyped): Array = index(a, [toIndex(i), toIndex(j)])

proc main() {.canFail.} =
  let a = reshape(arange(12), @[3, 4])
  echo $(a[1])                   # a row: the axis goes
  echo $(a[1, 2])                # one number, as an array with no axes
  echo $(a[0 .. 1, 1 .. 2])      # a block: `..` includes its end
  echo $(a[0 ..< 2, 1 ..< 3])    # the same block
  echo $(a[^1])                  # the last row
  echo $(a[^1, 1 .. ^1])         # the last row, from its second item to its last
  echo $(a[0 .. ^1, 0])          # a column: every row, as Nim writes "all of it"

try: main()
except ArrayError as e: echo e.msg
