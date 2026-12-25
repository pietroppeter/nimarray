## The two charts of the post, as SVG text, and the count of words behind the first. Neither
## names a colour: they use the classes of the drawings of an array (`.arr`, and `.ax0`,
## `.ax1` for two of the colours, in docs/theme.nim).
import std/[strutils, unicode]

# ---- How long a line is

proc words*(line: string; apl = false): int =
  ## The words of a line, in APL or in Nim: a name, a number, or an operator, each one word.
  ## Brackets and dots do not count, and neither do commas, but in APL, where a comma is an
  ## operator: it joins two arrays.
  const signs = ["+", "-", "*", "/", "=", "%", "^", "<", ">", "|", "∙"]
  var inName = false
  var inSign = false
  for rune in line.runes:
    let c = $rune
    let letter = c.len == 1 and (c[0].isAlphaNumeric or c[0] == '_') or c == "¯"
    if letter:
      if not inName: inc result
      inName = true
      inSign = false
    elif not (apl and c == ",") and c[0] in {' ', '(', ')', '[', ']', ',', '.', ':', '\n', '@'}:
      inName = false
      inSign = false
    else:
      # Nim writes == with two signs, and it is one word; in APL every sign is a word
      if not (inSign and c == "=" ): inc result
      inName = false
      inSign = c in signs

# ---- The charts

const width = 340

proc esc(s: string): string = s.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"))

proc text(x, y: int; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $x & "\" y=\"" & $y & "\" text-anchor=\"" & anchor & "\">" & esc(s) & "</text>"

proc svg(height: int; label, parts: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $height & "\" width=\"" & $width &
    "\" height=\"" & $height & "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"

type Pair* = object
  name*: string
  apl*, nim*: int

proc lengthChart*(pairs: seq[Pair]): string =
  ## For each program a line from its length in APL (a square) to its length in nimarray (a
  ## disc), on one scale of words.
  const left = 128
  const right = 14
  const pitch = 21
  const top = 48
  var most = 0
  for p in pairs: most = max(most, max(p.apl, p.nim))
  proc at(n: int): int = left + (width - left - right) * n div most
  var parts = "<g class=\"ax0\"><rect class=\"dot\" x=\"4\" y=\"4\" width=\"10\" height=\"10\"/>" & text(19, 13, "axlab", "start", "in APL") & "</g>"
  parts.add "<g class=\"ax1\"><circle class=\"dot\" cx=\"79\" cy=\"9\" r=\"5\"/>" & text(89, 13, "axlab", "start", "in nimarray") & "</g>"
  parts.add text(width - right, 13, "lab", "end", "words in the program")
  let bottom = top + pairs.len * pitch - 8
  for n in countup(0, most, 10):
    parts.add text(at(n), top - 16, "lab", "middle", $n)
    parts.add "<line x1=\"" & $at(n) & "\" y1=\"" & $(top - 11) & "\" x2=\"" & $at(n) & "\" y2=\"" & $bottom &
      "\" stroke=\"currentColor\" opacity=\"0.18\"/>"
  for i, p in pairs:
    let y = top + i * pitch
    parts.add text(left - 12, y + 4, "lab", "end", p.name)
    parts.add "<line x1=\"" & $at(p.apl) & "\" y1=\"" & $y & "\" x2=\"" & $at(p.nim) & "\" y2=\"" & $y &
      "\" stroke=\"currentColor\" stroke-width=\"2\" opacity=\"0.45\"/>"
    parts.add "<g class=\"ax0\"><rect class=\"dot\" x=\"" & $(at(p.apl) - 5) & "\" y=\"" & $(y - 5) & "\" width=\"10\" height=\"10\"/></g>"
    parts.add "<g class=\"ax1\"><circle class=\"dot\" cx=\"" & $at(p.nim) & "\" cy=\"" & $y & "\" r=\"4\"/></g>"
  svg(bottom + 6, "The length of each program in APL and in nimarray, in words", parts)

proc rootsChart*(guesses: seq[seq[float]]): string =
  ## Four guesses, turn after turn: a line for each, its number at both ends.
  const left = 46
  const right = 44
  const top = 34
  const high = 210
  var lo, hi = 0.0
  for turn in guesses:
    for x in turn:
      lo = min(lo, x)
      hi = max(hi, x)
  let turns = guesses.len - 1
  proc across(k: int): int = left + (width - left - right) * k div turns
  proc down(x: float): int = top + int((hi - x) / (hi - lo) * float(high) + 0.5)
  var parts = text(4, 12, "lab", "start", "the four guesses, after each turn")
  for k in countup(0, turns, 2):
    parts.add text(across(k), top + high + 20, "lab", "middle", $k)
    parts.add "<line x1=\"" & $across(k) & "\" y1=\"" & $top & "\" x2=\"" & $across(k) & "\" y2=\"" & $(top + high + 6) &
      "\" stroke=\"currentColor\" opacity=\"0.15\"/>"
  parts.add text((left + width - right) div 2, top + high + 35, "lab", "middle", "turn")
  for j in 0 ..< guesses[0].len:
    let class = if j < 2: "ax0" else: "ax1"
    var points = ""
    var dots = ""
    for k, turn in guesses:
      points.add $across(k) & "," & $down(turn[j]) & " "
      dots.add "<circle class=\"dot\" cx=\"" & $across(k) & "\" cy=\"" & $down(turn[j]) & "\" r=\"3\"/>"
    parts.add "<g class=\"" & class & "\"><polyline points=\"" & points.strip &
      "\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"1.5\" opacity=\"0.6\"/>" & dots & "</g>"
  # the ends: the first guesses share a label, the last ones are 2, 3, 5 and 7, too close to
  # write one under the other at their own height
  parts.add text(left - 6, down(1.5) + 4, "lab", "end", "0 to 3")
  for (j, x) in [(0, 7), (1, 5), (3, 3), (2, 2)]:
    let y = down(4.25) - 18 + (case x
      of 7: 0
      of 5: 13
      of 3: 26
      else: 39)
    parts.add "<g class=\"" & (if j < 2: "ax0" else: "ax1") & "\">" & text(width - right + 10, y + 4, "axlab", "start", $x) & "</g>"
  parts.add "<g class=\"ax0\">" & text(across(1) + 8, down(guesses[1][0]) + 4, "axlab", "start", $int(guesses[1][0])) &
    text(across(1) + 8, down(guesses[1][1]) + 8, "axlab", "start", "−" & $int(-guesses[1][1])) & "</g>"
  svg(top + high + 42, "Four guesses at the roots of a polynomial over ten turns: two never move, two jump away and come back", parts)
