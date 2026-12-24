## NumPy's values for `flip`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const flipCases* = """
nimarray-reference 1
numpy 2.5.5
function flip
case float64/2x3x4-axis-None
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis none
out float64 2,3,4 : 3fec87056e5cc180 3ffaf9ab55f3b9b0 3ff8461bcab6f038 bfaec0bb42eb6a00 3ff1717974ad57a0 bffabeaa8749f06c 3fef47f3eb61c6d8 bffad0fd6c2ad1c2 3fffb50eaf334fdc 3fdea5a96ee32830 bfde59f7dbc5a0a0 bff0f872639b00a4 bff2e3cab35adcf0 3fdb988dff5f3608 3fd544ad41f1c638 bfcdb5a02e652020 bfcfb7d7dd1c8cb0 3ff4ae4786d6167c bfd316e791d66508 3fd549b8354202e8 3fecd6445962a858 3ff1c87556c3451a bfff6f9d13a9a25a bfd50da51354a070
case float64/2x3x4-axis-0
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis int 0
out float64 2,3,4 : bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180 bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0
case float64/2x3x4-axis-1
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis int 1
out float64 2,3,4 : bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180 bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc
case float64/2x3x4-axis-2
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis int 2
out float64 2,3,4 : 3fecd6445962a858 3ff1c87556c3451a bfff6f9d13a9a25a bfd50da51354a070 bfcfb7d7dd1c8cb0 3ff4ae4786d6167c bfd316e791d66508 3fd549b8354202e8 bff2e3cab35adcf0 3fdb988dff5f3608 3fd544ad41f1c638 bfcdb5a02e652020 3fffb50eaf334fdc 3fdea5a96ee32830 bfde59f7dbc5a0a0 bff0f872639b00a4 3ff1717974ad57a0 bffabeaa8749f06c 3fef47f3eb61c6d8 bffad0fd6c2ad1c2 3fec87056e5cc180 3ffaf9ab55f3b9b0 3ff8461bcab6f038 bfaec0bb42eb6a00
case float64/2x3x4-axis--1
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis int -1
out float64 2,3,4 : 3fecd6445962a858 3ff1c87556c3451a bfff6f9d13a9a25a bfd50da51354a070 bfcfb7d7dd1c8cb0 3ff4ae4786d6167c bfd316e791d66508 3fd549b8354202e8 bff2e3cab35adcf0 3fdb988dff5f3608 3fd544ad41f1c638 bfcdb5a02e652020 3fffb50eaf334fdc 3fdea5a96ee32830 bfde59f7dbc5a0a0 bff0f872639b00a4 3ff1717974ad57a0 bffabeaa8749f06c 3fef47f3eb61c6d8 bffad0fd6c2ad1c2 3fec87056e5cc180 3ffaf9ab55f3b9b0 3ff8461bcab6f038 bfaec0bb42eb6a00
case float64/2x3x4-axis-0x2
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis ints 0,2
out float64 2,3,4 : 3fffb50eaf334fdc 3fdea5a96ee32830 bfde59f7dbc5a0a0 bff0f872639b00a4 3ff1717974ad57a0 bffabeaa8749f06c 3fef47f3eb61c6d8 bffad0fd6c2ad1c2 3fec87056e5cc180 3ffaf9ab55f3b9b0 3ff8461bcab6f038 bfaec0bb42eb6a00 3fecd6445962a858 3ff1c87556c3451a bfff6f9d13a9a25a bfd50da51354a070 bfcfb7d7dd1c8cb0 3ff4ae4786d6167c bfd316e791d66508 3fd549b8354202e8 bff2e3cab35adcf0 3fdb988dff5f3608 3fd544ad41f1c638 bfcdb5a02e652020
case int16/2x3x4-axis-None
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis none
out int16 2,3,4 : -17 -62 -69 -8 -67 31 -37 -5 3 -97 -10 -73 76 97 -86 -7 20 92 -64 -49 -32 -98 -32768 32767
case int16/2x3x4-axis-0
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis int 0
out int16 2,3,4 : -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76
case int16/2x3x4-axis-1
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis int 1
out int16 2,3,4 : -7 -86 97 76 -49 -64 92 20 32767 -32768 -98 -32 -8 -69 -62 -17 -5 -37 31 -67 -73 -10 -97 3
case int16/2x3x4-axis-2
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis int 2
out int16 2,3,4 : -32 -98 -32768 32767 20 92 -64 -49 76 97 -86 -7 3 -97 -10 -73 -67 31 -37 -5 -17 -62 -69 -8
case int16/2x3x4-axis--1
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis int -1
out int16 2,3,4 : -32 -98 -32768 32767 20 92 -64 -49 76 97 -86 -7 3 -97 -10 -73 -67 31 -37 -5 -17 -62 -69 -8
case int16/2x3x4-axis-0x2
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis ints 0,2
out int16 2,3,4 : 3 -97 -10 -73 -67 31 -37 -5 -17 -62 -69 -8 -32 -98 -32768 32767 20 92 -64 -49 76 97 -86 -7
case bool/2x3x4-axis-None
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis none
out bool 2,3,4 : 1 0 0 1 1 0 0 0 1 0 1 1 0 1 0 1 1 0 0 1 1 1 1 1
case bool/2x3x4-axis-0
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis int 0
out bool 2,3,4 : 1 1 0 1 0 0 0 1 1 0 0 1 1 1 1 1 1 0 0 1 1 0 1 0
case bool/2x3x4-axis-1
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis int 1
out bool 2,3,4 : 1 0 1 0 1 0 0 1 1 1 1 1 1 0 0 1 0 0 0 1 1 1 0 1
case bool/2x3x4-axis-2
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis int 2
out bool 2,3,4 : 1 1 1 1 1 0 0 1 0 1 0 1 1 0 1 1 1 0 0 0 1 0 0 1
case bool/2x3x4-axis--1
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis int -1
out bool 2,3,4 : 1 1 1 1 1 0 0 1 0 1 0 1 1 0 1 1 1 0 0 0 1 0 0 1
case bool/2x3x4-axis-0x2
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis ints 0,2
out bool 2,3,4 : 1 0 1 1 1 0 0 0 1 0 0 1 1 1 1 1 1 0 0 1 0 1 0 1
"""
