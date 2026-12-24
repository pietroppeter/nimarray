## The prototype's program: it uses bkLoud only when the build added it.
when defined(nimony): import std/syncio
import backend
let x = asarray(Values(f: @[1.0, 2.0]), bkToy)
echo values(binary(bAdd, x, x)).f[1]
when declared(bkLoud):
  let y = asarray(Values(f: @[1.0, 2.0]), bkLoud)
  let z = values(binary(bMultiply, binary(bAdd, y, y), y))
  echo z.f[1], " asked ", z.f[2]
