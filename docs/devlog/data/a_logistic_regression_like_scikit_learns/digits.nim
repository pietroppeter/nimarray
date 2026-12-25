## Reads the handwritten digits of digits.txt as two arrays: the pictures, a row of 64 pixels from 0 to 1 each, and their classes.
import std/strutils
import nimarray

proc digits*(text: string): tuple[X, y: Array] =
  ## A line is a digit, a space, and 64 pixels from 0 to 16, one letter each: 0 to 9, a to g.
  var pixels, classes: seq[int]
  for line in text.strip.splitLines:
    classes.add ord(line[0]) - ord('0')
    for letter in line[2 .. ^1]:
      pixels.add if letter in '0' .. '9': ord(letter) - ord('0') else: ord(letter) - ord('a') + 10
  (reshape(asarray(pixels), @[classes.len, 64]) / 16, asarray(classes))
