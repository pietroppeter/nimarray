## NumPy's values for `logical_xor`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const logicalXorCases* = """
nimarray-reference 1
numpy 2.5.5
function logical_xor
case bool/all
tol 0
in x1 bool 4 : 0 0 1 1
in x2 bool 4 : 0 1 0 1
out bool 4 : 0 1 1 0
"""
