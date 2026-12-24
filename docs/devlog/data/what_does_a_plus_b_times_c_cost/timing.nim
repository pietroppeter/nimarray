## The clock of the post *What does `a + b * c` cost?*, shared by loops.nim, library.nim and
## fused_bench.nim: the fastest of eleven rounds, each repeating the work for at least 20 ms,
## as in the post *Are smaller strides faster?*.
import std/[monotimes, times]
when defined(nimony):
  import std/syncio   # Nimony's `quit` and `echo` live here
  export syncio

const
  sizes* = [10, 1000, 10_000, 100_000, 1_000_000, 1_048_576]
  rounds* = 11
  roundNs* = 20_000_000

func batchFor*(n: int): int =
  ## How many runs between two readings of the clock, so that reading it is not what is
  ## timed on ten items: enough runs to go over ten thousand items.
  max(1, 10_000 div n)

template nsEach*(batch: int; body: untyped): float =
  ## Nanoseconds for one run of `body`: the fastest of `rounds` rounds of at least `roundNs`.
  ## The clock is read every `batch` runs.
  var fastest = 1e30
  for round in 0 ..< rounds:
    var reps = 0
    var elapsed = 0'i64
    let start = getMonoTime()
    while elapsed < roundNs:
      for again in 0 ..< batch: body
      reps += batch
      elapsed = (getMonoTime() - start).inNanoseconds
    let each = float(elapsed) / float(reps)
    if each < fastest: fastest = each
  fastest

func r2*(x: float): string =
  ## A number with two decimals, the same text on C and on JavaScript.
  let cents = int(x * 100 + 0.5)
  result = $(cents div 100) & "."
  if cents mod 100 < 10: result.add "0"
  result.add $(cents mod 100)

func targetName*(): string =
  when defined(nimony): "C, by Nimony"
  elif defined(js):
    when defined(nodejs): "JavaScript, Node" else: "JavaScript, browser"
  else: "C"

template sure*(condition: bool) =
  ## A check that stays in a build with `-d:danger`, on Nim and on Nimony: a wrong answer
  ## must not be timed.
  if not condition: quit("a check of the measurement failed")
