## Times a step of Gravner and Griffeath's model and its pieces, and prints one line of JSON. measure.sh runs it as C and as
## JavaScript and writes speed.json, which the post reads: a page does not take timings when it is built.
import nimarray
import hexgrid, gravner_griffeath, recipes

when defined(js):
  proc clock(): float {.importjs: "(performance.now() / 1000)".}
else:
  import std/times
  proc clock(): float = epochTime()

template seconds(times: int; body: untyped): float =
  ## How long one run of `body` takes, from `times` runs.
  let start = clock()
  for i in 1 .. times: body
  (clock() - start) / float(times)

proc main() {.raises: ArrayError.} =
  const edge = 48                       # the floor of the figure to press: 97 tiles a side
  var s = snowfake(recipe("dendrite").n, edge)
  for i in 1 .. 200: s.grow()           # a crystal that has started, so every branch of a step has work
  var x = s.vapour
  let step = seconds(200): s.grow()
  let six = seconds(200): x = around(s.vapour)
  let one = seconds(1000): x = roll(s.vapour, 1, 0)
  let add = seconds(1000): x = s.vapour + s.vapour
  echo "{\"tiles\": ", (2 * edge + 1) * (2 * edge + 1), ", \"step\": ", step * 1e6, ", \"around\": ", six * 1e6, ", \"roll\": ", one * 1e6,
    ", \"add\": ", add * 1e6, "}"

try: main()
except ArrayError as e: echo e.msg
