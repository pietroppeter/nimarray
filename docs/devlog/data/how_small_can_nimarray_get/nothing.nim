## A program without nimarray, to know what Nim and C bring by themselves.
proc run() =
  var s = newSeq[float32](8)
  s[1] = 2
  if s[1] == 3: quit 1
run()
