## The smallest program with nimarray: four numbers, a product, a sum, and the sum of them all.
import nimarray
proc main() =
  let x = asarray(@[1.0, 2, 3, 4], dtFloat32)
  if toFloat(sum(x * 2.0 + x)) != 30.0: quit 1
main()
