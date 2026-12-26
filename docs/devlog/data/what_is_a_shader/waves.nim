## The pictures of the post *What is a shader?*, written with narry: every formula takes the place of a pixel and gives a number
## from -1 to 1. Here `x` is a row and `y` a column, so one call makes the whole picture. The same file runs on Nim, with
## `nim js` in the page, and on Nimony.
from std/math import cos, sin, PI
import narry

proc across*(rows, columns: int): Array {.raises: ArrayError.} =
  ## How far right the middle of every column is, in half heights of the picture: shape (columns).
  (2.0 * (arange(columns) + 0.5) - float(columns)) / float(rows)

proc up*(rows, columns: int): Array {.raises: ArrayError.} =
  ## How far up the middle of every row is, 1 at the top edge and -1 at the bottom: shape (rows, 1).
  expandDims((float(rows) - 2.0 * (arange(rows) + 0.5)) / float(rows), 1)

proc waves*(x, y: Array; time: float; many: int): Array {.raises: ArrayError.} =
  ## The mean of `many` waves of the same length, each running in a direction of its own.
  var total = 0.0 * (x + y)
  for k in 0 ..< many:
    let angle = PI * float(k) / float(many)
    total = total + cos(x * cos(angle) + y * sin(angle) + time)
  total / float(many)
