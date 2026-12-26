## The smallest program with narry: four numbers, a product, a sum, and the sum of them all.
import narry
proc main() =
  let x = asarray(@[1.0, 2, 3, 4], dtFloat32)
  if toFloat(sum(x * 2.0 + x)) != 30.0: quit 1
main()
