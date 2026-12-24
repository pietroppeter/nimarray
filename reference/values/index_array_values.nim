## NumPy's values for `index_array`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const indexArrayCases* = """
nimarray-reference 1
numpy 2.5.5
function index_array
case int8/3x4
tol 0
in x float32 3,4 : bf352cac bfe22f9b 3f503dd4 3f09feef bf91956e bee83711 bfeef1fe bfe92272 bf5f9fd1 3e9c7e79 bff5adea bfe3835a
in at int8 - : 2
out float32 4 : bf5f9fd1 3e9c7e79 bff5adea bfe3835a
case uint64/3x4
tol 0
in x float32 3,4 : bf352cac bfe22f9b 3f503dd4 3f09feef bf91956e bee83711 bfeef1fe bfe92272 bf5f9fd1 3e9c7e79 bff5adea bfe3835a
in at uint64 - : 2
out float32 4 : bf5f9fd1 3e9c7e79 bff5adea bfe3835a
case int64/3x4
tol 0
in x float32 3,4 : bf352cac bfe22f9b 3f503dd4 3f09feef bf91956e bee83711 bfeef1fe bfe92272 bf5f9fd1 3e9c7e79 bff5adea bfe3835a
in at int64 - : 2
out float32 4 : bf5f9fd1 3e9c7e79 bff5adea bfe3835a
"""
