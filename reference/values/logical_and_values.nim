## NumPy's values for `logical_and`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const logicalAndCases* = """
nimarray-reference 1
numpy 2.5.5
function logical_and
case bool/all
tol 0
in x1 bool 4 : 0 0 1 1
in x2 bool 4 : 0 1 0 1
out bool 4 : 0 0 0 1
case broadcast/bool/2x1+3
tol 0
in x1 bool 2,1 : 1 0
in x2 bool 3 : 1 0 1
out bool 2,3 : 1 0 1 0 0 0
"""
