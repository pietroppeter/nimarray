## What a converter would do: with it a plain number goes where a function wants an array.
import nimarray
converter toArray(x: float): Array = asarray(x)

proc scaled(x, by: Array): Array = x * by   # a function of the user's

let x = asarray([1.0, 2.0], dtFloat32)
echo dtype(x * 0.5)                  # the library's operator knows about plain numbers
echo dtype(scaled(x, 0.5))           # the converter does not know about `x`
echo dtype(scaled(x, asarray(0.5, like = x)))
echo fails(scaled(asarray([1.0], bkTape), 0.5))
