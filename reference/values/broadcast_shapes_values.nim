## NumPy's values for `broadcast_shapes`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const broadcastShapesCases* = """
nimarray-reference 1
numpy 2.5.5
function broadcast_shapes
case 2x1x3+4x1
tol 0
arg shape0 ints 2,1,3
arg shape1 ints 4,1
out int64 3 : 2 4 3
case 5+3x1+2x1x1
tol 0
arg shape0 ints 5
arg shape1 ints 3,1
arg shape2 ints 2,1,1
out int64 3 : 2 3 5
case scalar+2+1x1
tol 0
arg shape0 ints -
arg shape1 ints 2
arg shape2 ints 1,1
out int64 2 : 1 2
case 3
tol 0
arg shape0 ints 3
out int64 1 : 3
case 1x0+2x1+1
tol 0
arg shape0 ints 1,0
arg shape1 ints 2,1
arg shape2 ints 1
out int64 2 : 2 0
"""
