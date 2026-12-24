## The first try-out of the brackets' macro, before anything was in the library: one macro
## `ix` that turns `_` into a value and a bar into a step, and one template per number of
## indices. macro_tryout_use.nim uses it; both ran on Nim 2, on Nimony and on JavaScript.
## The helper `conv` is declared inside the macro: on Nimony a macro's body is compiled alone
## and does not see the procedures of its module. The library took the idea and, on Nimony,
## a plugin instead of the macro (nimony_macro.txt says why).
import std/macros
type
  Arr* = object
    n*: int
  Ix* = object
    kind*, a*, b*, step*: int
const wholeAxis* = Ix(kind: 9, a: 0, b: 0, step: 1)
proc toIx*(i: int): Ix = Ix(kind: 0, a: i, b: 0, step: 1)
proc toIx*(s: HSlice[int, int]): Ix = Ix(kind: 1, a: s.a, b: s.b, step: 1)
proc toIx*(s: HSlice[int, BackwardsIndex]): Ix = Ix(kind: 2, a: s.a, b: int(s.b), step: 1)
proc toIx*(i: Ix): Ix = i
proc stepped*(i: Ix; s: int): Ix =
  result = i
  result.step = s
proc pick*(a: Arr; ix: openArray[Ix]): string =
  result = ""
  for i in ix: result.add $i.kind & ":" & $i.a & ".." & $i.b & "|" & $i.step & " "
proc put*(a: var Arr; ix: openArray[Ix]; v: int) =
  a.n = v + ix.len

macro ix*(i: untyped): untyped =
  proc conv(n: NimNode): NimNode =
    if n.kind == nnkIdent and n.eqIdent("_"): result = ident"wholeAxis"
    elif n.kind == nnkInfix and n[0].eqIdent("|"):
      result = newCall(ident"stepped", conv(n[1]), n[2])
    elif n.kind == nnkInfix and n[0].eqIdent("..") and n[2].kind == nnkInfix and n[2][0].eqIdent("|"):
      result = newCall(ident"stepped", newCall(ident"toIx", newTree(nnkInfix, n[0], n[1], n[2][1])), n[2][2])
    else: result = newCall(ident"toIx", n)
  result = conv(i)
template `[]`*(a: Arr; i: untyped): untyped = pick(a, [ix(i)])
template `[]`*(a: Arr; i, j: untyped): untyped = pick(a, [ix(i), ix(j)])
template `[]=`*(a: var Arr; i, j, v: untyped) = put(a, [ix(i), ix(j)], v)
