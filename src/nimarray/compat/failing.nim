## What happens when an array function is given something it cannot work with: two shapes
## that do not fit, a dtype the function is not defined for, arrays on two backends.
##
## A compatibility module (decision 0006), because the two compilers handle errors differently.
## On Nim 2 (C and JavaScript) `fail` raises `ArrayError`, which a program can catch. On Nimony a
## routine that raises must say so (`{.raises.}`) and so must every routine that calls it, up
## to the one that catches: with the element type and the backend known only when the program
## runs, that would be every function that touches an array. So on Nimony `fail` stops the
## program with the message, as an index out of range does. Every check has a twin that
## answers instead of failing (`promote` for `resultType`), for code that wants to ask first.
## This is decision 0018, proposed: it is a choice for Pietro.

const failuresCanBeCaught* = not defined(nimony)
  ## Whether a test can catch a failure: true on Nim 2, false on Nimony.

when defined(nimony):
  import std/syncio   # Nimony's `quit` lives here

  proc fail*(msg: string) {.noreturn.} =
    quit("nimarray: " & msg)

  template fails*(expression: untyped): bool =
    ## On Nimony a failure cannot be caught, so the expression is not run: the answer is always
    ## true, and the same test on Nim 2 is the one that checks.
    true
else:
  type ArrayError* = object of CatchableError
    ## The one error nimarray raises.

  proc fail*(msg: string) {.noreturn.} =
    raise newException(ArrayError, msg)

  template fails*(expression: untyped): bool =
    ## Whether computing the expression fails with an `ArrayError`.
    var failed = false
    try:
      discard expression
    except ArrayError:
      failed = true
    failed
