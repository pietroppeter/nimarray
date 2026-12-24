## What happens when an array function is given something it cannot work with: two shapes
## that do not fit, a dtype the function is not defined for, arrays on two backends.
##
## A failure raises `ArrayError`, with a message, on Nim 2 (C and JavaScript) and on Nimony:
## what a Python user expects (decision 0019). A compatibility module (decision 0006), because
## the two compilers do it differently. On Nim 2 any procedure may raise. On Nimony a
## procedure that raises says so, and so does every procedure that calls it, up to the one
## that catches: in the library that is the pragma `canFail` (`compat/canfail.nim`), and in a
## program it is `{.raises: ArrayError.}` or a `try`.
##
## A program that does not want that builds with `-d:nimarrayStop`: a failure then stops the
## program with its message, as an index out of range does, and nothing has to be marked.
## Every check also has a twin that answers instead of failing (`promote` for `resultType`).

const failuresCanBeCaught* = not defined(nimarrayStop)
  ## Whether a program can catch a failure of nimarray: true, unless it was built with
  ## `-d:nimarrayStop`, where a failure stops the program.

when defined(nimony):
  import std/syncio   # Nimony's `quit` lives here

  type ArrayError* = ref object of Exception
    ## The one error nimarray raises. Its message (`msg`) says what did not fit.
else:
  type ArrayError* = object of CatchableError
    ## The one error nimarray raises. Its message (`msg`) says what did not fit.

include canfail

when defined(nimarrayStop):
  proc fail*(msg: string) {.noreturn.} =
    ## Fails with a message: stops the program (`-d:nimarrayStop`).
    quit("nimarray: " & msg)

  template fails*(expression: untyped): bool =
    ## With `-d:nimarrayStop` a failure cannot be caught, so the expression is not run: the
    ## answer is always true, and the same test without the switch is the one that checks.
    true

  template refuses*(statement: untyped): bool =
    ## `fails`, for a statement. With `-d:nimarrayStop` it is not run: the answer is true.
    true
else:
  when defined(nimony):
    proc fail*(msg: string) {.noreturn, canFail.} =
      ## Fails with a message: raises `ArrayError`.
      raise ArrayError(msg: msg)
  else:
    proc fail*(msg: string) {.noreturn.} =
      ## Fails with a message: raises `ArrayError`, or stops the program with
      ## `-d:nimarrayStop`. Every failure of the library goes through here.
      ##
      ## ```nim
      ## try:
      ##   fail("two shapes that do not fit")
      ## except ArrayError as e:
      ##   echo e.msg
      ## ```
      ## ```text
      ## two shapes that do not fit
      ## ```
      raise newException(ArrayError, msg)

  template fails*(expression: untyped): bool =
    ## Whether computing the expression fails with an `ArrayError`. For tests. With
    ## `-d:nimarrayStop` it does not run the expression and answers true.
    ##
    ## ```nim
    ## echo fails(resultType(dtUint64, dtInt8))
    ## echo fails(resultType(dtUint8, dtInt8))
    ## ```
    ## ```text
    ## true
    ## false
    ## ```
    var failed = false
    try:
      discard expression
    except ArrayError:
      failed = true
    failed

  template refuses*(statement: untyped): bool =
    ## Whether running the statement fails with an `ArrayError`: `fails`, for something that
    ## has no value, such as a write. For tests. With `-d:nimarrayStop` it does not run the
    ## statement and answers true.
    ##
    ## ```nim
    ## var a = asarray(@[1, 2, 3])
    ## a.writeable = false
    ## echo refuses(setItem(a, @[0], scalar(9)))
    ## ```
    ## ```text
    ## true
    ## ```
    var failed = false
    try:
      statement
    except ArrayError:
      failed = true
    failed
