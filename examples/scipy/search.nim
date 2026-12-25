## port-part-of: scipy/optimize/src/lbfgsb.c
## How far to go along a direction: `dcsrch` and `dcstep` of MINPACK-2, by Jorge Moré and David
## Thuente, as SciPy 1.18.1 has them in C. Plain floats and no array. The bounds on the step that
## L-BFGS-B sets are written in as constants: at least 0, at most 1e10. One thing is ours: a length
## where the function has no number (decision 0075).
##
## Made by `startSearch`, then told what is at the length `t`, until it is `done`.
import std/math

type
  Search* = object
    ## The search along one direction. `t` is the length to try next, or the one that was found.
    t*: float
    done*: bool
    bracketed, second: bool
    v0, slope0: float                      ## at the start
    near, nearV, nearSlope: float          ## the best length so far
    far, farV, farSlope: float             ## the other end of the interval
    low, high: float                       ## where the next length may be
    width, oldWidth: float
    wall: float                            ## the shortest length that gave no number

const
  enough = 1e-3          ## of the fall that the slope at the start promises
  flatter = 0.9          ## the slope must be under this part of the first one
  narrow = 0.1           ## an interval this narrow, for its size, ends the search
  most = 1e10

proc startSearch*(v, slope, t: float): Search =
  ## From a place where the function is `v` and falls with `slope`; `t` is the first length.
  Search(t: t, done: false, bracketed: false, second: false, v0: v, slope0: slope, near: 0.0, nearV: v, nearSlope: slope,
         far: 0.0, farV: v, farSlope: slope, low: 0.0, high: 5.0 * t, width: most, oldWidth: 2.0 * most,
         wall: 2.0 * most)

proc isNumber*(x: float): bool = x - x == 0.0
  ## Neither infinite nor NaN.

proc cubic(a, av, aslope, b, bv, bslope: float; atLeast0: bool): (float, float) =
  ## `theta` and `gamma` of the curve of third degree through two places, with their slopes.
  let theta = 3.0 * (av - bv) / (b - a) + aslope + bslope
  let s = max(abs(theta), max(abs(aslope), abs(bslope)))
  let r = theta / s
  var under = r * r - (aslope / s) * (bslope / s)
  if atLeast0: under = max(0.0, under)
  (theta, s * sqrt(under))

proc step(near, nearV, nearSlope, far, farV, farSlope, t: var float; v, slope: float;
          bracketed: var bool; low, high: float) =
  ## The next length to try, from curves through what is known, and the new interval.
  let turns = slope * (nearSlope / abs(nearSlope)) < 0.0
  var next: float
  if v > nearV:                            # higher than the best: the lowest place is between them
    var (theta, gamma) = cubic(near, nearV, nearSlope, t, v, slope, false)
    if t < near: gamma = -gamma
    let r = ((gamma - nearSlope) + theta) / (((gamma - nearSlope) + gamma) + slope)
    let c = near + r * (t - near)
    let q = near + ((nearSlope / ((nearV - v) / (t - near) + nearSlope)) / 2.0) * (t - near)
    next = if abs(c - near) < abs(q - near): c else: c + (q - c) / 2.0
    bracketed = true
  elif turns:                              # lower, and past the lowest place
    var (theta, gamma) = cubic(near, nearV, nearSlope, t, v, slope, false)
    if t > near: gamma = -gamma
    let r = ((gamma - slope) + theta) / (((gamma - slope) + gamma) + nearSlope)
    let c = t + r * (near - t)
    let q = t + (slope / (slope - nearSlope)) * (near - t)
    next = if abs(c - t) > abs(q - t): c else: q
    bracketed = true
  elif abs(slope) < abs(nearSlope):        # lower, still falling, and flatter
    var (theta, gamma) = cubic(near, nearV, nearSlope, t, v, slope, true)
    if t > near: gamma = -gamma
    let r = ((gamma - slope) + theta) / ((gamma + (nearSlope - slope)) + gamma)
    let c = if r < 0.0 and gamma != 0.0: t + r * (near - t) elif t > near: high else: low
    let q = t + (slope / (slope - nearSlope)) * (near - t)
    if bracketed:
      next = if abs(c - t) < abs(q - t): c else: q
      let limit = t + 0.66 * (far - t)
      next = if t > near: min(limit, next) else: max(limit, next)
    else:
      next = if abs(c - t) > abs(q - t): c else: q
      next = max(low, min(high, next))
  elif bracketed:                          # lower, still falling, and no flatter
    var (theta, gamma) = cubic(t, v, slope, far, farV, farSlope, false)
    if t > far: gamma = -gamma
    let r = ((gamma - slope) + theta) / (((gamma - slope) + gamma) + farSlope)
    next = t + r * (far - t)
  else:
    next = if t > near: high else: low
  if v > nearV:
    far = t; farV = v; farSlope = slope
  else:
    if turns:
      far = near; farV = nearV; farSlope = nearSlope
    near = t; nearV = v; nearSlope = slope
  t = next

proc tell*(s: var Search; v, slope: float) =
  ## At the length `s.t` the function is `v`, with `slope` along the direction. Either the search is
  ## done, or `s.t` is the next length to try.
  if not isNumber(v) or not isNumber(slope):            # too far: half as far, and never again beyond here
    s.wall = min(s.wall, s.t)
    s.t = s.near + 0.5 * (s.t - s.near)
    return
  let told = s.t
  let promised = enough * s.slope0
  let line = s.v0 + s.t * promised
  if not s.second and v <= line and slope >= 0.0: s.second = true
  if s.bracketed and (s.t <= s.low or s.t >= s.high or s.high - s.low <= narrow * s.high): s.done = true
  if s.t == most and v <= line and slope <= promised: s.done = true
  if s.t == 0.0 and (v > line or slope >= promised): s.done = true
  if v <= line and abs(slope) <= flatter * -s.slope0: s.done = true
  if s.done: return
  if not s.second and v <= s.nearV and v > line:        # not low enough yet: search on the function minus the line
    var nearV = s.nearV - s.near * promised
    var farV = s.farV - s.far * promised
    var nearSlope = s.nearSlope - promised
    var farSlope = s.farSlope - promised
    step(s.near, nearV, nearSlope, s.far, farV, farSlope, s.t, v - s.t * promised, slope - promised, s.bracketed, s.low, s.high)
    s.nearV = nearV + s.near * promised
    s.farV = farV + s.far * promised
    s.nearSlope = nearSlope + promised
    s.farSlope = farSlope + promised
  else:
    step(s.near, s.nearV, s.nearSlope, s.far, s.farV, s.farSlope, s.t, v, slope, s.bracketed, s.low, s.high)
  if s.bracketed:
    if abs(s.far - s.near) >= 0.66 * s.oldWidth: s.t = s.near + 0.5 * (s.far - s.near)
    s.oldWidth = s.width
    s.width = abs(s.far - s.near)
    s.low = min(s.near, s.far)
    s.high = max(s.near, s.far)
  else:
    s.low = s.t + 1.1 * (s.t - s.near)
    s.high = s.t + 4.0 * (s.t - s.near)
  s.t = min(max(s.t, 0.0), most)
  if s.bracketed and (s.t <= s.low or s.t >= s.high or s.high - s.low <= narrow * s.high):
    s.t = s.near                                        # nothing between the ends is worth a look: the best of them
    if s.near == told: s.done = true                    # SciPy asks once more, and its Python layer hands back the last answer
  if s.t >= s.wall: s.t = s.near + 0.5 * (s.wall - s.near)
