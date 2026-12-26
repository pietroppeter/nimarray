## The leak, a thousand times: a power that a backend refuses. `one_leak.sh` runs it under each tool, on narry as it was before the fix.
import narry

proc attempt(n, down: Array) =
  try: discard n ^ down
  except ArrayError: discard

proc main() =
  let n = asarray([2, 3])
  let down = asarray([1, -1])
  attempt(n, down)
  let before = getOccupiedMem()
  for i in 1 .. 1000: attempt(n, down)
  when defined(showKept): echo getOccupiedMem() - before, " bytes kept"

main()
