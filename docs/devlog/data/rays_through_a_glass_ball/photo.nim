## A traced picture as an SVG of its own that holds the JPEG file, so that the page needs no other file.
import std/[base64, os]

proc photo*(file, label: string; wide, high: int): string =
  ## `label` says what the picture shows to someone who cannot see it.
  "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & $wide & " " & $high & "\" width=\"" & $wide & "\" role=\"img\" aria-label=\"" & label &
    "\"><image width=\"" & $wide & "\" height=\"" & $high & "\" href=\"data:image/jpeg;base64," &
    encode(readFile(currentSourcePath().parentDir / file)) & "\"/></svg>"
