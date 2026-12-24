## NumPy's values for `matrix_transpose`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const matrixTransposeCases* = """
nimarray-reference 1
numpy 2.5.5
function matrix_transpose
case float64/2x3x4
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
out float64 2,4,3 : bfd50da51354a070 3fd549b8354202e8 bfcdb5a02e652020 bfff6f9d13a9a25a bfd316e791d66508 3fd544ad41f1c638 3ff1c87556c3451a 3ff4ae4786d6167c 3fdb988dff5f3608 3fecd6445962a858 bfcfb7d7dd1c8cb0 bff2e3cab35adcf0 bff0f872639b00a4 bffad0fd6c2ad1c2 bfaec0bb42eb6a00 bfde59f7dbc5a0a0 3fef47f3eb61c6d8 3ff8461bcab6f038 3fdea5a96ee32830 bffabeaa8749f06c 3ffaf9ab55f3b9b0 3fffb50eaf334fdc 3ff1717974ad57a0 3fec87056e5cc180
case float64/3x4
tol 0
in x float64 3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0
out float64 4,3 : bfd50da51354a070 3fd549b8354202e8 bfcdb5a02e652020 bfff6f9d13a9a25a bfd316e791d66508 3fd544ad41f1c638 3ff1c87556c3451a 3ff4ae4786d6167c 3fdb988dff5f3608 3fecd6445962a858 bfcfb7d7dd1c8cb0 bff2e3cab35adcf0
case int16/2x3x4
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
out int16 2,4,3 : 32767 -49 -7 -32768 -64 -86 -98 92 97 -32 20 76 -73 -5 -8 -10 -37 -69 -97 31 -62 3 -67 -17
case int16/3x4
tol 0
in x int16 3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76
out int16 4,3 : 32767 -49 -7 -32768 -64 -86 -98 92 97 -32 20 76
case bool/2x3x4
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
out bool 2,4,3 : 1 1 1 1 0 0 1 0 1 1 1 0 1 0 1 1 0 0 0 0 0 1 1 1
case bool/3x4
tol 0
in x bool 3,4 : 1 1 1 1 1 0 0 1 1 0 1 0
out bool 4,3 : 1 1 1 1 0 0 1 0 1 1 1 0
"""
