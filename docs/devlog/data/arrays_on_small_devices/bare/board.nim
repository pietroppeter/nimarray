## The calculation of the post on a bare processor, with the toy `still.nim`: a Nim program with no system under it.
import ../still
proc say(n: cint) {.importc, header: "say.h".}
proc main() =
  var a: Still[3, 4, float32]
  for i in 0 ..< 12: a.data[i] = float32(i)
  say cint(sumOfColumns(a.minus(meanOfRows(a)))[0, 3])
main()
