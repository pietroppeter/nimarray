## The picture of the post, as SVG text: which way each point of a square skin moves, for a few of its eigenvectors. No colour is named but the tokens.
import std/strutils

proc at(x: float): string = formatFloat(x, ffDecimal, 1)

proc word(x, y: float; text: string; anchor = "start"; size = 11): string =
  "<text class=\"lab\" x=\"" & at(x) & "\" y=\"" & at(y) & "\" text-anchor=\"" & anchor & "\" font-size=\"" & $size & "\">" & text & "</text>"

proc skinPicture*(panels: seq[tuple[label: string; up: seq[bool]]]; side: int): string =
  ## Four small squares, two beside two. In each, a tile is full where the skin moves up when the others move down.
  ## The line between full and empty is where it does not move: where the sand would lie.
  const (panel, gap, left, top) = (150.0, 20.0, 10.0, 8.0)
  let tile = panel / float(side)
  var parts = ""
  for k, p in panels:
    let (x0, y0) = (left + float(k mod 2) * (panel + gap), top + float(k div 2) * (panel + 34.0))
    parts.add "<rect x=\"" & at(x0) & "\" y=\"" & at(y0) & "\" width=\"" & at(panel) & "\" height=\"" & at(panel) &
      "\" fill=\"none\" stroke=\"currentColor\" opacity=\"0.6\"/>"
    for i, isUp in p.up:
      if not isUp: continue
      parts.add "<rect x=\"" & at(x0 + float(i mod side) * tile) & "\" y=\"" & at(y0 + float(i div side) * tile) &
        "\" width=\"" & at(tile + 0.3) & "\" height=\"" & at(tile + 0.3) & "\" fill=\"var(--secondary)\"/>"
    parts.add word(x0, y0 + panel + 15, p.label)
  let height = top + 2 * (panel + 34.0) + 22
  parts.add "<rect x=\"" & at(left) & "\" y=\"" & at(height - 20) & "\" width=\"10\" height=\"10\" fill=\"var(--secondary)\"/>" &
    word(left + 16, height - 11, "moves up while the rest moves down")
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 " & at(height) & "\" width=\"340\" height=\"" & at(height) &
    "\" role=\"img\" aria-label=\"Four ways a square skin can vibrate, each cut by still lines into parts that move in turn\">" & parts & "</svg>"
