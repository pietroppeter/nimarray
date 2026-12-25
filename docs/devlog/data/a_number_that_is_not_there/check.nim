## Checks the toy of masked.nim: against the answers of numpy.ma (expected.nim, written by
## oracle.py), on every backend, and against R's rule for a true beside a hole. Prints one
## line. targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs it when the
## page is built.
when defined(nimony): import std/syncio
import nimarray
import masked, expected

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc same(m: Masked; expected: seq[float]; what: string) {.raises: ArrayError.} =
  ## The same holes, and the same numbers in between.
  let found = toFloats(filled(m, hole))
  sure found.len == expected.len, what & ": the shape"
  for k in 0 ..< found.len:
    sure abs(found[k] - expected[k]) <= 1e-12 * abs(expected[k]), what & ", item " & $k

proc table(data: seq[float]; gone: seq[bool]; backend: Backend): Masked {.raises: ArrayError.} =
  masked(reshape(asarray(data, backend = backend), @[6, 7]), reshape(asarray(gone, backend = backend), @[6, 7]))

proc checkMasked*(): string {.raises: ArrayError.} =
  for backend in Backend:
    let a = table(data, gone, backend)
    let b = table(other, lost, backend)
    same a + b, plus, "+"
    same a - b, minus, "-"
    same a * b, times, "*"
    same sum(a, @[1]), sumRows, "sum of the rows"
    same sum(a, @[0]), sumColumns, "sum of the columns"
    same mean(a, @[1]), meanRows, "mean of the rows"
    same mean(a, @[0]), meanColumns, "mean of the columns"
    same max(a, @[1]), maxRows, "max of the rows"
    same max(a, @[0]), maxColumns, "max of the columns"
    same min(a, @[1]), minRows, "min of the rows"
    same min(a, @[0]), minColumns, "min of the columns"
    # false, true and a hole beside a hole
    let known = masked(asarray(@[false, true, false], backend), asarray(@[false, false, true], backend))
    let unknown = masked(asarray(@[true, true, true], backend), asarray(@[true, true, true], backend))
    sure text(known or unknown) == "-- true --", "or"
    # what is left of 1, 2 and a hole, and what nobody can know
    let three = masked(asarray(@[1.0, 2.0, 50.0], backend = backend), asarray(@[false, false, true], backend))
    sure text(sum(three, @[0])) == "3.0", "sum, skipping"
    sure text(sum(three, @[0], skip = false)) == "--", "sum, not skipping"
    sure text(three > 1.5) == "false true --", ">"
  result = "masked: ok (11 answers of numpy.ma on a table of 6 by 7, on every backend; true beside a hole)"

when isMainModule:
  try: echo checkMasked()
  except ArrayError as e: echo e.msg
