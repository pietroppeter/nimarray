## NumPy's values for `arange`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const arangeCases* = """
nimarray-reference 1
numpy 2.5.5
function arange
case int64/0:5:1
tol 0
arg start int 0
arg stop int 5
arg step int 1
out int64 5 : 0 1 2 3 4
case int8/0:5:1
tol 0
arg start int 0
arg stop int 5
arg step int 1
arg dtype str int8
out int8 5 : 0 1 2 3 4
case uint8/0:5:1
tol 0
arg start int 0
arg stop int 5
arg step int 1
arg dtype str uint8
out uint8 5 : 0 1 2 3 4
case float32/0:5:1
tol 0
arg start int 0
arg stop int 5
arg step int 1
arg dtype str float32
out float32 5 : 00000000 3f800000 40000000 40400000 40800000
case float64/0:5:1
tol 0
arg start int 0
arg stop int 5
arg step int 1
arg dtype str float64
out float64 5 : 0000000000000000 3ff0000000000000 4000000000000000 4008000000000000 4010000000000000
case int64/2:11:3
tol 0
arg start int 2
arg stop int 11
arg step int 3
out int64 3 : 2 5 8
case int8/2:11:3
tol 0
arg start int 2
arg stop int 11
arg step int 3
arg dtype str int8
out int8 3 : 2 5 8
case uint8/2:11:3
tol 0
arg start int 2
arg stop int 11
arg step int 3
arg dtype str uint8
out uint8 3 : 2 5 8
case float32/2:11:3
tol 0
arg start int 2
arg stop int 11
arg step int 3
arg dtype str float32
out float32 3 : 40000000 40a00000 41000000
case float64/2:11:3
tol 0
arg start int 2
arg stop int 11
arg step int 3
arg dtype str float64
out float64 3 : 4000000000000000 4014000000000000 4020000000000000
case int64/5:0:-1
tol 0
arg start int 5
arg stop int 0
arg step int -1
out int64 5 : 5 4 3 2 1
case int8/5:0:-1
tol 0
arg start int 5
arg stop int 0
arg step int -1
arg dtype str int8
out int8 5 : 5 4 3 2 1
case uint8/5:0:-1
tol 0
arg start int 5
arg stop int 0
arg step int -1
arg dtype str uint8
out uint8 5 : 5 4 3 2 1
case float32/5:0:-1
tol 0
arg start int 5
arg stop int 0
arg step int -1
arg dtype str float32
out float32 5 : 40a00000 40800000 40400000 40000000 3f800000
case float64/5:0:-1
tol 0
arg start int 5
arg stop int 0
arg step int -1
arg dtype str float64
out float64 5 : 4014000000000000 4010000000000000 4008000000000000 4000000000000000 3ff0000000000000
case int64/10:-10:-3
tol 0
arg start int 10
arg stop int -10
arg step int -3
out int64 7 : 10 7 4 1 -2 -5 -8
case int8/10:-10:-3
tol 0
arg start int 10
arg stop int -10
arg step int -3
arg dtype str int8
out int8 7 : 10 7 4 1 -2 -5 -8
case float32/10:-10:-3
tol 0
arg start int 10
arg stop int -10
arg step int -3
arg dtype str float32
out float32 7 : 41200000 40e00000 40800000 3f800000 c0000000 c0a00000 c1000000
case float64/10:-10:-3
tol 0
arg start int 10
arg stop int -10
arg step int -3
arg dtype str float64
out float64 7 : 4024000000000000 401c000000000000 4010000000000000 3ff0000000000000 c000000000000000 c014000000000000 c020000000000000
case int64/0:0:1
tol 0
arg start int 0
arg stop int 0
arg step int 1
out int64 0 :
case int8/0:0:1
tol 0
arg start int 0
arg stop int 0
arg step int 1
arg dtype str int8
out int8 0 :
case uint8/0:0:1
tol 0
arg start int 0
arg stop int 0
arg step int 1
arg dtype str uint8
out uint8 0 :
case float32/0:0:1
tol 0
arg start int 0
arg stop int 0
arg step int 1
arg dtype str float32
out float32 0 :
case float64/0:0:1
tol 0
arg start int 0
arg stop int 0
arg step int 1
arg dtype str float64
out float64 0 :
case int64/3:1:1
tol 0
arg start int 3
arg stop int 1
arg step int 1
out int64 0 :
case int8/3:1:1
tol 0
arg start int 3
arg stop int 1
arg step int 1
arg dtype str int8
out int8 0 :
case uint8/3:1:1
tol 0
arg start int 3
arg stop int 1
arg step int 1
arg dtype str uint8
out uint8 0 :
case float32/3:1:1
tol 0
arg start int 3
arg stop int 1
arg step int 1
arg dtype str float32
out float32 0 :
case float64/3:1:1
tol 0
arg start int 3
arg stop int 1
arg step int 1
arg dtype str float64
out float64 0 :
case int64/-4:4:2
tol 0
arg start int -4
arg stop int 4
arg step int 2
out int64 4 : -4 -2 0 2
case int8/-4:4:2
tol 0
arg start int -4
arg stop int 4
arg step int 2
arg dtype str int8
out int8 4 : -4 -2 0 2
case float32/-4:4:2
tol 0
arg start int -4
arg stop int 4
arg step int 2
arg dtype str float32
out float32 4 : c0800000 c0000000 00000000 40000000
case float64/-4:4:2
tol 0
arg start int -4
arg stop int 4
arg step int 2
arg dtype str float64
out float64 4 : c010000000000000 c000000000000000 0000000000000000 4000000000000000
case int64/0:100:7
tol 0
arg start int 0
arg stop int 100
arg step int 7
out int64 15 : 0 7 14 21 28 35 42 49 56 63 70 77 84 91 98
case int8/0:100:7
tol 0
arg start int 0
arg stop int 100
arg step int 7
arg dtype str int8
out int8 15 : 0 7 14 21 28 35 42 49 56 63 70 77 84 91 98
case uint8/0:100:7
tol 0
arg start int 0
arg stop int 100
arg step int 7
arg dtype str uint8
out uint8 15 : 0 7 14 21 28 35 42 49 56 63 70 77 84 91 98
case float32/0:100:7
tol 0
arg start int 0
arg stop int 100
arg step int 7
arg dtype str float32
out float32 15 : 00000000 40e00000 41600000 41a80000 41e00000 420c0000 42280000 42440000 42600000 427c0000 428c0000 429a0000 42a80000 42b60000 42c40000
case float64/0:100:7
tol 0
arg start int 0
arg stop int 100
arg step int 7
arg dtype str float64
out float64 15 : 0000000000000000 401c000000000000 402c000000000000 4035000000000000 403c000000000000 4041800000000000 4045000000000000 4048800000000000 404c000000000000 404f800000000000 4051800000000000 4053400000000000 4055000000000000 4056c00000000000 4058800000000000
case float64/0.0:1.0:0.1
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg step float 3fb999999999999a
out float64 10 : 0000000000000000 3fb999999999999a 3fc999999999999a 3fd3333333333334 3fd999999999999a 3fe0000000000000 3fe3333333333334 3fe6666666666667 3fe999999999999a 3feccccccccccccd
case float32/0.0:1.0:0.1
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg step float 3fb999999999999a
arg dtype str float32
out float32 10 : 00000000 3dcccccd 3e4ccccd 3e99999a 3ecccccd 3f000000 3f19999a 3f333333 3f4ccccd 3f666667
case float64/1.0:2.0:0.1
tol 0
arg start float 3ff0000000000000
arg stop float 4000000000000000
arg step float 3fb999999999999a
out float64 10 : 3ff0000000000000 3ff199999999999a 3ff3333333333334 3ff4ccccccccccce 3ff6666666666668 3ff8000000000002 3ff999999999999c 3ffb333333333336 3ffcccccccccccd0 3ffe66666666666a
case float32/1.0:2.0:0.1
tol 0
arg start float 3ff0000000000000
arg stop float 4000000000000000
arg step float 3fb999999999999a
arg dtype str float32
out float32 10 : 3f800000 3f8ccccd 3f99999a 3fa66667 3fb33334 3fc00001 3fccccce 3fd9999b 3fe66668 3ff33335
case float64/0.0:1.0:0.25
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg step float 3fd0000000000000
out float64 4 : 0000000000000000 3fd0000000000000 3fe0000000000000 3fe8000000000000
case float32/0.0:1.0:0.25
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg step float 3fd0000000000000
arg dtype str float32
out float32 4 : 00000000 3e800000 3f000000 3f400000
case float64/1.0:0.0:-0.3
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg step float bfd3333333333333
out float64 4 : 3ff0000000000000 3fe6666666666666 3fd9999999999998 3fb9999999999990
case float32/1.0:0.0:-0.3
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg step float bfd3333333333333
arg dtype str float32
out float32 4 : 3f800000 3f333333 3ecccccc 3dccccc8
case float64/0.5:10.0:1.5
tol 0
arg start float 3fe0000000000000
arg stop float 4024000000000000
arg step float 3ff8000000000000
out float64 7 : 3fe0000000000000 4000000000000000 400c000000000000 4014000000000000 401a000000000000 4020000000000000 4023000000000000
case float32/0.5:10.0:1.5
tol 0
arg start float 3fe0000000000000
arg stop float 4024000000000000
arg step float 3ff8000000000000
arg dtype str float32
out float32 7 : 3f000000 40000000 40600000 40a00000 40d00000 41000000 41180000
case float64/-1.0:1.0:0.3333333333333333
tol 0
arg start float bff0000000000000
arg stop float 3ff0000000000000
arg step float 3fd5555555555555
out float64 6 : bff0000000000000 bfe5555555555556 bfd5555555555558 bcb0000000000000 3fd5555555555550 3fe5555555555552
case float32/-1.0:1.0:0.3333333333333333
tol 0
arg start float bff0000000000000
arg stop float 3ff0000000000000
arg step float 3fd5555555555555
arg dtype str float32
out float32 6 : bf800000 bf2aaaab beaaaaac b3800000 3eaaaaa8 3f2aaaa8
case float64/0.0:0.0:0.5
tol 0
arg start float 0000000000000000
arg stop float 0000000000000000
arg step float 3fe0000000000000
out float64 0 :
case float32/0.0:0.0:0.5
tol 0
arg start float 0000000000000000
arg stop float 0000000000000000
arg step float 3fe0000000000000
arg dtype str float32
out float32 0 :
case float64/1000000.0:1000001.0:0.1
tol 0
arg start float 412e848000000000
arg stop float 412e848200000000
arg step float 3fb999999999999a
out float64 10 : 412e848000000000 412e848033333333 412e848066666666 412e848099999999 412e8480cccccccc 412e8480ffffffff 412e848133333332 412e848166666665 412e848199999998 412e8481cccccccb
case float32/1000000.0:1000001.0:0.1
tol 0
arg start float 412e848000000000
arg stop float 412e848200000000
arg step float 3fb999999999999a
arg dtype str float32
out float32 10 : 49742400 49742402 49742404 49742406 49742408 4974240a 4974240c 4974240e 49742410 49742412
case float64/0.1:0.7:0.1
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg step float 3fb999999999999a
out float64 6 : 3fb999999999999a 3fc999999999999a 3fd3333333333334 3fd999999999999a 3fe0000000000000 3fe3333333333333
case float32/0.1:0.7:0.1
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg step float 3fb999999999999a
arg dtype str float32
out float32 6 : 3dcccccd 3e4ccccd 3e99999a 3ecccccd 3f000000 3f19999a
case float64/3.0:3.5:1.0
tol 0
arg start float 4008000000000000
arg stop float 400c000000000000
arg step float 3ff0000000000000
out float64 1 : 4008000000000000
case float32/3.0:3.5:1.0
tol 0
arg start float 4008000000000000
arg stop float 400c000000000000
arg step float 3ff0000000000000
arg dtype str float32
out float32 1 : 40400000
"""
