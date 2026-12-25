import std/macros
macro importing*(): untyped = result = parseStmt("import parts/other")
