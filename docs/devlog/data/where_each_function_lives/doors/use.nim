## A program that opens every door at once.
when defined(nimony): import std/syncio
import narry
import algy/linalg as algebra      # on Nimony `linalg.solve` would be ambiguous: narry has a module of that name
import algy/distance
import learny/cluster

proc main() {.raises: ArrayError.} =
  let a = asarray([[2.0, 1.0], [1.0, 3.0]])
  let b = asarray([[4.0, 0.0], [0.0, 1.0]])
  echo solve(a, asarray([3.0, 4.0]))                  # narry's
  echo algebra.solve(a, asarray([3.0, 4.0]))           # the same one, through algy's door
  echo round(eigh(a).eigenvalues * 1000.0) / 1000.0     # narry's, one table
  echo round(eigh(a, b).eigenvalues * 1000.0) / 1000.0  # algy's, two tables
  echo round(cdist(asarray([[500000.12, 5030000.34]]), asarray([[500000.15, 5030000.38]])) * 1000.0) / 1000.0
  echo kMeans(2).fit(asarray([[0.0, 0.0], [9.0, 9.0], [0.0, 1.0], [9.0, 8.0]])).labels

try: main()
except: echo "failed"
