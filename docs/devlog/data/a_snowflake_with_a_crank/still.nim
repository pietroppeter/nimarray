## The screen as SVG, for the page before its script runs and for the pictures of the post: a dash for each run of white pixels.
import nimarray
import crystal, screen

proc still*(f: Flake; air = false): string {.raises: ArrayError.} =
  var frame: array[rowBytes * screenHeight, uint8]
  frame.paint(f, air)
  var path = ""
  for y in 0 ..< screenHeight:
    var x = 0
    while x < screenWidth:
      let first = x
      while x < screenWidth and (frame[y * rowBytes + x shr 3] and (0x80'u8 shr (x and 7))) != 0: inc x
      if x > first: path.add "M" & $first & " " & $y & "h" & $(x - first) & "v1h-" & $(x - first) & "z"
      inc x
  result = "<svg viewBox=\"0 0 280 240\" role=\"img\" aria-label=\"A snow crystal in black and white pixels\" shape-rendering=\"crispEdges\">" &
    "<rect width=\"280\" height=\"240\" fill=\"var(--photo-dark)\"/><path fill=\"var(--photo-light)\" d=\"" & path & "\"/></svg>"

proc grownTo*(name: string; steps: int): Flake {.raises: ArrayError.} =
  result = seedIn(weatherOf(name), 60)
  while not result.done and result.steps < steps: result.grow()
