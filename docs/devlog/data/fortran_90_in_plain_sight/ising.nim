## The Ising program of the Fortran 90 standard (C.13.2.3) in nimarray, the random numbers it is
## given, and the change that makes its magnet a magnet. `ising.f90` is the original.
import nimarray

type Lehmer* = object
  ## A generator of random numbers small enough to write in Fortran too (ising_run.f90).
  state: float

proc lehmer*(): Lehmer = Lehmer(state: 1.0)

proc draw*(r: var Lehmer; n: int): Array {.raises: ArrayError.} =
  ## A cube of numbers from 0 to 1. Fortran's first axis is the last one here, so that both
  ## write the cube in the same order; the rule treats the three axes alike.
  var numbers: seq[float] = @[]
  for i in 0 ..< n * n * n:
    let next = 16807.0 * r.state                       # below 2^53, so a float holds it exactly
    r.state = next - 2147483647.0 * float(int(next / 2147483647.0))
    numbers.add r.state / 2147483647.0
  asarray(numbers, dtFloat32).reshape(@[n, n, n])

proc chances*(p4, p5, p6: float): Array {.raises: ArrayError.} =
  ## The chance to flip, for each number of neighbours that agree, from 0 to 6.
  asarray(@[1.0, 1.0, 1.0, 1.0, p4, p5, p6], dtFloat32)

proc flips*(ising, chances, random: Array): Array {.raises: ArrayError.} =
  let ones = astype(ising, dtInt64)
  let up = roll(ones, 1, 0) + roll(ones, -1, 0) +
           roll(ones, 1, 1) + roll(ones, -1, 1) +
           roll(ones, 1, 2) + roll(ones, -1, 2)
  let alike = where(ising, up, 6 - up)
  random <= chances[alike]

proc transition*(ising, chances, random: Array): Array {.raises: ArrayError.} =
  ising xor flips(ising, chances, random)

proc chessboard*(n: int): Array {.raises: ArrayError.} =
  let i = arange(n)
  (i[_, newaxis, newaxis] + i[_, newaxis] + i) % 2 == 0

proc transitionInHalves*(ising, chances, random, white: Array): Array {.raises: ArrayError.} =
  let half = ising xor (flips(ising, chances, random) and white)
  half xor (flips(half, chances, random) and not white)

proc alikePairs*(ising: Array): int {.raises: ArrayError.} =
  ## How many of the 3 n³ pairs of neighbours agree.
  result = 0
  for axis in 0 .. 2: result += toInt(countNonzero(ising == roll(ising, -1, axis)))
