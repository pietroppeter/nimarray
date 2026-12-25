## Things of a program that the plugin must leave alone, for `edges.nim`: a type with operators of its own,
## in a module whose name starts as `operators` does, and names that the plugin's loops use too.
type Money* = object
  cents*: int
proc `+`*(a, b: Money): Money = Money(cents: a.cents + b.cents)
proc `*`*(a: Money; n: int): Money = Money(cents: a.cents * n)

proc match*(a, b: int): string = "the program's own match"
proc fits*(a, b: int): bool = false
proc noMatch*(): string = "the program's own noMatch"
