## Two toy vectors for Nimony, the same but for one pragma, for the post *What does
## `a + b * c` cost?*: `Plain`, and `Chained`, which carries Nimony's type plugin
## `std/deps/avoidtemps`. Each is a value: `x = y` copies the numbers, and `copies` counts
## those copies. The operators are written as the plugin's contract asks: `a + b` is a copy
## of `a` followed by `+=`. Two more carry the plugin and are not values: `Shared` is a
## reference, as nimarray's `Array` is, and `Handle` is an object that holds a reference to
## its numbers. For both `x = y` copies nothing: they are here to show what the plugin does
## to a type that breaks its contract.
type
  Plain* = object
    items*: seq[float]
  Chained* {.plugin: "std/deps/avoidtemps".} = object
    items*: seq[float]
  Shared* {.plugin: "std/deps/avoidtemps".} = ref object
    items*: seq[float]
  Numbers* = ref object
    items*: seq[float]
  Handle* {.plugin: "std/deps/avoidtemps".} = object
    numbers*: Numbers

var copies* {.threadvar.}: int   ## How many times a vector's numbers were copied.

proc `=copy`*(dest: var Plain; src: Plain) =
  inc copies
  dest.items = src.items

proc `=copy`*(dest: var Chained; src: Chained) =
  inc copies
  dest.items = src.items

proc `+=`*(a: var Plain; b: Plain) =
  for i in 0 ..< a.items.len: a.items[i] = a.items[i] + b.items[i]
proc `-=`*(a: var Plain; b: Plain) =
  for i in 0 ..< a.items.len: a.items[i] = a.items[i] - b.items[i]
proc `*=`*(a: var Plain; b: Plain) =
  for i in 0 ..< a.items.len: a.items[i] = a.items[i] * b.items[i]
proc `+`*(a, b: Plain): Plain =
  result = a
  result += b
proc `-`*(a, b: Plain): Plain =
  result = a
  result -= b
proc `*`*(a, b: Plain): Plain =
  result = a
  result *= b

proc `+=`*(a: var Chained; b: Chained) =
  for i in 0 ..< a.items.len: a.items[i] = a.items[i] + b.items[i]
proc `-=`*(a: var Chained; b: Chained) =
  for i in 0 ..< a.items.len: a.items[i] = a.items[i] - b.items[i]
proc `*=`*(a: var Chained; b: Chained) =
  for i in 0 ..< a.items.len: a.items[i] = a.items[i] * b.items[i]
proc `+`*(a, b: Chained): Chained =
  result = a
  result += b
proc `-`*(a, b: Chained): Chained =
  result = a
  result -= b
proc `*`*(a, b: Chained): Chained =
  result = a
  result *= b

proc `+=`*(a: var Shared; b: Shared) =
  for i in 0 ..< a.items.len: a.items[i] = a.items[i] + b.items[i]
proc `*=`*(a: var Shared; b: Shared) =
  for i in 0 ..< a.items.len: a.items[i] = a.items[i] * b.items[i]
proc `+`*(a, b: Shared): Shared =
  ## A new vector, as nimarray's `+` gives a new array: neither operand changes.
  result = Shared(items: a.items)
  result += b
proc `*`*(a, b: Shared): Shared =
  result = Shared(items: a.items)
  result *= b

proc `+=`*(a: var Handle; b: Handle) =
  for i in 0 ..< a.numbers.items.len: a.numbers.items[i] = a.numbers.items[i] + b.numbers.items[i]
proc `*=`*(a: var Handle; b: Handle) =
  for i in 0 ..< a.numbers.items.len: a.numbers.items[i] = a.numbers.items[i] * b.numbers.items[i]
proc `+`*(a, b: Handle): Handle =
  result = Handle(numbers: Numbers(items: a.numbers.items))
  result += b
proc `*`*(a, b: Handle): Handle =
  result = Handle(numbers: Numbers(items: a.numbers.items))
  result *= b
