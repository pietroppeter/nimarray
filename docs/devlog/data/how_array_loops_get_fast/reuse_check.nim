## Runs the toy of reuse.nim on the cases where writing over an operand would be wrong, and on
## the ones where it is wanted. Each line it prints: the case, how many new buffers were made,
## how many answers were written over an operand, and whether every number is right, the
## operands' included. The post shows what it printed (reuse_check.txt): the same on Nim 2 with
## `--mm:orc` and `--mm:arc`, and on Nimony but for one line (reuse_check_nimony.txt).
import reuse
when defined(nimony): import std/syncio

type Box = object
  inside: Shared

var allRight {.threadvar.}: bool

proc same(a: Shared; x, y: float): bool =
  let items = itemsOf(a)
  items.len == 2 and items[0] == x and items[1] == y

proc report(what: string; right: bool) =
  if not right: allRight = false
  echo what, " | ", made, " | ", reused, " | ", (if right: "right" else: "WRONG")
  made = 0
  reused = 0

proc plusTimes(a, b, c: Shared) =
  report "a + b * c", same(a + b * c, 7, 14)
proc four(a, b, c: Shared) =
  report "a * b + b * c + c", same(a * b + b * c + c, 11, 23)
proc lastUse(a, b, c: Shared) =
  let t = b * c
  let e = t + a
  report "t = b * c; t + a, and t is not used again", same(e, 7, 14)
proc usedAgain(a, b, c: Shared) =
  let t = b * c
  let e = t + a
  report "the same, and t is used again", same(e, 7, 14) and same(t, 6, 12)
proc secondName(a, b, c: Shared) =
  let t = b * c
  let u = t
  let e = t + a
  report "t has a second name", same(e, 7, 14) and same(u, 6, 12)
proc secondNameUsed(a, b, c: Shared) =
  let t = b * c
  let u = t
  let e = u + a
  report "the second name is the operand", same(e, 7, 14) and same(t, 6, 12)
proc underView(a, b, c: Shared) =
  let t = b * c
  let v = view(t)
  let e = t + a
  report "a view reads t", same(e, 7, 14) and same(v, 6, 12)
proc twice(a, b, c: Shared) =
  let t = b * c
  report "t + t", same(t + t, 12, 24)
proc turns(a, b: Shared) =
  var x = a * b
  for turn in 1 .. 3: x = x + a
  report "x = x + a, three times", same(x, 5, 9)
proc inObject(a, b: Shared) =
  let box = Box(inside: a * b)
  let e = box.inside + a
  report "a field of an object", same(e, 3, 5) and same(box.inside, 2, 3)
proc inSeq(a, b: Shared) =
  let xs = @[a * b, a + b]
  var right = true
  for x in xs:
    let e = x + a
    if not same(e, itemsOf(x)[0] + 1.0, itemsOf(x)[1] + 2.0): right = false
  report "the items of a seq", right and same(xs[0], 2, 3) and same(xs[1], 3, 3.5)
proc keep(a: Shared): Shared = a
proc handedBack(a, b, c: Shared) =
  let t = b * c
  let e = keep(t) + a
  report "a procedure hands t back", same(e, 7, 14) and same(t, 6, 12)

proc main() =
  allRight = true
  let a = shared(@[1.0, 2.0])
  let b = shared(@[2.0, 1.5])
  let c = shared(@[3.0, 8.0])
  plusTimes(a, b, c)
  four(a, b, c)
  lastUse(a, b, c)
  usedAgain(a, b, c)
  secondName(a, b, c)
  secondNameUsed(a, b, c)
  underView(a, b, c)
  twice(a, b, c)
  turns(a, b)
  inObject(a, b)
  inSeq(a, b)
  handedBack(a, b, c)
  report "a, b and c at the end", same(a, 1, 2) and same(b, 2, 1.5) and same(c, 3, 8)
  if not allRight: quit("something was overwritten")

main()
