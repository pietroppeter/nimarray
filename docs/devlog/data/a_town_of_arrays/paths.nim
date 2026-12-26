## The walkers: nobody plans the paths of this town. Everyone goes to church the cheapest way, and the snow is worn where many pass.
import narry
import land

const
  downs = [-1, -1, -1, 0, 0, 1, 1, 1]
  acrosses = [-1, 0, 1, -1, 1, -1, 0, 1]

proc neighbour(a: Array; k: int): Array {.raises: ArrayError.} =
  ## What stands one step away in direction k, and infinity outside the land.
  let wide = full([posts + 2, posts + 2], Inf)
  wide[1 .. ^2, 1 .. ^2] = a
  copy(wide[1 + downs[k] .. posts + downs[k], 1 + acrosses[k] .. posts + acrosses[k]])

type Walks* = object
  time*: Array       ## how long the walk to church is, from every post
  next*: Array       ## the post to step to, from every post (counted row by row)
  rounds*: int

proc walks*(land: Land; blocked: Array; church: int): Walks {.raises: ArrayError.} =
  ## The cheapest walk from everywhere at once: each round, every post asks its eight neighbours.
  var steps: seq[Array] = @[]
  let slow = 1.0 + 5.0 * astype(land.water, dtFloat64) + 6.0 * astype(blocked, dtFloat64)
  for k in 0 ..< 8:
    let flat = hypot(neighbour(land.x, k) - land.x, neighbour(land.y, k) - land.y)
    let climb = (neighbour(land.z, k) - land.z) / flat
    let cost = flat * (1.0 + 40.0 * climb ^ 2) * slow
    steps.add where(isfinite(cost), cost, Inf)
  let step = stack(steps)
  var time = full([posts * posts], Inf)
  time[church] = 0.0
  time = time.reshape([posts, posts])
  var ways = step
  var rounds = 0
  while true:
    var around: seq[Array] = @[]
    for k in 0 ..< 8: around.add neighbour(time, k)
    ways = stack(around) + step
    let sooner = minimum(time, min(ways, 0))
    inc rounds
    if toBool(all(sooner == time)): break
    time = sooner
  let hop = asarray(downs) * posts + asarray(acrosses)
  var next = arange(posts * posts) + take(hop, argmin(ways, 0).reshape([-1]))
  next[church] = church
  result = Walks(time: time, next: next, rounds: rounds)

proc tread*(w: Walks; homes: Array): Array {.raises: ArrayError.} =
  ## How many walkers pass each post when everybody goes to church.
  var at = homes
  let passed = zeros(posts * posts)
  for step in 0 ..< 4 * posts:
    let on = take(w.next, at)
    if toBool(all(on == at)): break
    let (places, many) = uniqueCounts(at)     # two walkers on one post count twice
    passed[places] += astype(many, dtFloat64)
    at = on
  passed.reshape([posts, posts])

proc soften*(a: Array): Array {.raises: ArrayError.} =
  ## Each number mixed with the ones around it.
  result = copy(a)
  result[1 .. ^2, _] = 0.5 * a[1 .. ^2, _] + 0.25 * (a[0 .. ^3, _] + a[2 .. ^1, _])
  let b = copy(result)
  result[_, 1 .. ^2] = 0.5 * b[_, 1 .. ^2] + 0.25 * (b[_, 0 .. ^3] + b[_, 2 .. ^1])
