## Checks heal.nim against the loops of plain.nim, bit for bit, against the equations solved by
## NumPy (expected.nim), on the tape backend, and against what is known of such means. Prints
## one line. targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs it when the
## page is built.
when defined(nimony): import std/syncio
import std/math
import nimarray
import heal, scene, plain, expected

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc same(a: seq[float]; b: seq[float]): bool =
  ## The same numbers, and missing in the same places.
  if a.len != b.len: return false
  for i in 0 ..< a.len:
    if a[i] != b[i] and not (a[i] != a[i] and b[i] != b[i]): return false
  true

proc checkHeal*(): string {.raises: ArrayError.} =
  let truth = scene()
  # the loops, turn by turn: the scratches reach the edges of the picture, the grains its corners
  let masks = @[disc(30.0, 72.0, 7.0), scratch(), grains(0.9, 1)]
  for k in 0 ..< masks.len:
    var p = lose(truth, masks[k])
    var q = toFloats(p)
    let missing = plainPlaces(q)
    let at = places(masks[k])
    while toBool(any(isnan(p))):
      p = close(p)
      q = plainClose(q, rows, columns)
      sure same(toFloats(p), q), "close, mask " & $k
    p = copy(p)
    var next = newSeq[float](missing.len)
    for turn in 1 .. 20:
      let moved = settle(p, at)
      sure moved == plainSettle(q, missing, next, rows, columns), "how far, mask " & $k
      sure same(toFloats(p), q), "settle, mask " & $k
  # the equations
  let small = reshape(asarray(damaged), smallShape)
  let healed = heal(small, still = 1e-13)
  let hole = isnan(small)
  sure toFloat(max(abs(healed.settled[hole] - asarray(solved)))) < 1e-10, "the equations"
  # the other way to write a turn comes to rest at the same picture
  var whole = healed.closed
  for turn in 1 .. 600: whole = settleWhole(whole, hole)
  sure toFloat(max(abs(whole - healed.settled))) < 1e-10, "the turn over the whole picture"
  # the tape: closing without a write, read after every turn
  var taped = asarray(values(small), bkTape)
  var turns = 0
  while toBool(any(isnan(taped))):
    taped = asarray(values(closeJoined(taped)), bkTape)
    inc turns
  sure turns == healed.closing and same(toFloats(taped), toFloats(healed.closed)), "the tape"
  # a slope heals to itself, and nothing healed is darker or lighter than what was there
  let slope = 0.2 + 0.01 * expandDims(arange(20), 1) + 0.02 * arange(20)
  let gap = disc(9.0, 10.0, 5.0, @[20, 20])
  sure toFloat(max(abs(heal(lose(slope, gap), still = 1e-13).settled - slope))) < 1e-10, "a slope"
  let known = small[not hole]
  sure toBool(max(healed.settled) <= max(known)) and toBool(min(healed.settled) >= min(known)), "the range"
  result = "heal: ok (3 masks against the loops, bit for bit; " & $solved.len &
    " equations; the tape; a slope; the range)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkHeal()
  try: main()
  except ArrayError as e: echo e.msg
