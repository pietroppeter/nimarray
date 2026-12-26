## nim 2: prints false false
## nimony: prints true false
when defined(nimony): import std/syncio
proc inside(s: var string): bool =
  when defined(nimony): (let first = cast[uint](readRawData(s)))
  else: (let first = cast[uint](addr s[0]))
  let variable = cast[uint](addr s)
  result = first >= variable and first < variable + uint(sizeof(s))
var short = "block"
var long = "a text that does not fit in the variable"
echo inside(short), " ", inside(long)
