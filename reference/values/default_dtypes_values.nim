## NumPy's values for `default_dtypes`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const defaultDtypesCases* = """
nimarray-reference 1
numpy 2.5.5
function default_dtypes
case real-floating
tol 0
arg kind str real-floating
out float64 0 :
case complex-floating
tol 0
arg kind str complex-floating
out complex128 0 :
case integral
tol 0
arg kind str integral
out int64 0 :
case indexing
tol 0
arg kind str indexing
out int64 0 :
"""
