## Uses the macro of underscore.nim: `a[_, 2]` and `a[1, _]`.
## Run with `nim r`, `nim js -d:nodejs -r`, and `nimony c -r`.
when defined(nimony):
  import std/syncio
import underscore
let a = Arr(n: 3)
echo a[_, 2]
echo a[1, _]
