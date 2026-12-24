## whole program
## A program as Nimony wants it. The same file compiles on Nim 2 and with `nim js`.
import std/syncio
import nimarray

proc main() {.raises: ArrayError.} =
  let table = reshape(arange(12), @[3, 4])
  echo table[_, 0] + 1
  echo sum(table, axis = 0)

try:
  main()
except ArrayError as e:
  echo e.msg
