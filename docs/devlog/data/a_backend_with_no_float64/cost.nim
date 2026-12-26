## Seven small calls on arrays of three numbers, in nanoseconds: built with -d:release against the library before and after.
import narry, std/[monotimes, times]
template t(label: string; n: int; body: untyped) =
  var best = 1e9
  for r in 0 ..< 15:
    let s = getMonoTime()
    for i in 0 ..< n: body
    best = min(best, float((getMonoTime()-s).inNanoseconds)/float(n))
  echo label, " ", best
let a = asarray(@[1.0,2.0,3.0]); let w = asarray(@[1,2,3])
t("a+b",20000): discard a + a
t("a*2",20000): discard a * 2.0
t("w/2",20000): discard w / 2
t("sum",20000): discard sum(w)
t("zeros",20000): discard zeros([3])
t("arange",20000): discard arange(3)
t("a[a>1]",20000): discard a[a > 1.0]
