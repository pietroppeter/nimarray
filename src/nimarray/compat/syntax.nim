## What needs to look at a program's text before its types: the indices between the brackets
## (`_` is not a name a program can use, so it is replaced first).
##
## On Nim 2 it is a macro. On Nimony it is a plugin, a small program in `plugins/` that
## the compiler runs: Nimony at the pin runs a `macro` through one file per macro, so two
## modules compiled at once read each other's answers (the page Nim 2 and Nimony), and a
## plugin has a file per call. The two say the same; `tests/test_operators.nim` runs both.
when defined(nimony):
  template ix*(i: untyped): untyped {.plugin: "plugins/index".}
    ## One index between the brackets, as a value: `_` becomes `wholeAxis`, `a .. _` becomes
    ## `startingAt(a)`, `_ .. b` becomes `upTo(b)`, a bar becomes `stepped`, `a ..< b` becomes
    ## `a .. before(b)`, the rest goes to `toIndex`.

  template placed*(a: untyped; i: untyped): untyped {.plugin: "plugins/placed".}
    ## The array on the left of a write, `a` in `a[i] = x`. When it is written with brackets
    ## itself, `index` becomes `place`, which refuses what an array picked.

else:
  import std/macros
  import leftside

  macro ix*(i: untyped): untyped =
    ## One index between the brackets, turned into a value before its type is looked at: `_`
    ## becomes `wholeAxis`, `a .. _` becomes `startingAt(a)`, `_ .. b` becomes `upTo(b)`, a bar
    ## becomes `stepped`, `a ..< b` becomes `a .. before(b)`, and everything else goes to `toIndex`. It is a macro because a lone `_` is not a name a
    ## program can use: it has to be replaced before the compiler looks it up (Arraymancer's
    ## way). The brackets call it on each index; `index` takes the values.
    ##
    ## ```nim
    ## let a = reshape(arange(12), @[3, 4])
    ## echo index(a, [ix(_), ix(^1)]), " ", index(a, [ix(0 .. 2 | 2), ix(0)])
    ## ```
    ## ```text
    ## [3, 7, 11] [0, 8]
    ## ```
    proc isOpen(n: NimNode): bool =
      result = n.kind == nnkIdent and n.eqIdent("_")
    proc range(op, first, last: NimNode): NimNode =
      # `a .. b` as it is; `a ..< b` as `a .. before(b)`; an end written `_` by its own name
      let leavesOut = op.eqIdent("..<")
      if isOpen(first) and isOpen(last) and not leavesOut: result = ident"wholeAxis"
      elif isOpen(last) and not leavesOut: result = newCall(ident"startingAt", first)
      else:
        # `a ..< _` stays an error: there is no item to leave out (`before(wholeAxis)`)
        var stop = (if isOpen(last): ident"wholeAxis" else: last)
        if leavesOut: stop = newCall(ident"before", stop)
        if isOpen(first): result = newCall(ident"upTo", stop)
        else: result = newCall(ident"toIndex", newTree(nnkInfix, ident"..", first, stop))
    proc isRange(n: NimNode): bool =
      result = n.kind == nnkInfix and (n[0].eqIdent("..") or n[0].eqIdent("..<"))
    proc convert(n: NimNode): NimNode =
      if n.kind == nnkIdent and n.eqIdent("_"):
        result = ident"wholeAxis"
      elif n.kind == nnkInfix and n[0].eqIdent("|"):
        # `_ | 2`, or a range in parentheses and a step
        result = newCall(ident"stepped", convert(n[1]), n[2])
      elif isRange(n) and n[2].kind == nnkInfix and n[2][0].eqIdent("|"):
        # `0 .. 5 | 2` is read by Nim as `0 .. (5 | 2)`: the bar binds first
        result = newCall(ident"stepped", range(n[0], n[1], n[2][1]), n[2][2])
      elif isRange(n):
        result = range(n[0], n[1], n[2])
      elif n.kind == nnkPar and n.len == 1:
        result = convert(n[0])
      else:
        result = newCall(ident"toIndex", n)
    result = convert(i)

  macro placed*(a: typed; i: untyped): untyped =
    ## The array on the left of a write: `a` in `a[i] = x`. It is `a` as written, unless `a` is
    ## itself read with brackets, as in `rows[0][mask] = x`: those are then read with
    ## `placeToWrite`, which refuses what an array picked, a copy where the write would be
    ## lost. `i`, the first index, is not used: Nimony expands a template when it is declared,
    ## unless one of its arguments is still unknown.
    ##
    ## ```nim
    ## let a = zeros(@[2, 3], dtInt64)
    ## placed(a[1], 0).write(asarray(5))
    ## echo a, " ", refuses(placed(a[a > 1], 0).write(asarray(7)))
    ## ```
    ## ```text
    ## [[0, 0, 0], [5, 5, 5]] true
    ## ```
    result = placedTree(a)
