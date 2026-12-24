## NumPy's values for `slice`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const sliceCases* = """
nimarray-reference 1
numpy 2.5.5
function slice
case float64/7/::
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start none
arg stop none
arg step none
out float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
case float64/7/1::
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 1
arg stop none
arg step none
out float64 6 : bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
case float64/7/:3:
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start none
arg stop int 3
arg step none
out float64 3 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0
case float64/7/2:5:
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 2
arg stop int 5
arg step none
out float64 3 : bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40
case float64/7/::2
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start none
arg stop none
arg step int 2
out float64 4 : bff14201f0d97f7e bfd265f166b2f3b0 bfcf6e0828af7f40 3fe4289681830200
case float64/7/1::2
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 1
arg stop none
arg step int 2
out float64 3 : bfff9f6aeb69cbd8 bfdc5888c44f17d0 3ff163e658b3b84a
case float64/7/::-1
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start none
arg stop none
arg step int -1
out float64 7 : 3fe4289681830200 3ff163e658b3b84a bfcf6e0828af7f40 bfdc5888c44f17d0 bfd265f166b2f3b0 bfff9f6aeb69cbd8 bff14201f0d97f7e
case float64/7/::-2
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start none
arg stop none
arg step int -2
out float64 4 : 3fe4289681830200 bfcf6e0828af7f40 bfd265f166b2f3b0 bff14201f0d97f7e
case float64/7/5:1:-1
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 5
arg stop int 1
arg step int -1
out float64 4 : 3ff163e658b3b84a bfcf6e0828af7f40 bfdc5888c44f17d0 bfd265f166b2f3b0
case float64/7/5::-2
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 5
arg stop none
arg step int -2
out float64 3 : 3ff163e658b3b84a bfdc5888c44f17d0 bfff9f6aeb69cbd8
case float64/7/-3::
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int -3
arg stop none
arg step none
out float64 3 : bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
case float64/7/:-2:
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start none
arg stop int -2
arg step none
out float64 5 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40
case float64/7/-5:-1:2
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int -5
arg stop int -1
arg step int 2
out float64 2 : bfd265f166b2f3b0 bfcf6e0828af7f40
case float64/7/10:20:
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 10
arg stop int 20
arg step none
out float64 0 :
case float64/7/-20:3:
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int -20
arg stop int 3
arg step none
out float64 3 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0
case float64/7/3:3:
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 3
arg stop int 3
arg step none
out float64 0 :
case float64/7/4:2:
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 4
arg stop int 2
arg step none
out float64 0 :
case float64/7/2:4:-1
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 2
arg stop int 4
arg step int -1
out float64 0 :
case float64/7/::3
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start none
arg stop none
arg step int 3
out float64 3 : bff14201f0d97f7e bfdc5888c44f17d0 3fe4289681830200
case float64/7/6::-3
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 6
arg stop none
arg step int -3
out float64 3 : 3fe4289681830200 bfdc5888c44f17d0 bff14201f0d97f7e
case float64/7/20::-1
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 20
arg stop none
arg step int -1
out float64 7 : 3fe4289681830200 3ff163e658b3b84a bfcf6e0828af7f40 bfdc5888c44f17d0 bfd265f166b2f3b0 bfff9f6aeb69cbd8 bff14201f0d97f7e
case float64/7/:-20:-1
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start none
arg stop int -20
arg step int -1
out float64 7 : 3fe4289681830200 3ff163e658b3b84a bfcf6e0828af7f40 bfdc5888c44f17d0 bfd265f166b2f3b0 bfff9f6aeb69cbd8 bff14201f0d97f7e
case float64/7/0:7:7
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 0
arg stop int 7
arg step int 7
out float64 1 : bff14201f0d97f7e
case float64/7/6:0:-7
tol 0
in x float64 7 : bff14201f0d97f7e bfff9f6aeb69cbd8 bfd265f166b2f3b0 bfdc5888c44f17d0 bfcf6e0828af7f40 3ff163e658b3b84a 3fe4289681830200
arg axis int 0
arg start int 6
arg stop int 0
arg step int -7
out float64 1 : 3fe4289681830200
case float64/2x3x4/axis0/1::2
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis int 0
arg start int 1
arg stop none
arg step int 2
out float64 1,3,4 : bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
case float64/2x3x4/axis1/1::2
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis int 1
arg start int 1
arg stop none
arg step int 2
out float64 2,1,4 : 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0
case float64/2x3x4/axis2/1::2
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis int 2
arg start int 1
arg stop none
arg step int 2
out float64 2,3,2 : bfff6f9d13a9a25a 3fecd6445962a858 bfd316e791d66508 bfcfb7d7dd1c8cb0 3fd544ad41f1c638 bff2e3cab35adcf0 bfde59f7dbc5a0a0 3fffb50eaf334fdc 3fef47f3eb61c6d8 3ff1717974ad57a0 3ff8461bcab6f038 3fec87056e5cc180
case float64/2x3x4/axis-1/1::2
tol 0
in x float64 2,3,4 : bfd50da51354a070 bfff6f9d13a9a25a 3ff1c87556c3451a 3fecd6445962a858 3fd549b8354202e8 bfd316e791d66508 3ff4ae4786d6167c bfcfb7d7dd1c8cb0 bfcdb5a02e652020 3fd544ad41f1c638 3fdb988dff5f3608 bff2e3cab35adcf0 bff0f872639b00a4 bfde59f7dbc5a0a0 3fdea5a96ee32830 3fffb50eaf334fdc bffad0fd6c2ad1c2 3fef47f3eb61c6d8 bffabeaa8749f06c 3ff1717974ad57a0 bfaec0bb42eb6a00 3ff8461bcab6f038 3ffaf9ab55f3b9b0 3fec87056e5cc180
arg axis int -1
arg start int 1
arg stop none
arg step int 2
out float64 2,3,2 : bfff6f9d13a9a25a 3fecd6445962a858 bfd316e791d66508 bfcfb7d7dd1c8cb0 3fd544ad41f1c638 bff2e3cab35adcf0 bfde59f7dbc5a0a0 3fffb50eaf334fdc 3fef47f3eb61c6d8 3ff1717974ad57a0 3ff8461bcab6f038 3fec87056e5cc180
case int16/7/::
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start none
arg stop none
arg step none
out int16 7 : 32767 -32768 -8 8 34 88 46
case int16/7/1::
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 1
arg stop none
arg step none
out int16 6 : -32768 -8 8 34 88 46
case int16/7/:3:
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start none
arg stop int 3
arg step none
out int16 3 : 32767 -32768 -8
case int16/7/2:5:
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 2
arg stop int 5
arg step none
out int16 3 : -8 8 34
case int16/7/::2
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start none
arg stop none
arg step int 2
out int16 4 : 32767 -8 34 46
case int16/7/1::2
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 1
arg stop none
arg step int 2
out int16 3 : -32768 8 88
case int16/7/::-1
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start none
arg stop none
arg step int -1
out int16 7 : 46 88 34 8 -8 -32768 32767
case int16/7/::-2
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start none
arg stop none
arg step int -2
out int16 4 : 46 34 -8 32767
case int16/7/5:1:-1
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 5
arg stop int 1
arg step int -1
out int16 4 : 88 34 8 -8
case int16/7/5::-2
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 5
arg stop none
arg step int -2
out int16 3 : 88 8 -32768
case int16/7/-3::
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int -3
arg stop none
arg step none
out int16 3 : 34 88 46
case int16/7/:-2:
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start none
arg stop int -2
arg step none
out int16 5 : 32767 -32768 -8 8 34
case int16/7/-5:-1:2
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int -5
arg stop int -1
arg step int 2
out int16 2 : -8 34
case int16/7/10:20:
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 10
arg stop int 20
arg step none
out int16 0 :
case int16/7/-20:3:
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int -20
arg stop int 3
arg step none
out int16 3 : 32767 -32768 -8
case int16/7/3:3:
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 3
arg stop int 3
arg step none
out int16 0 :
case int16/7/4:2:
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 4
arg stop int 2
arg step none
out int16 0 :
case int16/7/2:4:-1
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 2
arg stop int 4
arg step int -1
out int16 0 :
case int16/7/::3
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start none
arg stop none
arg step int 3
out int16 3 : 32767 8 46
case int16/7/6::-3
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 6
arg stop none
arg step int -3
out int16 3 : 46 8 32767
case int16/7/20::-1
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 20
arg stop none
arg step int -1
out int16 7 : 46 88 34 8 -8 -32768 32767
case int16/7/:-20:-1
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start none
arg stop int -20
arg step int -1
out int16 7 : 46 88 34 8 -8 -32768 32767
case int16/7/0:7:7
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 0
arg stop int 7
arg step int 7
out int16 1 : 32767
case int16/7/6:0:-7
tol 0
in x int16 7 : 32767 -32768 -8 8 34 88 46
arg axis int 0
arg start int 6
arg stop int 0
arg step int -7
out int16 1 : 46
case int16/2x3x4/axis0/1::2
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis int 0
arg start int 1
arg stop none
arg step int 2
out int16 1,3,4 : -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
case int16/2x3x4/axis1/1::2
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis int 1
arg start int 1
arg stop none
arg step int 2
out int16 2,1,4 : -49 -64 92 20 -5 -37 31 -67
case int16/2x3x4/axis2/1::2
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis int 2
arg start int 1
arg stop none
arg step int 2
out int16 2,3,2 : -32768 -32 -64 20 -86 76 -10 3 -37 -67 -69 -17
case int16/2x3x4/axis-1/1::2
tol 0
in x int16 2,3,4 : 32767 -32768 -98 -32 -49 -64 92 20 -7 -86 97 76 -73 -10 -97 3 -5 -37 31 -67 -8 -69 -62 -17
arg axis int -1
arg start int 1
arg stop none
arg step int 2
out int16 2,3,2 : -32768 -32 -64 20 -86 76 -10 3 -37 -67 -69 -17
case bool/7/::
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start none
arg stop none
arg step none
out bool 7 : 0 0 0 1 0 1 0
case bool/7/1::
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 1
arg stop none
arg step none
out bool 6 : 0 0 1 0 1 0
case bool/7/:3:
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start none
arg stop int 3
arg step none
out bool 3 : 0 0 0
case bool/7/2:5:
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 2
arg stop int 5
arg step none
out bool 3 : 0 1 0
case bool/7/::2
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start none
arg stop none
arg step int 2
out bool 4 : 0 0 0 0
case bool/7/1::2
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 1
arg stop none
arg step int 2
out bool 3 : 0 1 1
case bool/7/::-1
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start none
arg stop none
arg step int -1
out bool 7 : 0 1 0 1 0 0 0
case bool/7/::-2
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start none
arg stop none
arg step int -2
out bool 4 : 0 0 0 0
case bool/7/5:1:-1
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 5
arg stop int 1
arg step int -1
out bool 4 : 1 0 1 0
case bool/7/5::-2
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 5
arg stop none
arg step int -2
out bool 3 : 1 1 0
case bool/7/-3::
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int -3
arg stop none
arg step none
out bool 3 : 0 1 0
case bool/7/:-2:
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start none
arg stop int -2
arg step none
out bool 5 : 0 0 0 1 0
case bool/7/-5:-1:2
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int -5
arg stop int -1
arg step int 2
out bool 2 : 0 0
case bool/7/10:20:
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 10
arg stop int 20
arg step none
out bool 0 :
case bool/7/-20:3:
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int -20
arg stop int 3
arg step none
out bool 3 : 0 0 0
case bool/7/3:3:
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 3
arg stop int 3
arg step none
out bool 0 :
case bool/7/4:2:
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 4
arg stop int 2
arg step none
out bool 0 :
case bool/7/2:4:-1
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 2
arg stop int 4
arg step int -1
out bool 0 :
case bool/7/::3
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start none
arg stop none
arg step int 3
out bool 3 : 0 1 0
case bool/7/6::-3
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 6
arg stop none
arg step int -3
out bool 3 : 0 1 0
case bool/7/20::-1
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 20
arg stop none
arg step int -1
out bool 7 : 0 1 0 1 0 0 0
case bool/7/:-20:-1
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start none
arg stop int -20
arg step int -1
out bool 7 : 0 1 0 1 0 0 0
case bool/7/0:7:7
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 0
arg stop int 7
arg step int 7
out bool 1 : 0
case bool/7/6:0:-7
tol 0
in x bool 7 : 0 0 0 1 0 1 0
arg axis int 0
arg start int 6
arg stop int 0
arg step int -7
out bool 1 : 0
case bool/2x3x4/axis0/1::2
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis int 0
arg start int 1
arg stop none
arg step int 2
out bool 1,3,4 : 1 1 0 1 0 0 0 1 1 0 0 1
case bool/2x3x4/axis1/1::2
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis int 1
arg start int 1
arg stop none
arg step int 2
out bool 2,1,4 : 1 0 0 1 0 0 0 1
case bool/2x3x4/axis2/1::2
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis int 2
arg start int 1
arg stop none
arg step int 2
out bool 2,3,2 : 1 1 0 1 0 0 1 1 0 1 0 1
case bool/2x3x4/axis-1/1::2
tol 0
in x bool 2,3,4 : 1 1 1 1 1 0 0 1 1 0 1 0 1 1 0 1 0 0 0 1 1 0 0 1
arg axis int -1
arg start int 1
arg stop none
arg step int 2
out bool 2,3,2 : 1 1 0 1 0 0 1 1 0 1 0 1
"""
