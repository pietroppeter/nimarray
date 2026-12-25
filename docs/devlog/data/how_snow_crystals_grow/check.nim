## Checks the four models where something can be checked, and prints one line. The post runs it when the page is built;
## targets.sh runs it on Nim, on JavaScript and on Nimony.
## - Packard's rule beside the numbers printed in Gravner and Griffeath's first paper (2006): after 2^n steps the crystal
##   reaches 2^n tiles from the middle, and the share of ice goes to 0.6353 for the rule 1 and to 5/6 for the rule 13.
## - Gravner and Griffeath's model: no step changes the mass, and the crystal covers the same tiles after a sixth of a turn.
## - Reiter's model and the sticking particles: the same crystal every time (the tiles are counted).
import nimarray
import hexgrid, packard, sticking, reiter, gravner_griffeath, recipes

proc share*(r: Rule; radius: int): float {.raises: ArrayError.} =
  ## The share of ice among the tiles up to `radius` from the middle, after twice as many steps.
  let edge = 2 * radius + 4
  let ice = grown(r, edge, steps = 2 * radius)
  let far = tilesFromMiddle(edge)
  if reach(ice, far) != 2 * radius: fail("Packard's rule " & r.name & " did not reach " & $(2 * radius) & " tiles in as many steps")
  result = float(toInt(countNonzero(ice and far <= radius))) / float(3 * radius * (radius + 1) + 1)

proc checkModels*(): string {.raises: ArrayError.} =
  let (one, two) = (share(rule([1]), 32), share(rule([1, 3]), 32))
  if abs(one - 0.6353) > 0.02 or abs(two - 5.0 / 6.0) > 0.02: fail("Packard's shares: " & $one & " and " & $two)
  if share(rule([1, 3, 5]), 32) != two: fail("the rules 13 and 135 differ")
  var s = snowfake(recipe("dendrite").n, 40)
  let before = s.mass
  while not s.done: s.grow()
  if abs(s.mass - before) > 1e-9 * before: fail("the mass went from " & $before & " to " & $s.mass)
  if not s.isSixfold: fail("the crystal is not the same after a sixth of a turn")
  let tiles = toInt(countNonzero(s.attached))
  let r = grown(0.5, 0.001, edge = 30)
  let water = toInt(countNonzero(r.ice))
  let a = grown(100, 40)
  result = "Packard's shares of ice " & $(float(int(one * 10000)) / 10000) & " and " & $(float(int(two * 10000)) / 10000) &
    "; a crystal of Gravner and Griffeath's of " & $tiles & " tiles in " & $s.steps & " steps, mass kept, six-fold; Reiter's of " &
    $water & " tiles in " & $r.steps & " steps; " & $a.stuck & " particles stuck in " & $a.steps & " steps"

when isMainModule:
  when defined(nimony): import std/syncio
  try: echo checkModels()
  except ArrayError as e: echo e.msg
