## A piece of src/narry/backends/tape.nim as it was when this post was written; it has changed since.

proc refuseStale(a: TapeArray) {.canFail.} =
  ## Fails on a part that a write into its array has left behind.
  if a.seen != a.marks.writes:
    fail("this array was read from another one, which was then written through a mask: on the " &
         "backend tape it does not see the write. Read it again")
