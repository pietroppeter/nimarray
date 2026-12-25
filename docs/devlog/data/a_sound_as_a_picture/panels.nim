## The two figures to press of the post *A sound as a picture*, as HTML: the page calls these
## when it is built, for what is shown before a press, and app.nim after every press.
import std/strutils
import nimarray
import sound, picture, tune

const
  windows* = [128, 512, 2048]
  hop* = 128                  ## samples from one column of a picture to the next: 16 ms
  seconds* = 2.0

type Kept* = enum kAll, kShort, kLong
const
  cutAt* = 450.0              ## hertz: above the long notes, below the short ones

proc soundOf*(climbing: bool): Array {.raises: ArrayError.} =
  if climbing: climb(rate) else: theTune()

proc padded*(s: Array; n: int): Array {.raises: ArrayError.} =
  ## Half a window of silence at both ends, so that a column is centred on its moment.
  concat([zeros(n div 2), s, zeros(n div 2)])

func ms*(n: int): string = $(n * 1000 div rate) & " ms"

func button(label, attrs: string; on = false): string =
  "<button type=\"button\" " & attrs & (if on: " class=\"app-on\"" else: "") & " aria-pressed=\"" & $on & "\">" & label & "</button>"

proc lensPanel*(s: Array; climbing: bool; which: int; playing = false): string {.raises: ArrayError.} =
  ## The sound chosen, seen through the window chosen.
  let size = windows[which]
  let strength = spectrogram(padded(s, size), size, hop)
  let top = if climbing: 4000.0 else: 2000.0
  result = "<div class=\"app-buttons\">" & button("the tune", "data-sound=\"0\"", not climbing) &
    button("a climbing tone", "data-sound=\"1\"", climbing) & "</div>"
  result.add "<p class=\"app-note\">Listen to pieces of:</p><div class=\"app-buttons\">"
  for i, w in windows: result.add button(ms(w), "data-window=\"" & $i & "\"", i == which)
  result.add "</div><div class=\"app-drawing\">" &
    picture(strength, top, seconds, rate, "Spectrogram of " & (if climbing: "a climbing tone" else: "the tune") & ", pieces of " & ms(size)) & "</div>"
  result.add "<p class=\"app-facts\"><span>array <b>(" & $strength.shape[0] & ", " & $strength.shape[1] & ")</b></span> <span>rows <b>" &
    formatFloat(float(rate) / float(size), ffDecimal, 1) & "</b> hertz apart</span></p>"
  result.add "<p class=\"app-note\">" & (
    if climbing: "The tone climbs to 6000 hertz. The picture ends at 4000, and so does what these samples can say: from there it comes back down, and you hear it fall."
    elif which == 0: "Short pieces: each note starts at a sharp moment, but its pitch is a thick smear."
    elif which == 1: "A compromise: eight steps for the short notes, two lines below them for the long ones."
    else: "Long pieces: each pitch is a thin line, but a piece is as long as a short note, so the notes run into each other.") & "</p>"
  result.add "<div class=\"app-buttons\">" & button(if playing: "■ stop" else: "▶ play it", "data-play=\"1\"") & "</div>"

proc kept*(s: Array; what: Kept): Array {.raises: ArrayError.} =
  case what
  of kAll: s
  of kShort: keepPitches(s, cutAt, 1e9, rate)
  of kLong: keepPitches(s, 0.0, cutAt, rate)

proc cutPanel*(s: Array; what: Kept; playing = false): string {.raises: ArrayError.} =
  ## The tune, or what is left of it above or below the line.
  let strength = spectrogram(padded(s, 512), 512, hop)
  result = "<p class=\"app-note\">Press to hear:</p><div class=\"app-buttons\">"
  for k, name in ["everything", "above the line", "below the line"]:
    result.add button((if playing and ord(what) == k: "■ " else: "▶ ") & name, "data-keep=\"" & $k & "\"", ord(what) == k)
  result.add "</div><div class=\"app-drawing\">" &
    picture(strength, 2000, seconds, rate, "Spectrogram of the part of the tune that is kept", cut = cutAt) & "</div>"
  result.add "<p class=\"app-note\">" & (case what
    of kAll: "The whole tune: short notes above the dashed line, long notes below it."
    of kShort: "The long notes are gone, all but their faint copies higher up, and the short ones play on."
    of kLong: "Only the two long notes are left.") & "</p>"
