## Internal: how a procedure hands on an object, or a seq, that another one has just made. Nim's
## JavaScript backend copies it field by field into `result`, once for every procedure on the
## way: a `Scalar` that came through five of them took a microsecond.
when defined(js):
  proc hand*[T](dest, source: T) {.importjs: "# = #".}
    ## `dest = source` without the copy, for a `source` nobody else holds: what a call gives.
else:
  template hand*(dest, source: untyped) = dest = source
    ## `dest = source` without the copy, for a `source` nobody else holds: what a call gives.
