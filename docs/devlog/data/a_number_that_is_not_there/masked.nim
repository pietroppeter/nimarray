## A masked array as a toy, for the post *A number that is not there*: two nimarray arrays side
## by side, the numbers and a mask that says which of them are gone. It uses the library's
## public functions and nothing else, so it lives outside `src/` and works on every backend.
## The idea, and the filling before each operation, are Paul Dubois's (`MA` in Numeric, 1999).
import std/strutils
import nimarray

type Masked* = object
  data*: Array    ## the numbers; where one is gone, whatever was there
  gone*: Array    ## bools of the same shape: true where the number is not there

proc masked*(data, gone: Array): Masked {.raises: ArrayError.} =
  ## `masked(x, x == -9999)`, or `masked(x, isnan(x))`.
  Masked(data: data, gone: broadcastTo(gone, data.shape))

proc filled*(m: Masked; value: float): Array {.raises: ArrayError.} =
  ## A plain array, with `value` in the holes.
  where(m.gone, value, m.data)

# ---- One number at a time: gone if either was

proc `+`*(a, b: Masked): Masked {.raises: ArrayError.} = Masked(data: a.data + b.data, gone: a.gone or b.gone)
proc `-`*(a, b: Masked): Masked {.raises: ArrayError.} = Masked(data: a.data - b.data, gone: a.gone or b.gone)
proc `*`*(a, b: Masked): Masked {.raises: ArrayError.} = Masked(data: a.data * b.data, gone: a.gone or b.gone)
proc `<`*(a: float; b: Masked): Masked {.raises: ArrayError.} = Masked(data: a < b.data, gone: b.gone)   # and so `b > a`

proc `or`*(a, b: Masked): Masked {.raises: ArrayError.} =
  ## True beside a hole is true, whatever the hole was hiding.
  let yes = (a.data and not a.gone) or (b.data and not b.gone)
  Masked(data: yes, gone: (a.gone or b.gone) and not yes)

# ---- Many numbers into one: fill the holes with what changes nothing

proc count*(m: Masked; axis: seq[int]): Array {.raises: ArrayError.} = countNonzero(not m.gone, axis)

proc answer(data: Array; m: Masked; axis: seq[int]; skip: bool): Masked {.raises: ArrayError.} =
  ## With `skip` an answer is gone when there was nothing to answer from; without, when
  ## anything was gone.
  Masked(data: data, gone: (if skip: all(m.gone, axis) else: any(m.gone, axis)))

proc sum*(m: Masked; axis: seq[int]; skip = true): Masked {.raises: ArrayError.} =
  answer(sum(filled(m, 0.0), axis), m, axis, skip)
proc max*(m: Masked; axis: seq[int]; skip = true): Masked {.raises: ArrayError.} =
  answer(max(filled(m, -inf), axis), m, axis, skip)
proc min*(m: Masked; axis: seq[int]; skip = true): Masked {.raises: ArrayError.} =
  answer(min(filled(m, inf), axis), m, axis, skip)
proc mean*(m: Masked; axis: seq[int]; skip = true): Masked {.raises: ArrayError.} =
  answer(sum(filled(m, 0.0), axis) / count(m, axis), m, axis, skip)

proc text*(m: Masked): string {.raises: ArrayError.} =
  ## The numbers of a row, or of no axis at all, with Numeric's `--` for one that is gone.
  let gone = toBools(m.gone)
  let isBool = m.data.dtype == dtBool
  var words: seq[string] = @[]
  for k in 0 ..< gone.len:
    if gone[k]: words.add "--"
    elif isBool: words.add(if toBools(m.data)[k]: "true" else: "false")
    else: words.add $toFloats(m.data)[k]
  result = words.join(" ")
