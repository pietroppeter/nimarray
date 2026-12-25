## Draws a crystal of flake.nim as SVG: a hexagon for each cell of ice, paler where it holds more water.
import std/[strutils, math]
import nimarray
import flake

const
  size = 340.0
  shades* = 6
  across = size / (2.0 * radius + 1.0)      ## the width of a cell
  half = across * 0.52                      ## a little over half, so that no gap shows

func d1(x: float): string = formatFloat(x, ffDecimal, 1)
func d2(x: float): string = formatFloat(x, ffDecimal, 2)

const hexagon = block:
  ## The way around one cell from its top corner, each move from the one before.
  let (w, h) = (half, half / sqrt(3.0))
  "l" & d2(w) & " " & d2(h) & "v" & d2(2 * h) & "l" & d2(-w) & " " & d2(h) & "l" & d2(-w) & " " & d2(-h) &
    "v" & d2(-2 * h) & "z"

proc ice*(f: Flake): string {.raises: ArrayError.} =
  ## The crystal: one path for each shade. Masks and arithmetic say which cells, where, and how pale.
  let cells = nonzero(f.water >= 1.0)
  let (row, col) = (cells[0] - radius, cells[1] - radius)
  let x = toFloats((col + row / 2) * across + size / 2)
  let y = toFloats(row * (across * sqrt(3.0) / 2) + size / 2 - 2 * half / sqrt(3.0))
  let water = f.water[f.water >= 1.0]
  let shade = toInts(astype(minimum((water - 1) * 7, float(shades - 1)), dtInt64))
  var paths: array[shades, string]
  for i in 0 ..< x.len: paths[shade[i]].add "M" & d1(x[i]) & " " & d1(y[i]) & hexagon
  for s, path in paths:
    if path.len > 0: result.add "<path class=\"ice" & $s & "\" d=\"" & path & "\"/>"

proc cutout*(f: Flake): string {.raises: ArrayError.} =
  ## The crystal in one colour and few letters, a dot for each cell of ice: the mask of a falling one.
  let cells = nonzero(f.water >= 1.0)
  let (row, col) = (cells[0] - f.edge, cells[1] - f.edge)
  let step = 100.0 / float(2 * f.edge + 1)
  let x = toFloats((col + row / 2) * step + 50)
  let y = toFloats(row * (step * sqrt(3.0) / 2) + 50)
  result = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><path stroke='#000' stroke-linecap='round' stroke-width='" &
    d2(step * 1.25) & "' d='"
  for i in 0 ..< x.len: result.add "M" & d1(x[i]) & " " & d1(y[i]) & "h0"
  result.add "'/></svg>"

func sky*(inside, title: string): string =
  ## The night around a crystal.
  "<svg class=\"flake\" viewBox=\"0 0 340 340\" role=\"img\" aria-label=\"" & title & "\">" &
    "<rect class=\"sky\" width=\"340\" height=\"340\"/><g data-part=\"ice\">" & inside & "</g></svg>"
