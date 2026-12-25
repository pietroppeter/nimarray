## How far a ball flies, as a function that nimarray applies item by item: the example of the post.
## Without air. `g` is 9.81 metres per second squared.
import std/math
import nimarray

include nimarray/compat/canfail

const g* = 9.81

proc reach*(angle, speed, height: Array): Array {.canFail.} =
  ## Metres along the ground, for a ball that leaves a hand `height` metres up, at `speed`
  ## metres a second and `angle` degrees above the horizon.
  let a = angle * (PI / 180)
  let forward = speed * cos(a)
  let up = speed * sin(a)
  result = forward * (up + sqrt(up ^ 2 + 2 * g * height)) / g

proc short*(x: Array; args: seq[Array]): Array {.canFail.} =
  ## The angle where the ball flies farthest is where minus the reach is lowest. `args`: speed, height.
  result = -reach(x, args[0], args[1])

proc missing*(x: Array; args: seq[Array]): Array {.canFail.} =
  ## How far beyond a mark the ball lands, at speed `x`. `args`: angle, height, the mark.
  result = reach(args[0], x, args[1]) - args[2]
