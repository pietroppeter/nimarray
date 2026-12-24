## Uses macro_tryout.nim: run with `nim r`, `nim js -d:nodejs -r` and `nimony c -r`.
when defined(nimony):
  import std/syncio
import macro_tryout
var a = Arr(n: 3)
echo a[_, 2]
echo a[1 .. 2, _]
echo a[0 .. 9 | 2, _ | 3]
echo a[1 .. ^1]
echo a[0 ..< 2]
a[1, _] = 5
echo a.n
