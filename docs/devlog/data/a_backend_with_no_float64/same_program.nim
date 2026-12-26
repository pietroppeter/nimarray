## The same lines on two backends, one with every dtype and one with no number of 64 bits. No line of `show` names a dtype.
## From the root of the repository:
##   nim r --path:src --path:tests/outside -d:narryBackends=half docs/devlog/data/a_backend_with_no_float64/same_program.nim
import narry

proc show(b: Backend) =
  let days = arange(1, 7, backend = b)          # whole numbers, made with no dtype
  let part = days / 7                           # divided, they become floats
  let warm = part[part > 0.5]                   # an array between the brackets
  echo b
  echo "  days          ", dtype(days), "  ", days
  echo "  days / 7      ", dtype(part), "  ", part[0]
  echo "  mean          ", dtype(mean(part)), "  ", mean(part)
  echo "  how many      ", dtype(countNonzero(part > 0.5)), "  ", size(warm)
  echo "  argsort       ", dtype(argsort(part)), "  ", argsort(part)
  echo "  sum of bools  ", dtype(sum(part > 0.5)), "  ", sum(part > 0.5)

show(bkCpu)
show(bkHalf)

echo "a dtype that is named"
try: discard zeros([3], dtFloat64, bkHalf)
except ArrayError as e: echo "  ", e.msg
let measured = asarray([1.5, 2.5])              # float64, on the CPU backend
try: discard to(measured, bkHalf)
except ArrayError as e: echo "  ", e.msg
echo "  ", to(astype(measured, dtFloat32), bkHalf)
let people: int = 8_000_000_000
try: discard asarray(@[people], backend = bkHalf)
except ArrayError as e: echo "  ", e.msg
