## Draws a week of temperatures three times, with a sentinel, with NaN and with a mask, and
## under each the answer nimarray gives to a question. Tapping a day in the page loses it or
## finds it again. SVG text, in the page's own colours. Used by the page and by app.nim.
import std/strutils
import nimarray
import masked

type Question* = enum
  quMean = "the mean", quWarmest = "the warmest", quColdest = "the coldest", quOver = "days over 22"

const
  days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
  week* = @[21.0, 23.0, 22.0, 25.0, 24.0, 19.0, 20.0]   ## invented, in degrees
  tile = 44.0
  gap = 4.0
  tall = 30.0

func n(x: float): string = formatFloat(x, ffDecimal, 1)

func number(x: float): string =
  ## As short as it can be: 22, -1410.6, nan.
  if x != x: return "nan"
  result = formatFloat(x, ffDecimal, 1)
  if result.endsWith(".0"): result.setLen(result.len - 2)

proc ask(x: Array; q: Question): float {.raises: ArrayError.} =
  ## The question, asked as if nothing were missing.
  case q
  of quMean: toFloat(mean(x))
  of quWarmest: toFloat(max(x))
  of quColdest: toFloat(min(x))
  of quOver: toFloat(astype(sum(x > 22), dtFloat64))

proc ask(m: Masked; q: Question): Masked {.raises: ArrayError.} =
  case q
  of quMean: mean(m, @[0])
  of quWarmest: max(m, @[0])
  of quColdest: min(m, @[0])
  of quOver: Masked(data: astype(sum(m.data > 22 and not m.gone), dtFloat64), gone: all(m.gone))

func text(x, y: float; s: string; anchor = "start"; size = 11.5; fill = "var(--neutral-8)"; weight = 500): string =
  "<text x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\" font-size=\"" & n(size) &
    "\" font-weight=\"" & $weight & "\" fill=\"" & fill & "\">" & s & "</text>"

func box(k: int; y, h: float; lost: bool; words: string; size = 13.0): string =
  ## One day: a tile, in the page's main colour where the number is not there.
  let x = float(k) * (tile + gap)
  let fill = if lost: "fill=\"var(--primary)\"" else: "fill=\"currentColor\" fill-opacity=\"0.07\""
  "<g data-i=\"" & $k & "\"><rect " & fill & " x=\"" & n(x) & "\" y=\"" & n(y) & "\" width=\"" & n(tile) & "\" height=\"" & n(h) & "\"/>" &
    text(x + tile / 2, y + h / 2 + size * 0.36, words, "middle", size, (if lost: "var(--paper)" else: "currentColor"),
         (if lost: 600 else: 500)) & "</g>"

proc drawWeek*(lost: seq[bool]; q = quMean): string =
  let gone = asarray(lost)
  let x = asarray(week)
  let sentinel = where(gone, -9999.0, x)
  let holed = where(gone, NaN, x)
  let m = masked(x, gone)
  let there = toInt(sum(not gone))
  let best = ask(m, q)
  let known = not toBool(best.gone)
  let right = toFloat(best.data)
  var parts = ""
  var y = 0.0

  proc heading(s: string) =
    parts.add text(0, y + 13, s, size = 13.5, fill = "currentColor", weight = 600)
    y += 20
  proc row(h: float; words: proc (k: int): string; size = 13.0) =
    for k in 0 ..< week.len: parts.add box(k, y, h, lost[k], words(k), size)
    y += h
  proc answer(value, note: string; fine: bool) =
    let colour = if fine: "var(--success-text)" else: "var(--primary-text)"
    parts.add text(0, y + 18, $q & ": <tspan font-weight=\"700\">" & value & "</tspan>", size = 13.5, fill = "currentColor")
    parts.add text(332, y + 18, note, anchor = "end", size = 12, fill = colour, weight = 600)
    y += 42

  for k in 0 ..< week.len: parts.add text(float(k) * (tile + gap) + tile / 2, 10, days[k], anchor = "middle")
  y = 20
  let nobody = there == week.len
  let a = ask(sentinel, q)
  heading "1. A sentinel: −9999 means “lost”"
  row tall, proc (k: int): string = (if lost[k]: "−9999" else: number(week[k]))
  answer number(a).replace("-", "−"), (if nobody: "nothing is missing" elif known and a == right: "right, by luck" else: "wrong"),
    nobody or (known and a == right)
  let b = ask(holed, q)
  heading "2. NaN: not a number"
  row tall, proc (k: int): string = (if lost[k]: "nan" else: number(week[k]))
  answer number(b), (if nobody: "nothing is missing" elif b != b: "it says something is lost" else: "a lost day counts as not over"),
    nobody or b != b
  heading "3. A mask: the numbers, and which are gone"
  row tall, proc (k: int): string = (if lost[k]: "?" else: number(week[k]))
  y += 3
  row 18, (proc (k: int): string = (if lost[k]: "gone" else: "ok")), 10.5
  answer (if known: number(right) else: "--"), (if nobody: "nothing is missing" elif known: "of the " & $there & " days there are" else: "nothing to answer from"), true
  y -= 14
  "<svg font-family=\"var(--display)\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 332 " & n(y) & "\" width=\"332\" role=\"img\" aria-label=\"" &
    "A week of temperatures with " & $(week.len - there) & " lost, three ways, and what each answers for " & $q & "\">" & parts & "</svg>"
