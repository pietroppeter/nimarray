## Reads the two months of milan.txt: the numbers as the file has them, and which ones the
## archive marks as doubtful. For the post *A number that is not there*.
import std/[strutils, os]

const
  text = staticRead(currentSourcePath().parentDir / "milan.txt")
  first = 21        ## where the first day starts in a line
  each = 8          ## characters for a day: five of the number, three flags

proc month(number, what: string): string =
  for line in text.splitLines:
    if line.startsWith("ITE001005541788" & number & what): return line
  doAssert false, "no " & what & " in month " & number

proc numbers*(what: string): seq[seq[int]] =
  ## November and December, 31 numbers each: `what` is TMAX or TMIN.
  for m in ["11", "12"]:
    let line = month(m, what)
    var row: seq[int]
    for d in 0 ..< 31: row.add parseInt(line[first + each * d ..< first + each * d + 5].strip)
    result.add row

proc doubts*(what: string): seq[seq[bool]] =
  ## True where the number failed a check of the archive.
  for m in ["11", "12"]:
    let line = month(m, what).alignLeft(first + each * 31)
    var row: seq[bool]
    for d in 0 ..< 31: row.add line[first + each * d + 6] != ' '
    result.add row
