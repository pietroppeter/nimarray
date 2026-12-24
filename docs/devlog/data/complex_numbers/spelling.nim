## How a complex number can be typed, tried on the three targets with a small type of its own:
## a literal with a suffix, a constant, and the same numbers in a call. Compile it with `nim c -r`,
## `nim js -d:nodejs -r` or `nimony c -r`: all three print spelling.txt.
when defined(nimony): import std/[syncio, strutils]
else: import std/strutils

type C = object
  re, im: float

proc `'j`(digits: string): C =
  ## `3'j`: what Nim does with a number followed by `'` and a name is to call this proc
  ## with the digits as text. (Nim's name for it is a user-defined numeric literal.)
  result = C(re: 0.0, im: 0.0)
  try: result.im = parseFloat(digits)
  except: discard

const j = C(re: 0.0, im: 1.0)

proc complex(re, im: float): C = C(re: re, im: im)
proc `+`(a: float; b: C): C = C(re: a + b.re, im: b.im)
proc `-`(a: float; b: C): C = C(re: a - b.re, im: -b.im)
proc `*`(a: float; b: C): C = C(re: a * b.re, im: a * b.im)
proc text(z: C): string = "(" & $z.re & ", " & $z.im & ")"

proc run() =
  echo "complex(1, 2)  ", text(complex(1, 2))
  echo "1 + 2'j        ", text(1 + 2'j)
  echo "1.5 - 2.5'j    ", text(1.5 - 2.5'j)
  echo "1 + 2 * j      ", text(1 + 2 * j)
  var total = 0.0
  for j in 0 ..< 3: total += float(j)     # a loop's own j hides the constant, no error
  echo "for j in ...   ", total

run()
