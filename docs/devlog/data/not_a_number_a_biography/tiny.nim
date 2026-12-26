## Every float there is, when a float has only 8 bits: one for the sign, four for the exponent, three for the fraction, read
## by the rules of IEEE 754. A toy for the post *Not a number, a biography*: 256 tiles, small enough to see where NaN lives.
## Used by the page and by app.nim.
import std/[assertions, strutils]
when defined(nimony): import std/syncio

type Kind* = enum kiNumber, kiInfinity, kiNan

const
  side = 20.0
  top = 118.0

func exponent(byte: int): int = byte shr 3 and 15
func fraction(byte: int): int = byte and 7

func kindOf*(byte: int): Kind =
  ## An exponent of all ones is not an exponent: with an empty fraction it means infinity, with anything else NaN.
  if exponent(byte) < 15: kiNumber
  elif fraction(byte) == 0: kiInfinity
  else: kiNan

func valueOf*(byte: int): float =
  ## The number a byte stands for, when it stands for one.
  result = float(fraction(byte)) / 8
  var e = exponent(byte)
  if e == 0: e = 1                  # the smallest numbers have no 1 in front of the fraction
  else: result += 1
  for i in 7 ..< e: result *= 2
  for i in e ..< 7: result /= 2
  if byte >= 128: result = -result

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func short(x: float): string =
  result = formatFloat(x, ffDecimal, 7)
  while result.endsWith("0"): result.setLen(result.len - 1)
  if result.endsWith("."): result.setLen(result.len - 1)

func words*(byte: int): string =
  let minus = (if byte >= 128: "−" else: "")
  case kindOf(byte)
  of kiNan: "NaN"
  of kiInfinity: minus & "∞"
  of kiNumber: minus & short(abs(valueOf(byte)))

func why(byte: int): string =
  case kindOf(byte)
  of kiNan: "The exponent is all ones, and the fraction is not empty."
  of kiInfinity: "The exponent is all ones, and the fraction is empty."
  of kiNumber:
    if (byte and 127) == 0: "All zeros is zero, and the sign stays on it."
    elif exponent(byte) == 0: "An exponent of all zeros: the smallest numbers."
    else: "A number like any other."

func text(x, y: float; s: string; anchor = "start"; size = 11.5; fill = "var(--neutral-8)"; weight = 500): string =
  "<text x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\" font-size=\"" & n(size) &
    "\" font-weight=\"" & $weight & "\" fill=\"" & fill & "\">" & s & "</text>"

func drawTiny*(chosen: int): string =
  ## The eight bits of the chosen float, to flip, and under them all the 256, to choose from.
  var parts = ""
  let wide = 16 * side
  # the bits: their places say which part of the float they are
  const pitch = 38.0
  for b in 0 .. 7:
    let x = float(b) * pitch + (if b > 0: 7.0 else: 0.0) + (if b > 4: 7.0 else: 0.0)
    let on = (chosen shr (7 - b) and 1) == 1
    let fill = (if on: "fill=\"var(--secondary)\"" else: "fill=\"currentColor\" fill-opacity=\"0.08\"")
    parts.add "<g data-i=\"" & $(1000 + 7 - b) & "\"><rect x=\"" & n(x) & "\" y=\"16\" width=\"35\" height=\"40\" " & fill & "/>" &
      text(x + 17.5, 42, (if on: "1" else: "0"), "middle", 17, (if on: "var(--paper)" else: "currentColor"), 600) & "</g>"
  parts.add text(17.5, 10, "sign", "middle") & text(pitch * 2.5 + 7 + 17.5, 10, "exponent", "middle") & text(pitch * 6 + 14 + 17.5, 10, "fraction", "middle")
  parts.add text(0, 82, words(chosen), size = 21, fill = (if kindOf(chosen) == kiNan: "var(--primary-text)" else: "currentColor"), weight = 700)
  parts.add text(0, 102, why(chosen), size = 12.5)
  for byte in 0 .. 255:
    let (x, y) = (float(byte mod 16) * side, top + float(byte div 16) * side)
    let fill = case kindOf(byte)
      of kiNan: "fill=\"var(--primary)\""
      of kiInfinity: "fill=\"var(--secondary)\""
      of kiNumber: "fill=\"currentColor\" fill-opacity=\"" & formatFloat(0.05 + 0.02 * float(exponent(byte)), ffDecimal, 2) & "\""
    parts.add "<g data-i=\"" & $byte & "\"><rect x=\"" & n(x + 0.75) & "\" y=\"" & n(y + 0.75) & "\" width=\"" & n(side - 1.5) & "\" height=\"" & n(side - 1.5) & "\" " & fill & "/></g>"
  let (cx, cy) = (float(chosen mod 16) * side, top + float(chosen div 16) * side)
  parts.add "<rect x=\"" & n(cx) & "\" y=\"" & n(cy) & "\" width=\"" & n(side) & "\" height=\"" & n(side) & "\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2.5\"/>"
  let foot = top + wide + 18
  parts.add "<rect x=\"0\" y=\"" & n(foot - 10) & "\" width=\"11\" height=\"11\" fill=\"var(--primary)\"/>" & text(16, foot, "NaN")
  parts.add "<rect x=\"62\" y=\"" & n(foot - 10) & "\" width=\"11\" height=\"11\" fill=\"var(--secondary)\"/>" & text(78, foot, "infinity")
  parts.add "<rect x=\"142\" y=\"" & n(foot - 10) & "\" width=\"11\" height=\"11\" fill=\"currentColor\" fill-opacity=\"0.2\"/>" & text(158, foot, "a number, darker when larger")
  "<svg font-family=\"var(--display)\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"-2 0 324 " & n(foot + 6) & "\" width=\"324\" role=\"img\" aria-label=\"" &
    "All the 256 floats of 8 bits as tiles; the chosen one is " & words(chosen) & "\">" & parts & "</svg>"

when isMainModule:
  # against the definition, written the other way round: every number is a whole number of steps of 2^-9
  var count: array[Kind, int]
  for byte in 0 .. 255:
    inc count[kindOf(byte)]
    if kindOf(byte) == kiNumber: assert abs(valueOf(byte)) * 512 == float((if exponent(byte) == 0: fraction(byte) else: (8 + fraction(byte)) shl (exponent(byte) - 1)))
  assert count == [kiNumber: 240, kiInfinity: 2, kiNan: 14]
  echo "tiny: ok"
