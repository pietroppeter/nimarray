## Included by toy_plain.nim, toy_shared.nim and toy_handed.nim: the same expressions on each of the
## three toy vectors. Prints, for each, how many vectors it made and its answer.
import std/syncio

proc keep(x: Vec): Vec = x      # a call whose answer somebody else holds
proc both(x, y: Vec): string = $x.items[0] & " and " & $y.items[0]

proc show(text: string; before: int; v: Vec) =
  echo text, " | ", made - before, " | ", v.items[0]

proc run() =
  let a = vec(@[2.0, 2.0])
  let b = vec(@[3.0, 3.0])
  let c = vec(@[5.0, 5.0])
  let d = vec(@[7.0, 7.0])
  template count(text: string; e: untyped) =
    block:
      let before = made
      let v: Vec = e            # with its type: after a plugin has run, Nimony wants it here
      show(text, before, v)
  count "b * c + a", b * c + a
  count "a + b * c", a + b * c
  count "a * b + c - d", a * b + c - d
  count "a - (b * c + d)", a - (b * c + d)
  count "(a + b) * (c + d)", (a + b) * (c + d)
  count "keep(a) + b * c", keep(a) + b * c
  block:
    let before = made
    let t = b * c
    let v = t + a               # the last use of t
    show("let t = b * c; t + a", before, v)
  block:
    let t = b * c
    echo "both(t, t + a) | | ", both(t, t + a)
  echo "a, b, c, d | | ", a.items[0], " ", b.items[0], " ", c.items[0], " ", d.items[0]

run()
