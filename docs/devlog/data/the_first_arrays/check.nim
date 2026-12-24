## Checks the toy of the first Fortran on the three targets:
##   nim r check.nim, nim js -d:nodejs -r check.nim, nimony c -r check.nim
import std/assertions
when defined(nimony): import std/syncio
import fortran1956

# DIMENSION A(10), B(5, 15), C(3, 4, 5): the manual's own example
assert size(@[10]) == 10 and size(@[5, 15]) == 75 and size(@[3, 4, 5]) == 60
assert steps(@[5, 15]) == @[1, 5] and steps(@[3, 4, 5]) == @[1, 3, 12]
# "A(1,1), A(2,1), ..., A(m,1), A(1,2), A(2,2), ..., A(m,2), ..., A(m,n)"
assert sequence(@[2, 3]) == @[@[1, 1], @[2, 1], @[1, 2], @[2, 2], @[1, 3], @[2, 3]]
assert place(@[5, 15], @[1, 1]) == 1 and place(@[5, 15], @[5, 1]) == 5
assert place(@[5, 15], @[1, 2]) == 6 and place(@[5, 15], @[5, 15]) == 75
assert place(@[3, 4, 5], @[3, 4, 5]) == 60 and place(@[3, 4, 5], @[1, 1, 2]) == 13
# backwards: towards smaller locations
assert location(@[2, 3], @[1, 1], 1000) == 1000 and location(@[2, 3], @[2, 3], 1000) == 995
# the report's example: a vector of 7 elements, Relabel a(3)
var old: seq[int] = @[]
for i in 1 .. 7: old.add relabelled(7, 3, i)
assert old == @[3, 4, 5, 6, 7, 1, 2]
echo "the first Fortran: ok"
