## Draws the small product of toy.nim: x on the left, y above, z where they cross, and in the free corner what the cache
## holds. SVG text in the classes of the drawings of an array (docs/theme.nim), with no colour named here.
import toy
import ../are_smaller_strides_faster/cache

const
  cell = 16
  far = 178            # where y and z begin from the left, x and z from the top
  near = 16

func num(x: int): string = $x
func rect(class: string; x, y, w, h: int): string =
  "<rect class=\"" & class & "\" x=\"" & num(x) & "\" y=\"" & num(y) & "\" width=\"" & num(w) & "\" height=\"" & num(h) & "\"/>"
func frame(x, y, w, h: int): string =
  "<rect fill=\"none\" stroke=\"var(--arr-muted)\" x=\"" & num(x) & "\" y=\"" & num(y) & "\" width=\"" & num(w) & "\" height=\"" & num(h) & "\"/>"
func text(class: string; x, y: int; anchor, s: string): string =
  "<text class=\"" & class & "\" x=\"" & num(x) & "\" y=\"" & num(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc board*(m: Machine): string =
  var now: Moment
  if m.at > 0 and m.at < m.moments.len: now = m.moments[m.at - 1]
  proc shade(item: int): string =
    if item in now.held: "m4"
    elif item in now.asked: "m1"
    elif m.cache.holds(item): "m0"
    else: "paper"
  proc tableAt(t: Table; left, top: int): string =
    for r in 0 ..< side:
      for c in 0 ..< side:
        result.add "<g class=\"tile\">" & rect(shade(place(t, r, c)), left + c * cell, top + r * cell, cell, cell) & "</g>"
    for r in 0 ..< side:         # where a line of memory ends
      result.add frame(left, top + r * cell, side * cell div 2, cell)
      result.add frame(left + side * cell div 2, top + r * cell, side * cell div 2, cell)
  result = "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 320 340\" width=\"340\" role=\"img\" " &
    "aria-label=\"Two tables of eight by eight, x on the left and y above, their product z where they cross, and the lines that are in the cache\">"
  result.add text("lab", far + 64, near - 6, "middle", "y") & tableAt(tY, far, near)
  result.add text("lab", near + 64, far - 5, "middle", "x") & tableAt(tX, near, far)
  result.add text("lab", far + 64, far - 5, "middle", "z = x ∙ y") & tableAt(tZ, far, far)
  # the cache: a small copy of each line it holds
  result.add text("lab", near, near + 2, "start", "in the cache")
  var k = 0
  for start in countup(0, 3 * side * side - 1, line):
    if m.cache.holds(start) and k < room:
      let (left, top) = (near + (k mod 2) * 68, near + 12 + (k div 2) * 22)
      for i in 0 ..< line:
        result.add "<g class=\"tile\">" & rect(shade(start + i), left + i * 11, top, 11, 14) & "</g>"
      result.add text("lab", left + 48, top + 11, "start", $"xyz"[start div (side * side)])
      inc k
  for (i, class, says) in [(0, "m1", "read or written now"), (1, "m0", "in the cache"), (2, "m4", "in the registers")]:
    let x = [near, near + 122, near + 206][i]
    result.add rect(class, x, 320, 10, 10) & text("lab", x + 14, 329, "start", says)
  result.add "</svg>"
