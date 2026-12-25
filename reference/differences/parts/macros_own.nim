import std/macros
proc three(): string = "3"
macro helped*(): untyped = parseStmt("echo " & three())
