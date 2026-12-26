## A table whose brackets are a template: for lone_underscore.nim.
type Table* = object
  x*: int
template chosen*(i: untyped): int = 1
template `[]`*(t: Table; i, j: untyped): int = t.x + chosen(i) + chosen(j)
