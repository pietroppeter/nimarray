## Grows the crystal of "nimarray" on the emulated processor and prints what it took. -d:wide computes in float64.
import nimarray, ../a_snowflake_with_a_crank/crystal
proc ticks(): uint32 {.importc.}
proc memoryMost(): uint32 {.importc.}
proc memoryPieces(): uint32 {.importc.}
proc stackMost(): uint32 {.importc.}
proc main() =
  var f = seedIn(weatherOf("nimarray"), 60, when defined(wide): dtFloat64 else: dtFloat32)
  let (made, pieces) = (ticks(), memoryPieces())
  while not f.done: f.grow()
  let instructions = float(ticks() - made) * 40 / float(f.steps)     # a tick is 40 instructions
  echo "steps = ", f.steps
  echo "instructions = ", instructions
  echo "pieces = ", (memoryPieces() - pieces) div uint32(f.steps)
  echo "memory = ", memoryMost()
  echo "stack = ", stackMost()
  echo "ice = ", toInt(countNonzero(f.water >= 1.0))
  echo "water = ", toFloat(sum(f.water))
main()
