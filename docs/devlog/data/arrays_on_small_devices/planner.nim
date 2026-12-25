## Where to put arrays that do not all live at once: the greedy plan of TensorFlow Lite Micro
## (`greedy_memory_planner.h` says it in words), as a toy. Largest first; each goes in the first
## gap left by the arrays that live at the same time.
import std/algorithm

type Piece* = object
  name*: string
  items*: int         ## how many numbers it holds
  first*, last*: int  ## the first and the last step that needs it
  start*: int         ## where the plan puts it

proc plan*(pieces: var seq[Piece]) =
  ## Gives every piece its `start`.
  var largestFirst: seq[(int, int)]
  for i, p in pieces: largestFirst.add (-p.items, i)
  largestFirst.sort()
  var placed: seq[int]
  for (_, i) in largestFirst:
    let p = pieces[i]
    var alive: seq[(int, int)]     # what is taken while this piece lives
    for j in placed:
      let q = pieces[j]
      if q.first <= p.last and p.first <= q.last: alive.add (q.start, q.start + q.items)
    alive.sort()
    var at = 0
    for (start, stop) in alive:
      if start - at >= p.items: break
      at = max(at, stop)
    pieces[i].start = at
    placed.add i

proc oneAfterTheOther*(pieces: seq[Piece]): seq[Piece] =
  ## The plan that shares nothing.
  result = pieces
  var at = 0
  for p in result.mitems:
    p.start = at
    at += p.items

proc height*(pieces: seq[Piece]): int =
  ## How many numbers the whole plan needs room for.
  for p in pieces: result = max(result, p.start + p.items)

proc overlaps*(pieces: seq[Piece]): bool =
  ## Whether two pieces share a place while both live: a plan must never.
  for i in 0 ..< pieces.len:
    for j in 0 ..< i:
      let (p, q) = (pieces[i], pieces[j])
      if p.first <= q.last and q.first <= p.last and
         p.start < q.start + q.items and q.start < p.start + p.items: return true
