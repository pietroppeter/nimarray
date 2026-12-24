## NumPy's values for `permute_dims`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const permuteDimsCases* = """
nimarray-reference 1
numpy 2.5.5
function permute_dims
case float64/2x3x4-axes-0x1x2
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axes ints 0,1,2
out float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
case float64/2x3x4-axes-2x1x0
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axes ints 2,1,0
out float64 4,3,2 : bfd50da51354a070 bff0f872639b00a4 3fd549b8354202e8 bffad0fd6c2ad1c2 bfcdb5a02e652020 bfaec0bb42eb6a00 bfff6f9d13a9a25a bfde59f7dbc5a0a0 bfd316e791d66508 3fef47f3eb61c6d8 3fd544ad41f1c638 3ff8461bcab6f038 3ff1c87556c3451a 3fdea5a96ee32830 3ff4ae4786d6167c bffabeaa8749f06c 3fdb988dff5f3608 3ffaf9ab55f3b9b0 3fecd6445962a858 3fffb50eaf334fdc bfcfb7d7dd1c8cb0 3ff1717974ad57a0 bff2e3cab35adcf0 3fec87056e5cc180
case float64/2x3x4-axes-1x0x2
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axes ints 1,0,2
out float64 3,2,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
case float64/2x3x4-axes-0x2x1
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axes ints 0,2,1
out float64 2,4,3 : bfd50da51354a070 3fd549b8354202e8 bfcdb5a02e652020 bfff6f9d13a9a25a bfd316e791d66508 3fd544ad41f1c638 3ff1c87556c3451a 3ff4ae4786d6167c 3fdb988dff5f3608 3fecd6445962a858 bfcfb7d7dd1c8cb0 bff2e3cab35adcf0 bff0f872639b00a4 bffad0fd6c2ad1c2 bfaec0bb42eb6a00 bfde59f7dbc5a0a0 3fef47f3eb61c6d8 3ff8461bcab6f038 3fdea5a96ee32830 bffabeaa8749f06c 3ffaf9ab55f3b9b0 3fffb50eaf334fdc 3ff1717974ad57a0 3fec87056e5cc180
case float64/2x3x4-axes-2x0x1
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axes ints 2,0,1
out float64 4,2,3 : bfd50da51354a070 3fd549b8354202e8 bfcdb5a02e652020 bff0f872639b00a4 bffad0fd6c2ad1c2 bfaec0bb42eb6a00 bfff6f9d13a9a25a bfd316e791d66508 3fd544ad41f1c638 bfde59f7dbc5a0a0 3fef47f3eb61c6d8 3ff8461bcab6f038 3ff1c87556c3451a 3ff4ae4786d6167c 3fdb988dff5f3608 3fdea5a96ee32830 bffabeaa8749f06c 3ffaf9ab55f3b9b0 3fecd6445962a858 bfcfb7d7dd1c8cb0 bff2e3cab35adcf0 3fffb50eaf334fdc 3ff1717974ad57a0 3fec87056e5cc180
case float64/2x3x4-axes--1x0x1
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axes ints -1,0,1
out float64 4,2,3 : bfd50da51354a070 3fd549b8354202e8 bfcdb5a02e652020 bff0f872639b00a4 bffad0fd6c2ad1c2 bfaec0bb42eb6a00 bfff6f9d13a9a25a bfd316e791d66508 3fd544ad41f1c638 bfde59f7dbc5a0a0 3fef47f3eb61c6d8 3ff8461bcab6f038 3ff1c87556c3451a 3ff4ae4786d6167c 3fdb988dff5f3608 3fdea5a96ee32830 bffabeaa8749f06c 3ffaf9ab55f3b9b0 3fecd6445962a858 bfcfb7d7dd1c8cb0 bff2e3cab35adcf0 3fffb50eaf334fdc 3ff1717974ad57a0 3fec87056e5cc180
case int16/2x3x4-axes-0x1x2
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axes ints 0,1,2
out int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
case int16/2x3x4-axes-2x1x0
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axes ints 2,1,0
out int16 4,3,2 : 32767 -73 -49 -5 -7 -8 -32768 -10 -64 -37 -86 -69 -98 -97 92 31 97 -62 -32 3 20 -67 76 -17
case int16/2x3x4-axes-1x0x2
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axes ints 1,0,2
out int16 3,2,4 : 32767 -32768 -98 -32 -73 -10 -97 3 -49 -64 92 20 -5 -37 31 -67 -7 -86 97 76 -8 -69 -62 -17
case int16/2x3x4-axes-0x2x1
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axes ints 0,2,1
out int16 2,4,3 : 32767 -49 -7 -32768 -64 -86 -98 92 97 -32 20 76 -73 -5 -8 -10 -37 -69 -97 31 -62 3 -67 -17
case int16/2x3x4-axes-2x0x1
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axes ints 2,0,1
out int16 4,2,3 : 32767 -49 -7 -73 -5 -8 -32768 -64 -86 -10 -37 -69 -98 92 97 -97 31 -62 -32 20 76 3 -67 -17
case int16/2x3x4-axes--1x0x1
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axes ints -1,0,1
out int16 4,2,3 : 32767 -49 -7 -73 -5 -8 -32768 -64 -86 -10 -37 -69 -98 92 97 -97 31 -62 -32 20 76 3 -67 -17
case bool/2x3x4-axes-0x1x2
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axes ints 0,1,2
out bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
case bool/2x3x4-axes-2x1x0
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axes ints 2,1,0
out bool 4,3,2 : 1 1 1 0 1 1 1 1 0 0 0 0 1 0 0 0 1 0 1 1 1 1 0 1
case bool/2x3x4-axes-1x0x2
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axes ints 1,0,2
out bool 3,2,4 : 1 1 1 1 1 1 0 1 1 0 0 1 0 0 0 1 1 0 1 0 1 0 0 1
case bool/2x3x4-axes-0x2x1
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axes ints 0,2,1
out bool 2,4,3 : 1 1 1 1 0 0 1 0 1 1 1 0 1 0 1 1 0 0 0 0 0 1 1 1
case bool/2x3x4-axes-2x0x1
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axes ints 2,0,1
out bool 4,2,3 : 1 1 1 1 0 1 1 0 0 1 0 0 1 0 1 0 0 0 1 1 0 1 1 1
case bool/2x3x4-axes--1x0x1
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axes ints -1,0,1
out bool 4,2,3 : 1 1 1 1 0 1 1 0 0 1 0 0 1 0 1 0 0 0 1 1 0 1 1 1
"""
