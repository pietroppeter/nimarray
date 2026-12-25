import std/macros
macro declares*(): untyped =
  result = parseStmt("type\n  Kind* = enum kOne, kTwo\n  Made* = ref object\n    case k*: Kind\n    of kOne: x*: int\n    of kTwo: y*: float\n")
