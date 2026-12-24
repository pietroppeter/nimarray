## What each figure to press shows, as HTML text, for a given state: the picture and its
## sheets, the array with a choice for each axis, the sound and its parts. The page calls
## these once when it is built, for the figure as it is before anything is pressed, and
## app.nim calls them again after every press.
import std/strutils
import nd, draw, scenes, slicer

proc esc(s: string): string =
  for c in s:
    case c
    of '&': result.add "&amp;"
    of '<': result.add "&lt;"
    of '>': result.add "&gt;"
    else: result.add c

proc button(label, attrs: string; on = false; class = ""): string =
  "<button type=\"button\" " & attrs & " class=\"" & class & (if on: " app-on" else: "") &
    "\" aria-pressed=\"" & (if on: "true" else: "false") & "\">" & esc(label) & "</button>"

proc facts(a, whole: Toy): string =
  ## The shape, the strides and the start of a part, and whether it is a view.
  result = "<p class=\"app-facts\"><span>shape <b>" & shapeText(a.shape) & "</b></span> <span>strides <b>" &
    shapeText(a.strides) & "</b></span> <span>starts at <b>" & $a.offset & "</b></span> "
  if a.sharesMemory(whole): result.add "<span class=\"app-view\">a view: nothing was copied</span></p>"
  else: result.add "<span class=\"app-copy\">a new array</span></p>"

# ------------------------------------------------------------------------------ the picture
type Sheet* = enum shColour, shRed, shGreen, shBlue, shGrey

const sheetNames = ["colour", "red", "green", "blue", "grey"]

proc sheetCode(sheet: Sheet): string =
  case sheet
  of shColour: "picture  # shape (10, 12, 3)"
  of shRed: "picture[:, :, 0]  # shape (10, 12)"
  of shGreen: "picture[:, :, 1]  # shape (10, 12)"
  of shBlue: "picture[:, :, 2]  # shape (10, 12)"
  of shGrey: "picture.sum(axis=2) // 3"

proc sheetNote(sheet: Sheet): string =
  case sheet
  of shColour: "All three numbers of each pixel, mixed as a screen mixes them."
  of shRed: "Only the first number of each pixel: how much red. The ladybird's back is bright here, the leaf is dark."
  of shGreen: "Only the second number: how much green. Now the leaf is bright and the ladybird is a dark hole."
  of shBlue: "Only the third number: how much blue. There is little blue anywhere, except in the drop of dew."
  of shGrey: "The mean of the three numbers of each pixel: the axis of the colours is folded away, and the ladybird's back sinks into the leaf."

proc sheetPicture*(sheet: Sheet; sel = -1; tap = true): Picture =
  let whole = picture()
  let axes = pictureAxes()
  case sheet
  of shColour: Picture(a: whole, axes: axes, look: lkColour, tint: -1, sel: sel, tap: tap)
  of shGrey: Picture(a: grey(whole), axes: axes[0 .. 1], look: lkGrey, tint: -1, sel: sel, tap: tap)
  else: Picture(a: whole.pick(2, ord(sheet) - 1), axes: axes[0 .. 1], look: lkGrey, tint: ord(sheet) - 1, sel: sel, tap: tap)

proc picturePanel*(sheet: Sheet; sel: int): string =
  result = "<p class=\"app-note\">Show:</p><div class=\"app-buttons\">"
  for s in Sheet: result.add button(sheetNames[ord(s)], "data-sheet=\"" & $ord(s) & "\"", s == sheet)
  result.add "</div><pre class=\"app-code\"><code>" & esc(sheetCode(sheet)) & "</code></pre>"
  result.add "<p class=\"app-note\">" & sheetNote(sheet) & "</p>"
  result.add "<div class=\"app-drawing\">" & drawNd(sheetPicture(sheet, sel)) & "</div>"
  if sel < 0:
    result.add "<p class=\"app-where\">Tap a tile to read the numbers of that pixel.</p>"
  else:
    let whole = picture()
    let row = sel div pictureCols
    let col = sel mod pictureCols
    let pixel = whole.pick(0, row).pick(0, col)
    result.add "<p class=\"app-where\"><code>picture[" & $row & ", " & $col & "]</code>, row " & $row & " and column " & $col &
      ", is three numbers: <code>" & shapeText(pixel.values).replace("(", "[").replace(")", "]") & "</code>. Their mean, the grey, is " & $grey(whole).at(@[row, col]) & ".</p>"
    result.add "<div class=\"app-drawing\">" & drawPixel(pixel.values) & "</div>"

# ---------------------------------------------------------------- an array, a choice an axis
proc slicerPanel*(s: Scene; choice: seq[int]; playing = false): string =
  let p = s.picture(choice)
  result = "<pre class=\"app-code\"><code>part = " & esc(s.codeText(choice)) & "</code></pre><div class=\"app-axes\">"
  for axis in 0 ..< choice.len:
    let kept = choice[axis] == all
    result.add "<div class=\"app-axis app-buttons\" data-axis=\"" & $axis & "\"><span class=\"app-axis-name\">" & s.axes[axis].name &
      "<small>axis " & $axis & "</small></span>" &
      button("all", "data-do=\"all\"", kept) &
      button("−", "data-do=\"less\" aria-label=\"the step before\"", false, "app-step") &
      "<span class=\"app-value\">" & (if kept: "all " & $s.a.shape[axis] else: esc(stepName(s.axes[axis], choice[axis]))) & "</span>" &
      button("+", "data-do=\"more\" aria-label=\"the next step\"", false, "app-step") & "</div>"
  result.add "</div><p class=\"app-note\">" & s.words(choice) & "</p>" & facts(p.a, s.a)
  result.add "<div class=\"app-drawing\">" & (if p.look == lkColour and p.a.shape.len == 1: drawPixel(p.a.values) else: drawNd(p)) & "</div>"
  if s.colour:
    result.add "<div class=\"app-buttons\">" & button((if playing: "stop" else: "play the frames"), "data-do=\"play\"", playing) & "</div>"

# -------------------------------------------------------------------------------- the sound
type Take* = enum tkBoth, tkLeft, tkRight, tkSkip, tkBack

proc takeCode*(take: Take): string =
  case take
  of tkBoth: "sound"
  of tkLeft: "sound[:, 0]"
  of tkRight: "sound[:, 1]"
  of tkSkip: "sound[::2]"
  of tkBack: "sound[::-1]"

proc takeOf*(sound: Toy; take: Take): Toy =
  ## The part of the sound a button plays: every one is a view.
  case take
  of tkBoth: sound
  of tkLeft: sound.pick(1, 0)
  of tkRight: sound.pick(1, 1)
  of tkSkip: sound.slice(0, step = 2)
  of tkBack: sound.slice(0, step = -1)

proc takeNote(take: Take): string =
  case take
  of tkBoth: "The whole array: both channels, the left one in the left loudspeaker or ear, the right one in the right."
  of tkLeft: "One step along the axis of the channels: the left one alone. One axis is left, so it plays the same in both ears."
  of tkRight: "The other step along the axis of the channels: the two long notes alone."
  of tkSkip: "Every other sample. Half as many numbers, played at the same pace: the tune takes one second and sounds an octave higher."
  of tkBack: "The samples from the last to the first: each note now swells and stops."

proc soundPanel*(sound: Toy; take: Take; played = false): string =
  let part = sound.takeOf(take)
  result = "<p class=\"app-note\">Press to hear:</p><div class=\"app-buttons\">"
  for t in Take: result.add button(takeCode(t), "data-take=\"" & $ord(t) & "\"", played and t == take)
  result.add "</div>" & facts(part, sound) & "<p class=\"app-note\">" & takeNote(take) & "</p>"
  let names = case take
    of tkLeft: @["the left channel alone"]
    of tkRight: @["the right channel alone"]
    else: @["channel 0: left", "channel 1: right"]
  let shown = if part.shape.len == 1: Toy(buffer: part.buffer, shape: @[part.shape[0], 1],
                                         strides: @[part.strides[0], 0], offset: part.offset) else: part
  result.add "<div class=\"app-drawing\">" & drawWave(shown, names, 0, 64) & "</div>"
