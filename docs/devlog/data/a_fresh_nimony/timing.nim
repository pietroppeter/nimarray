## The clock of the post *How array loops get fast*: the fastest of nine rounds, each
## repeating the work for at least 10 ms and reading the clock once for many runs. The way of
## the post *What does `a + b * c` cost?*, with shorter rounds.
import std/[monotimes, times]
when defined(nimony):
  import std/syncio   # Nimony's `quit` and `echo` live here
  export syncio

const
  rounds* = 5
  roundNs* = 10_000_000

func batchFor*(n: int): int =
  ## How many runs between two readings of the clock: enough to go over ten thousand items.
  max(1, 10_000 div n)

template nsEach*(batch: int; body: untyped): float =
  ## Nanoseconds for one run of `body`.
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

func r3*(x: float): string =
  ## A number with three decimals, the same text on C and on JavaScript.
  let parts = int(x * 1000 + 0.5)
  result = $(parts div 1000) & "."
  let rest = parts mod 1000
  if rest < 100: result.add "0"
  if rest < 10: result.add "0"
  result.add $rest

template sure*(condition: bool) =
  ## A check that stays in a build with `-d:danger`: a wrong answer must not be timed.
  if not condition: quit("a check of the measurement failed")
