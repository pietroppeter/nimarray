## The pragma `canFail`, for a procedure that can fail. Included, not imported (a pragma made
## with `{.pragma.}` stays in its module): `include compat/canfail`, after importing
## `compat/failing`.
##
## Nim 2 lets any procedure raise. Nimony wants a procedure that raises to say so, and every
## procedure that calls it to say so too, or to catch. `{.canFail.}` says it on Nimony and
## says nothing on Nim 2. With `-d:nimarrayStop` a failure stops the program instead, nothing
## raises, and the pragma says nothing anywhere (decision 0019).
when defined(nimony) and not defined(nimarrayStop):
  {.pragma: canFail, raises: ArrayError.}
else:
  {.pragma: canFail.}
  # a module may import `compat/failing` only for `ArrayError`, which this branch does not
  # name: Nim 2 would warn about the import (Nimony rejects this pragma, and needs none)
  when not defined(nimony):
    {.warning[UnusedImport]: off.}
