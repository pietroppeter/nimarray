## NumPy's values for `setitem_overlap`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const setitemOverlapCases* = """
nimarray-reference 1
numpy 2.5.5
function setitem_overlap
case int32/8/1..7=0..6
tol 0
in x int32 8 : 0 1 2 3 4 5 6 7
out int32 8 : 0 0 1 2 3 4 5 6
case int32/8/0..6=1..7
tol 0
in x int32 8 : 0 1 2 3 4 5 6 7
out int32 8 : 1 2 3 4 5 6 7 7
"""
