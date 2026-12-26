## Checks the drums and prints one line. The post runs it when the page is built; targets.sh runs it on Nim, on JavaScript and on Nimony.
## - In both pairs, each drum has as many points as the other, and the same tones.
## - `carry` turns every movement of one drum into one of the other, checked in whole numbers, and loses none (its rank is full).
## - The lowest tone of the pair of 1992 beside the published value; hit where six triangles meet, the pair of 1994 moves alike.
import nimarray
import drums, pairs, carry

proc apart*(a, b: Array): float {.raises: ArrayError.} = toFloat(max(abs(a - b)))

proc checkDrums*(): string {.raises: ArrayError.} =
  var worst = 0.0
  for pair in 0 .. 1:
    let (a, b) = if pair == 0: (sevens(0, 6), sevens(1, 6)) else: (twins(0, 2), twins(1, 2))
    if a.points != b.points: fail("one drum has more points than the other")
    worst = max(worst, apart(a.tones, b.tones))
    let c = carry(a, b, signs(a.folds, b.folds, a.triangles.len, 1))
    if not toBool(all(matmul(c, a.table) == matmul(b.table, c))): fail("a movement is not carried over")
    if toInt(matrixRank(astype(c, dtFloat64))) != a.points: fail("carry loses a movement")
  if worst > 1e-11: fail("the tones differ by " & $worst)
  let low = toFloat(sevens(0, 8).tones[0])
  if abs(low - 2.5434187) > 1e-6: fail("the lowest tone is " & $low)
  let (a, b) = (twins(0, 2), twins(1, 2))
  let (x, y) = (a.modes, b.modes)
  let (p, q) = (abs(x.shapes[a.pointAt(a.meeting), 0 .. 5]), abs(y.shapes[b.pointAt(b.meeting), 0 .. 5]))
  if apart(p, q) > 1e-11: fail("the twins do not move alike")
  result = "two pairs of drums, " & $sevens(0, 6).points & " and " & $a.points & " points: the same tones, every movement carried over, and the twins move alike"

when isMainModule:
  when defined(nimony): import std/syncio
  try: echo checkDrums()
  except ArrayError as e: echo e.msg
