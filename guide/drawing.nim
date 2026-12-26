## The guide's example on looking at an array: as text in a terminal.
import narry
import narry/draw

# ---- text
let table = reshape(arange(12), [3, 4])
echo drawText(table[_, 1 .. 2])

# ---- memory
echo drawText(table[_, 1 .. 2], memory = true)
