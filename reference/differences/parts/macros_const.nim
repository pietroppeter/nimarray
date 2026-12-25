import std/macros
macro named*(s: static[string]): untyped =
  result = parseStmt("echo \"" & s & "\"")
