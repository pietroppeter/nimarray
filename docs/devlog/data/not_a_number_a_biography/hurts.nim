## Numbers that hurt: fifteen things one expects of any array, asked of seven numbers, with narry. The post *Not a number, a
## biography* draws the answers; hurts.py asks NumPy the same, and `asText` must be what it wrote in hurts.txt.
import std/strutils
import narry
when defined(nimony): import std/syncio

const
  guests* = ["1", "−0", "5e−324", "1.8e308", "∞", "NaN", "−128"]
  sayings* = [
    "x is equal to x", "x − x is 0", "0 · x is 0", "x / x is 1", "(x + x) − x is x", "(x + 1) − 1 is x", "1 / (1 / x) is x",
    "1 / x is 1 / (x + 0)", "x &lt; x + 1", "|x| ≥ 0", "x &lt; 1 or x ≥ 1", "a sum, backwards", "a mean is in between",
    "a list twice, the same set", "sorted, in any order"]

proc guest(k: int; backend: Backend): Array {.raises: ArrayError.} =
  ## One number, in an array of one.
  case k
  of 0: asarray([1.0], backend)
  of 1: asarray([-0.0], backend)
  of 2: asarray([5e-324], backend)
  of 3: asarray([1.7976931348623157e308], backend)
  of 4: asarray([Inf], backend)
  of 5: asarray([NaN], backend)
  else: astype(asarray([-128], backend), dtInt8)

proc same(a, b: Array): bool {.raises: ArrayError.} =
  ## Equal, or both NaN.
  if a.dtype == dtInt8 or a.dtype == dtInt64: toBool(all(a == b))
  else: toBool(all((a == b) or (isnan(a) and isnan(b))))

proc holds*(saying, k: int; backend = defaultBackend): string {.raises: ArrayError.} =
  ## `y` or `n`, and `.` for a question that whole numbers are not asked.
  let x = guest(k, backend)
  let whole = k == 6
  if whole and saying in [3, 6, 7]: return "."
  let ok = case saying
    of 0: toBool(all(x == x))
    of 1: toBool(all(x - x == 0))
    of 2: toBool(all(x * 0 == 0))
    of 3: toBool(all(x / x == 1))
    of 4: same((x + x) - x, x)
    of 5: same((x + 1) - 1, x)
    of 6: same(1 / (1 / x), x)
    of 7: same(1 / x, 1 / (x + 0))
    of 8: toBool(all(x < x + 1))
    of 9: toBool(all(abs(x) >= 0))
    of 10: toBool(all((x < 1) or (x >= 1)))
    of 11:
      let v = concat([x, x, -x, ones(@[1], x.dtype, backend)])
      same(sum(v), sum(flip(v)))
    of 12:
      let v = concat([x, x])
      toBool(min(v) <= mean(v)) and toBool(mean(v) <= max(v))
    of 13:
      let v = concat([x, ones(@[1], x.dtype, backend)])
      size(uniqueValues(concat([v, v]))) == size(uniqueValues(v))
    else:
      let v = concat([ones(@[1], x.dtype, backend), x, zeros(@[1], x.dtype, backend)])
      same(sort(v), sort(flip(v)))
  if ok: "y" else: "n"

proc asText*(backend = defaultBackend): string {.raises: ArrayError.} =
  ## A line for each saying, a letter for each number.
  result = ""
  for s in 0 ..< sayings.len:
    if s > 0: result.add " "
    for k in 0 ..< guests.len: result.add holds(s, k, backend)

func n(x: float): string = formatFloat(x, ffDecimal, 1)

proc drawHurts*(answers: string): string =
  ## A tile for each answer: purple with a cross where the saying fails.
  let rows = answers.split(' ')
  const (left, pitch, tall, top) = (152.0, 26.0, 26.0, 62.0)
  var parts = ""
  for k, name in guests:
    let x = left + (float(k) + 0.5) * pitch + 4
    parts.add "<text transform=\"translate(" & n(x) & " " & n(top - 7) & ") rotate(-55)\" font-size=\"12.5\" font-weight=\"" & (if k == 5: "700" else: "500") &
      "\" fill=\"" & (if k == 5: "var(--primary-text)" else: "currentColor") & "\">" & name & "</text>"
  for s, row in rows:
    let y = top + float(s) * tall
    parts.add "<text x=\"0\" y=\"" & n(y + 17) & "\" font-size=\"12\" fill=\"currentColor\">" & sayings[s] & "</text>"
    for k in 0 ..< guests.len:
      let x = left + float(k) * pitch
      let c = row[k]
      if c == '.': continue
      parts.add "<rect x=\"" & n(x + 1) & "\" y=\"" & n(y + 1) & "\" width=\"" & n(pitch - 2) & "\" height=\"" & n(tall - 2) & "\" " &
        (if c == 'n': "fill=\"var(--primary)\"" else: "fill=\"var(--success)\" fill-opacity=\"0.28\"") & "/>"
      if c == 'n':
        parts.add "<text x=\"" & n(x + pitch / 2) & "\" y=\"" & n(y + 18) & "\" text-anchor=\"middle\" font-size=\"14\" font-weight=\"700\" fill=\"var(--paper)\">×</text>"
  "<svg font-family=\"var(--display)\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 352 " & n(top + float(rows.len) * tall + 2) & "\" width=\"352\" role=\"img\" aria-label=\"" &
    "Fifteen sayings about numbers, and which of seven numbers break them\">" & parts & "</svg>"

when isMainModule:
  try:
    for backend in Backend: echo asText(backend)
  except ArrayError as e: echo e.msg
