## NumPy's values for `dtypes`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const dtypesCases* = """
nimarray-reference 1
numpy 2.5.5
function dtypes
case bool
tol 0
arg kind str bool
out bool 13 : 1 0 0 0 0 0 0 0 0 0 0 0 0
case signed-integer
tol 0
arg kind str signed-integer
out bool 13 : 0 1 1 1 1 0 0 0 0 0 0 0 0
case unsigned-integer
tol 0
arg kind str unsigned-integer
out bool 13 : 0 0 0 0 0 1 1 1 1 0 0 0 0
case integral
tol 0
arg kind str integral
out bool 13 : 0 1 1 1 1 1 1 1 1 0 0 0 0
case real-floating
tol 0
arg kind str real-floating
out bool 13 : 0 0 0 0 0 0 0 0 0 1 1 0 0
case complex-floating
tol 0
arg kind str complex-floating
out bool 13 : 0 0 0 0 0 0 0 0 0 0 0 1 1
case numeric
tol 0
arg kind str numeric
out bool 13 : 0 1 1 1 1 1 1 1 1 1 1 1 1
"""
