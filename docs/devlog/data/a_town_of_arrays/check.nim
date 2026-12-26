## What must be true of a town, whatever its number: run by the post when it is built, and by targets.sh on the three targets.
import narry
when defined(nimony): import std/syncio
import town, view

proc must(ok: Array; what: string) {.raises: ArrayError.} =
  if not toBool(all(ok)):
    fail(what)

proc checkTown*(seed: int): string {.raises: ArrayError.} =
  let t = buildTown(seed)
  let l = t.land
  let homes = toInts(t.homes)
  let (x, y, wet) = (l.x.reshape([-1]), l.y.reshape([-1]), l.water.reshape([-1]))
  must(not take(wet, t.homes), "a house in the lake")
  let apart = hypot(take(x, t.homes)[_, newaxis] - take(x, t.homes), take(y, t.homes)[_, newaxis] - take(y, t.homes))
  must(apart + eye(homes.len) > 0.124, "two houses on one plot")
  # nobody can come sooner by asking a neighbour first, and everybody arrives
  must(isfinite(t.walks.time), "a place without a way to church")
  let time = t.walks.time.reshape([-1])
  must((take(time, t.walks.next) < time) or (arange(posts * posts) == t.church), "a step that does not come nearer")
  var at = t.homes
  for k in 1 .. 3 * posts: at = take(t.walks.next, at)
  must(at == t.church, "a walker who is lost")
  # the matrix product keeps the length of what it turns
  let s = sceneOf(t)
  let table = eye(0.7, 0.52)
  must(abs(table ∙ table.T - eye(3)) < 1e-12, "an eye that bends the town")
  let turned = vectorNorm(s.mesh.corners ∙ table, 1)
  must(abs(turned - vectorNorm(s.mesh.corners, 1)) < 1e-12, "a corner that moved while turning")
  result = "town " & $seed & ": " & $homes.len & " houses, " & $shape(s.mesh.faces)[0] & " faces, every check holds"

proc fingerprint*(seed: int): string {.raises: ArrayError.} =
  ## What a town decided, in whole numbers: the same on every target when the draws are.
  let t = buildTown(seed)
  "church at " & $t.church & ", first homes " & $toInts(t.homes[0 .. 4]) & ", sum of homes " & $toInt(sum(t.homes)) & ", posts in the lake " & $toInt(sum(t.land.water))

when isMainModule:
  try:
    for seed in 7 .. 9: echo checkTown(seed)
    var line = ""
    for seed in 7 .. 9: line.add fingerprint(seed) & "; "
    echo line
  except ArrayError: echo "failed"
