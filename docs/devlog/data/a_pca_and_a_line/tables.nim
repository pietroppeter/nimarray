## Reads the two tables of the post, wine.txt and diabetes.txt: a comment, then a row on each line.
import std/strutils

proc readTable*(text: string): tuple[rows, columns: int; numbers: seq[float]] =
  ## The numbers, row after row.
  for line in text.splitLines:
    if line.len == 0 or line[0] == '#': continue
    let words = line.splitWhitespace
    inc result.rows
    result.columns = words.len
    for w in words: result.numbers.add parseFloat(w)
