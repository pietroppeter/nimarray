## NumPy's values for `logical_not`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const logicalNotCases* = """
nimarray-reference 1
numpy 2.5.5
function logical_not
case bool/all
tol 0
in x bool 2 : 0 1
out bool 2 : 1 0
"""
