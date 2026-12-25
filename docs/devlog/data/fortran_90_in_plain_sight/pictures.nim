## The picture of the post, as SVG text: slices of the Ising cube. No colour is named: it uses the
## classes of the drawings of an array (`.arr` and `.ax0`, in docs/theme.nim).
import std/strutils
import nimarray

const width = 340

type Slice* = object
  ## One layer of the cube at some turn, with what is written under it.
  title*, note*: string
  up*: seq[bool]
  side*: int

proc text(x, y: int; class, anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & $x & "\" y=\"" & $y & "\" text-anchor=\"" & anchor & "\">" &
    s.multiReplace(("&", "&amp;"), ("<", "&lt;")) & "</text>"

proc svg(height: int; label, parts: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $width & " " & $height & "\" width=\"" & $width &
    "\" height=\"" & $height & "\" role=\"img\" aria-label=\"" & label & "\">" & parts & "</svg>"

proc sliceOf*(cube: Array; title, note: string): Slice =
  Slice(title: title, note: note, up: toBools(cube[0, _, _]), side: cube.shape[1])

proc slicesPicture*(rows: seq[(string, seq[Slice])]): string =
  ## Rows of three slices, each row under its own line; a dark tile is a spin that points up.
  const across = 104
  const gap = 14
  const rowHeight = 164
  const top = 24
  var parts = "<g class=\"ax0\"><rect class=\"dot\" x=\"0\" y=\"2\" width=\"10\" height=\"10\"/></g>" & text(16, 11, "lab", "start", "up") &
    "<rect x=\"42\" y=\"2\" width=\"10\" height=\"10\" fill=\"none\" stroke=\"currentColor\" opacity=\"0.5\"/>" & text(58, 11, "lab", "start", "down")
  for r, (line, slices) in rows:
    let y = top + r * rowHeight
    parts.add "<g class=\"ax0\">" & text(0, y + 14, "axlab", "start", line) & "</g>"
    for k, s in slices:
      let x = k * (across + gap)
      let tile = across / s.side
      # tiles that touch in a row are one rectangle, so the picture stays small
      var path = ""
      for i in 0 ..< s.side:
        var j = 0
        while j < s.side:
          if s.up[i * s.side + j]:
            var last = j
            while last + 1 < s.side and s.up[i * s.side + last + 1]: inc last
            path.add "M" & formatFloat(x.float + j.float * tile, ffDecimal, 1) & " " &
              formatFloat(y.float + 24 + i.float * tile, ffDecimal, 1) & "h" & formatFloat((last - j + 1).float * tile, ffDecimal, 1) &
              "v" & formatFloat(tile, ffDecimal, 1) & "H" & formatFloat(x.float + j.float * tile, ffDecimal, 1) & "z"
            j = last
          inc j
      parts.add "<g class=\"ax0\"><path class=\"dot\" shape-rendering=\"crispEdges\" d=\"" & path & "\"/></g>"
      parts.add "<rect x=\"" & $x & "\" y=\"" & $(y + 24) & "\" width=\"" & $across & "\" height=\"" & $across &
        "\" fill=\"none\" stroke=\"currentColor\" opacity=\"0.35\"/>"
      parts.add text(x + across div 2, y + 24 + across + 14, "lab", "middle", s.title)
      parts.add text(x + across div 2, y + 24 + across + 28, "lab", "middle", s.note)
  svg(top + rows.len * rowHeight - 2, "Layers of the Ising cube, after some turns of two programs", parts)
