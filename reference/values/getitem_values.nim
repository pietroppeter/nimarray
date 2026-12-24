## NumPy's values for `getitem`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const getitemCases* = """
nimarray-reference 1
numpy 2.5.5
function getitem
case float64/7/0
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 0
out float64 - : 3fd009f6865ba738
case float64/7/3
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 3
out float64 - : 3ff78ff9f05f2cc6
case float64/7/^1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str ^1
out float64 - : 3fedc2dd6af4dc0c
case float64/7/^7
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str ^7
out float64 - : 3fd009f6865ba738
case float64/7/0..6
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 0..6
out float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/1..3
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 1..3
out float64 3 : bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6
case float64/7/2..2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 2..2
out float64 1 : 3ff1ace5cf649c8e
case float64/7/3..2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 3..2
out float64 0 :
case float64/7/0..^1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 0..^1
out float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/1..^2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 1..^2
out float64 5 : bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c
case float64/7/^3..^1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str ^3..^1
out float64 3 : 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/^7..0
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str ^7..0
out float64 1 : 3fd009f6865ba738
case float64/7/_
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _
out float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/0..6|2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 0..6|2
out float64 4 : 3fd009f6865ba738 3ff1ace5cf649c8e 3fe59ea7f044c510 3fedc2dd6af4dc0c
case float64/7/1..^1|3
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 1..^1|3
out float64 2 : bfeddb1820e4d190 3fe59ea7f044c510
case float64/7/_|2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _|2
out float64 4 : 3fd009f6865ba738 3ff1ace5cf649c8e 3fe59ea7f044c510 3fedc2dd6af4dc0c
case float64/7/_|-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _|-1
out float64 7 : 3fedc2dd6af4dc0c 3feb96e38c11ea5c 3fe59ea7f044c510 3ff78ff9f05f2cc6 3ff1ace5cf649c8e bfeddb1820e4d190 3fd009f6865ba738
case float64/7/_|-3
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _|-3
out float64 3 : 3fedc2dd6af4dc0c 3ff78ff9f05f2cc6 3fd009f6865ba738
case float64/7/^1..0|-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str ^1..0|-1
out float64 7 : 3fedc2dd6af4dc0c 3feb96e38c11ea5c 3fe59ea7f044c510 3ff78ff9f05f2cc6 3ff1ace5cf649c8e bfeddb1820e4d190 3fd009f6865ba738
case float64/7/5..1|-2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 5..1|-2
out float64 3 : 3feb96e38c11ea5c 3ff78ff9f05f2cc6 bfeddb1820e4d190
case float64/7/6..6|-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 6..6|-1
out float64 1 : 3fedc2dd6af4dc0c
case float64/7/2..3|-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 2..3|-1
out float64 0 :
case float64/7/new
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str new
out float64 1,7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/_,new
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _,new
out float64 7,1 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/new,1..2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str new,1..2
out float64 1,2 : bfeddb1820e4d190 3ff1ace5cf649c8e
case float64/7/7..6
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 7..6
out float64 0 :
case float64/7/2.._
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 2.._
out float64 5 : 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/0.._
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 0.._
out float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/^2.._
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str ^2.._
out float64 2 : 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/7.._
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 7.._
out float64 0 :
case float64/7/_..2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _..2
out float64 3 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e
case float64/7/_..^2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _..^2
out float64 6 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c
case float64/7/_..^1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _..^1
out float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/_..-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _..-1
out float64 0 :
case float64/7/_.._
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _.._
out float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
case float64/7/1.._|2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 1.._|2
out float64 3 : bfeddb1820e4d190 3ff78ff9f05f2cc6 3feb96e38c11ea5c
case float64/7/_..5|3
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _..5|3
out float64 2 : 3fd009f6865ba738 3ff78ff9f05f2cc6
case float64/7/_.._|-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _.._|-1
out float64 7 : 3fedc2dd6af4dc0c 3feb96e38c11ea5c 3fe59ea7f044c510 3ff78ff9f05f2cc6 3ff1ace5cf649c8e bfeddb1820e4d190 3fd009f6865ba738
case float64/7/_..3|-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _..3|-1
out float64 4 : 3fedc2dd6af4dc0c 3feb96e38c11ea5c 3fe59ea7f044c510 3ff78ff9f05f2cc6
case float64/7/4.._|-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str 4.._|-1
out float64 5 : 3fe59ea7f044c510 3ff78ff9f05f2cc6 3ff1ace5cf649c8e bfeddb1820e4d190 3fd009f6865ba738
case float64/7/^3.._|-2
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str ^3.._|-2
out float64 3 : 3fe59ea7f044c510 3ff1ace5cf649c8e 3fd009f6865ba738
case float64/7/_..^2|-1
tol 0
in x float64 7 : 3fd009f6865ba738 bfeddb1820e4d190 3ff1ace5cf649c8e 3ff78ff9f05f2cc6 3fe59ea7f044c510 3feb96e38c11ea5c 3fedc2dd6af4dc0c
arg index str _..^2|-1
out float64 2 : 3fedc2dd6af4dc0c 3feb96e38c11ea5c
case float64/3x4/1
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 1
out float64 4 : bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0
case float64/3x4/^1
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str ^1
out float64 4 : 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
case float64/3x4/1,2
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 1,2
out float64 - : bfab569405451440
case float64/3x4/^1,^1
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str ^1,^1
out float64 - : bfc123d7011c3940
case float64/3x4/0..1
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 0..1
out float64 2,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0
case float64/3x4/0..1,1..2
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 0..1,1..2
out float64 2,2 : bff5d2269e422f98 bfcfe85fc8fe9630 bffcaaea38efcce6 bfab569405451440
case float64/3x4/_,0
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _,0
out float64 3 : bffa5e9b42c86428 bfe272e24a18c614 3fe964c5660b8a28
case float64/3x4/0..^1,0
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 0..^1,0
out float64 3 : bffa5e9b42c86428 bfe272e24a18c614 3fe964c5660b8a28
case float64/3x4/1,_
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 1,_
out float64 4 : bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0
case float64/3x4/^1,1..^1
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str ^1,1..^1
out float64 3 : bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
case float64/3x4/_|2,1..^1|2
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _|2,1..^1|2
out float64 2,2 : bff5d2269e422f98 3faf10b35783b7c0 bfcf3903d1f35250 bfc123d7011c3940
case float64/3x4/_|-1,_|-1
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _|-1,_|-1
out float64 3,4 : bfc123d7011c3940 bfea421179a51780 bfcf3903d1f35250 3fe964c5660b8a28 bfc62f5ab0a149b0 bfab569405451440 bffcaaea38efcce6 bfe272e24a18c614 3faf10b35783b7c0 bfcfe85fc8fe9630 bff5d2269e422f98 bffa5e9b42c86428
case float64/3x4/2..0|-1,^1
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 2..0|-1,^1
out float64 3 : bfc123d7011c3940 bfc62f5ab0a149b0 3faf10b35783b7c0
case float64/3x4/_,new
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _,new
out float64 3,1,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
case float64/3x4/new
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str new
out float64 1,3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
case float64/3x4/1,new
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 1,new
out float64 1,4 : bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0
case float64/3x4/_,new,0
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _,new,0
out float64 3,1 : bffa5e9b42c86428 bfe272e24a18c614 3fe964c5660b8a28
case float64/3x4/1..0
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 1..0
out float64 0,4 :
case float64/3x4/_,3..2
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _,3..2
out float64 3,0 :
case float64/3x4/0,0..^1|3
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 0,0..^1|3
out float64 2 : bffa5e9b42c86428 3faf10b35783b7c0
case float64/3x4/_,_
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _,_
out float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
case float64/3x4/1.._
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 1.._
out float64 2,4 : bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
case float64/3x4/_,_..1
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _,_..1
out float64 3,2 : bffa5e9b42c86428 bff5d2269e422f98 bfe272e24a18c614 bffcaaea38efcce6 3fe964c5660b8a28 bfcf3903d1f35250
case float64/3x4/_..^2,2.._
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _..^2,2.._
out float64 2,2 : bfcfe85fc8fe9630 3faf10b35783b7c0 bfab569405451440 bfc62f5ab0a149b0
case float64/3x4/_..1,_
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str _..1,_
out float64 2,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0
case float64/3x4/1.._|-1,_..^2|2
tol 0
in x float64 3,4 : bffa5e9b42c86428 bff5d2269e422f98 bfcfe85fc8fe9630 3faf10b35783b7c0 bfe272e24a18c614 bffcaaea38efcce6 bfab569405451440 bfc62f5ab0a149b0 3fe964c5660b8a28 bfcf3903d1f35250 bfea421179a51780 bfc123d7011c3940
arg index str 1.._|-1,_..^2|2
out float64 2,2 : bfe272e24a18c614 bfab569405451440 bffa5e9b42c86428 bfcfe85fc8fe9630
case float64/2x3x4/1
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str 1
out float64 3,4 : 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
case float64/2x3x4/1,2
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str 1,2
out float64 4 : 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
case float64/2x3x4/1,2,3
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str 1,2,3
out float64 - : 3fed73e5b3473844
case float64/2x3x4/_,_,0
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str _,_,0
out float64 2,3 : bfecc7b906e2df3c 3fead2e48a478f40 bff445c263219f72 3ff3f9e48a87859e bff11ff49305c3b6 3fea13ab1f35c0d8
case float64/2x3x4/_,1
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str _,1
out float64 2,4 : 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c
case float64/2x3x4/^1,_,1..2
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str ^1,_,1..2
out float64 3,2 : bfff74858ce63e86 bfda2bd261f8c0f8 bff74830353d39a6 bff2c6479ba3a8a6 bfe1e03b4d476ac8 3fe64af861c14e20
case float64/2x3x4/0..0,_|2,^1
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str 0..0,_|2,^1
out float64 1,2 : bfea12c4f921cf44 3fe423f01484a07c
case float64/2x3x4/_,new,_,0
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str _,new,_,0
out float64 2,1,3 : bfecc7b906e2df3c 3fead2e48a478f40 bff445c263219f72 3ff3f9e48a87859e bff11ff49305c3b6 3fea13ab1f35c0d8
case float64/2x3x4/1,1..^1,_|-2
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str 1,1..^1,_|-2
out float64 2,2 : 3ffee895116b060c bff74830353d39a6 3fed73e5b3473844 bfe1e03b4d476ac8
case float64/2x3x4/new,_,new
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str new,_,new
out float64 1,2,1,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
case float64/2x3x4/_,^1..0|-1
tol 0
in x float64 2,3,4 : bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844
arg index str _,^1..0|-1
out float64 2,3,4 : bff445c263219f72 bfd26e1f616aa4d0 3ff554fce5fd4262 3fe423f01484a07c 3fead2e48a478f40 3fea0e9f283c2704 3fcf464d6579c970 3fea58053908bfec bfecc7b906e2df3c 3ff0e86f4e8f2b78 3fab069bcb482080 bfea12c4f921cf44 3fea13ab1f35c0d8 bfe1e03b4d476ac8 3fe64af861c14e20 3fed73e5b3473844 bff11ff49305c3b6 bff74830353d39a6 bff2c6479ba3a8a6 3ffee895116b060c 3ff3f9e48a87859e bfff74858ce63e86 bfda2bd261f8c0f8 3ffac62d3ed287f4
case int16/7/0
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 0
out int16 - : 32767
case int16/7/3
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 3
out int16 - : 14
case int16/7/^1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str ^1
out int16 - : 79
case int16/7/^7
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str ^7
out int16 - : 32767
case int16/7/0..6
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 0..6
out int16 7 : 32767 -32768 -47 14 -66 -86 79
case int16/7/1..3
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 1..3
out int16 3 : -32768 -47 14
case int16/7/2..2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 2..2
out int16 1 : -47
case int16/7/3..2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 3..2
out int16 0 :
case int16/7/0..^1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 0..^1
out int16 7 : 32767 -32768 -47 14 -66 -86 79
case int16/7/1..^2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 1..^2
out int16 5 : -32768 -47 14 -66 -86
case int16/7/^3..^1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str ^3..^1
out int16 3 : -66 -86 79
case int16/7/^7..0
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str ^7..0
out int16 1 : 32767
case int16/7/_
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _
out int16 7 : 32767 -32768 -47 14 -66 -86 79
case int16/7/0..6|2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 0..6|2
out int16 4 : 32767 -47 -66 79
case int16/7/1..^1|3
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 1..^1|3
out int16 2 : -32768 -66
case int16/7/_|2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _|2
out int16 4 : 32767 -47 -66 79
case int16/7/_|-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _|-1
out int16 7 : 79 -86 -66 14 -47 -32768 32767
case int16/7/_|-3
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _|-3
out int16 3 : 79 14 32767
case int16/7/^1..0|-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str ^1..0|-1
out int16 7 : 79 -86 -66 14 -47 -32768 32767
case int16/7/5..1|-2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 5..1|-2
out int16 3 : -86 14 -32768
case int16/7/6..6|-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 6..6|-1
out int16 1 : 79
case int16/7/2..3|-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 2..3|-1
out int16 0 :
case int16/7/new
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str new
out int16 1,7 : 32767 -32768 -47 14 -66 -86 79
case int16/7/_,new
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _,new
out int16 7,1 : 32767 -32768 -47 14 -66 -86 79
case int16/7/new,1..2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str new,1..2
out int16 1,2 : -32768 -47
case int16/7/7..6
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 7..6
out int16 0 :
case int16/7/2.._
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 2.._
out int16 5 : -47 14 -66 -86 79
case int16/7/0.._
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 0.._
out int16 7 : 32767 -32768 -47 14 -66 -86 79
case int16/7/^2.._
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str ^2.._
out int16 2 : -86 79
case int16/7/7.._
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 7.._
out int16 0 :
case int16/7/_..2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _..2
out int16 3 : 32767 -32768 -47
case int16/7/_..^2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _..^2
out int16 6 : 32767 -32768 -47 14 -66 -86
case int16/7/_..^1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _..^1
out int16 7 : 32767 -32768 -47 14 -66 -86 79
case int16/7/_..-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _..-1
out int16 0 :
case int16/7/_.._
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _.._
out int16 7 : 32767 -32768 -47 14 -66 -86 79
case int16/7/1.._|2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 1.._|2
out int16 3 : -32768 14 -86
case int16/7/_..5|3
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _..5|3
out int16 2 : 32767 14
case int16/7/_.._|-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _.._|-1
out int16 7 : 79 -86 -66 14 -47 -32768 32767
case int16/7/_..3|-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _..3|-1
out int16 4 : 79 -86 -66 14
case int16/7/4.._|-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str 4.._|-1
out int16 5 : -66 14 -47 -32768 32767
case int16/7/^3.._|-2
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str ^3.._|-2
out int16 3 : -66 -47 32767
case int16/7/_..^2|-1
tol 0
in x int16 7 : 32767 -32768 -47 14 -66 -86 79
arg index str _..^2|-1
out int16 2 : 79 -86
case int16/3x4/1
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 1
out int16 4 : -58 -26 -21 -82
case int16/3x4/^1
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str ^1
out int16 4 : 32 -18 93 -86
case int16/3x4/1,2
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 1,2
out int16 - : -21
case int16/3x4/^1,^1
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str ^1,^1
out int16 - : -86
case int16/3x4/0..1
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 0..1
out int16 2,4 : 32767 -32768 48 64 -58 -26 -21 -82
case int16/3x4/0..1,1..2
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 0..1,1..2
out int16 2,2 : -32768 48 -26 -21
case int16/3x4/_,0
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _,0
out int16 3 : 32767 -58 32
case int16/3x4/0..^1,0
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 0..^1,0
out int16 3 : 32767 -58 32
case int16/3x4/1,_
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 1,_
out int16 4 : -58 -26 -21 -82
case int16/3x4/^1,1..^1
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str ^1,1..^1
out int16 3 : -18 93 -86
case int16/3x4/_|2,1..^1|2
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _|2,1..^1|2
out int16 2,2 : -32768 64 -18 -86
case int16/3x4/_|-1,_|-1
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _|-1,_|-1
out int16 3,4 : -86 93 -18 32 -82 -21 -26 -58 64 48 -32768 32767
case int16/3x4/2..0|-1,^1
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 2..0|-1,^1
out int16 3 : -86 -82 64
case int16/3x4/_,new
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _,new
out int16 3,1,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
case int16/3x4/new
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str new
out int16 1,3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
case int16/3x4/1,new
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 1,new
out int16 1,4 : -58 -26 -21 -82
case int16/3x4/_,new,0
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _,new,0
out int16 3,1 : 32767 -58 32
case int16/3x4/1..0
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 1..0
out int16 0,4 :
case int16/3x4/_,3..2
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _,3..2
out int16 3,0 :
case int16/3x4/0,0..^1|3
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 0,0..^1|3
out int16 2 : 32767 64
case int16/3x4/_,_
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _,_
out int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
case int16/3x4/1.._
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 1.._
out int16 2,4 : -58 -26 -21 -82 32 -18 93 -86
case int16/3x4/_,_..1
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _,_..1
out int16 3,2 : 32767 -32768 -58 -26 32 -18
case int16/3x4/_..^2,2.._
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _..^2,2.._
out int16 2,2 : 48 64 -21 -82
case int16/3x4/_..1,_
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str _..1,_
out int16 2,4 : 32767 -32768 48 64 -58 -26 -21 -82
case int16/3x4/1.._|-1,_..^2|2
tol 0
in x int16 3,4 : 32767 -32768 48 64 -58 -26 -21 -82 32 -18 93 -86
arg index str 1.._|-1,_..^2|2
out int16 2,2 : -58 -21 32767 48
case int16/2x3x4/1
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str 1
out int16 3,4 : -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
case int16/2x3x4/1,2
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str 1,2
out int16 4 : 97 -90 55 -21
case int16/2x3x4/1,2,3
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str 1,2,3
out int16 - : -21
case int16/2x3x4/_,_,0
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str _,_,0
out int16 2,3 : 32767 -30 96 -1 20 97
case int16/2x3x4/_,1
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str _,1
out int16 2,4 : -30 76 -6 88 20 62 -82 7
case int16/2x3x4/^1,_,1..2
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str ^1,_,1..2
out int16 3,2 : -82 62 62 -82 -90 55
case int16/2x3x4/0..0,_|2,^1
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str 0..0,_|2,^1
out int16 1,2 : 78 99
case int16/2x3x4/_,new,_,0
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str _,new,_,0
out int16 2,1,3 : 32767 -30 96 -1 20 97
case int16/2x3x4/1,1..^1,_|-2
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str 1,1..^1,_|-2
out int16 2,2 : 7 62 -21 -90
case int16/2x3x4/new,_,new
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str new,_,new
out int16 1,2,1,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
case int16/2x3x4/_,^1..0|-1
tol 0
in x int16 2,3,4 : 32767 -32768 -52 78 -30 76 -6 88 96 29 22 99 -1 -82 62 -63 20 62 -82 7 97 -90 55 -21
arg index str _,^1..0|-1
out int16 2,3,4 : 96 29 22 99 -30 76 -6 88 32767 -32768 -52 78 97 -90 55 -21 20 62 -82 7 -1 -82 62 -63
case bool/7/0
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 0
out bool - : 0
case bool/7/3
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 3
out bool - : 1
case bool/7/^1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str ^1
out bool - : 0
case bool/7/^7
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str ^7
out bool - : 0
case bool/7/0..6
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 0..6
out bool 7 : 0 1 0 1 0 1 0
case bool/7/1..3
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 1..3
out bool 3 : 1 0 1
case bool/7/2..2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 2..2
out bool 1 : 0
case bool/7/3..2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 3..2
out bool 0 :
case bool/7/0..^1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 0..^1
out bool 7 : 0 1 0 1 0 1 0
case bool/7/1..^2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 1..^2
out bool 5 : 1 0 1 0 1
case bool/7/^3..^1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str ^3..^1
out bool 3 : 0 1 0
case bool/7/^7..0
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str ^7..0
out bool 1 : 0
case bool/7/_
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _
out bool 7 : 0 1 0 1 0 1 0
case bool/7/0..6|2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 0..6|2
out bool 4 : 0 0 0 0
case bool/7/1..^1|3
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 1..^1|3
out bool 2 : 1 0
case bool/7/_|2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _|2
out bool 4 : 0 0 0 0
case bool/7/_|-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _|-1
out bool 7 : 0 1 0 1 0 1 0
case bool/7/_|-3
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _|-3
out bool 3 : 0 1 0
case bool/7/^1..0|-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str ^1..0|-1
out bool 7 : 0 1 0 1 0 1 0
case bool/7/5..1|-2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 5..1|-2
out bool 3 : 1 1 1
case bool/7/6..6|-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 6..6|-1
out bool 1 : 0
case bool/7/2..3|-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 2..3|-1
out bool 0 :
case bool/7/new
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str new
out bool 1,7 : 0 1 0 1 0 1 0
case bool/7/_,new
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _,new
out bool 7,1 : 0 1 0 1 0 1 0
case bool/7/new,1..2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str new,1..2
out bool 1,2 : 1 0
case bool/7/7..6
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 7..6
out bool 0 :
case bool/7/2.._
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 2.._
out bool 5 : 0 1 0 1 0
case bool/7/0.._
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 0.._
out bool 7 : 0 1 0 1 0 1 0
case bool/7/^2.._
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str ^2.._
out bool 2 : 1 0
case bool/7/7.._
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 7.._
out bool 0 :
case bool/7/_..2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _..2
out bool 3 : 0 1 0
case bool/7/_..^2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _..^2
out bool 6 : 0 1 0 1 0 1
case bool/7/_..^1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _..^1
out bool 7 : 0 1 0 1 0 1 0
case bool/7/_..-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _..-1
out bool 0 :
case bool/7/_.._
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _.._
out bool 7 : 0 1 0 1 0 1 0
case bool/7/1.._|2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 1.._|2
out bool 3 : 1 1 1
case bool/7/_..5|3
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _..5|3
out bool 2 : 0 1
case bool/7/_.._|-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _.._|-1
out bool 7 : 0 1 0 1 0 1 0
case bool/7/_..3|-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _..3|-1
out bool 4 : 0 1 0 1
case bool/7/4.._|-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str 4.._|-1
out bool 5 : 0 1 0 1 0
case bool/7/^3.._|-2
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str ^3.._|-2
out bool 3 : 0 0 0
case bool/7/_..^2|-1
tol 0
in x bool 7 : 0 1 0 1 0 1 0
arg index str _..^2|-1
out bool 2 : 0 1
case bool/3x4/1
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 1
out bool 4 : 1 0 1 1
case bool/3x4/^1
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str ^1
out bool 4 : 0 0 1 1
case bool/3x4/1,2
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 1,2
out bool - : 1
case bool/3x4/^1,^1
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str ^1,^1
out bool - : 1
case bool/3x4/0..1
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 0..1
out bool 2,4 : 0 0 0 1 1 0 1 1
case bool/3x4/0..1,1..2
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 0..1,1..2
out bool 2,2 : 0 0 0 1
case bool/3x4/_,0
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _,0
out bool 3 : 0 1 0
case bool/3x4/0..^1,0
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 0..^1,0
out bool 3 : 0 1 0
case bool/3x4/1,_
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 1,_
out bool 4 : 1 0 1 1
case bool/3x4/^1,1..^1
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str ^1,1..^1
out bool 3 : 0 1 1
case bool/3x4/_|2,1..^1|2
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _|2,1..^1|2
out bool 2,2 : 0 1 0 1
case bool/3x4/_|-1,_|-1
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _|-1,_|-1
out bool 3,4 : 1 1 0 0 1 1 0 1 1 0 0 0
case bool/3x4/2..0|-1,^1
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 2..0|-1,^1
out bool 3 : 1 1 1
case bool/3x4/_,new
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _,new
out bool 3,1,4 : 0 0 0 1 1 0 1 1 0 0 1 1
case bool/3x4/new
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str new
out bool 1,3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
case bool/3x4/1,new
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 1,new
out bool 1,4 : 1 0 1 1
case bool/3x4/_,new,0
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _,new,0
out bool 3,1 : 0 1 0
case bool/3x4/1..0
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 1..0
out bool 0,4 :
case bool/3x4/_,3..2
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _,3..2
out bool 3,0 :
case bool/3x4/0,0..^1|3
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 0,0..^1|3
out bool 2 : 0 1
case bool/3x4/_,_
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _,_
out bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
case bool/3x4/1.._
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 1.._
out bool 2,4 : 1 0 1 1 0 0 1 1
case bool/3x4/_,_..1
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _,_..1
out bool 3,2 : 0 0 1 0 0 0
case bool/3x4/_..^2,2.._
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _..^2,2.._
out bool 2,2 : 0 1 1 1
case bool/3x4/_..1,_
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str _..1,_
out bool 2,4 : 0 0 0 1 1 0 1 1
case bool/3x4/1.._|-1,_..^2|2
tol 0
in x bool 3,4 : 0 0 0 1 1 0 1 1 0 0 1 1
arg index str 1.._|-1,_..^2|2
out bool 2,2 : 1 1 0 0
case bool/2x3x4/1
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str 1
out bool 3,4 : 1 0 0 0 1 0 0 1 0 1 0 1
case bool/2x3x4/1,2
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str 1,2
out bool 4 : 0 1 0 1
case bool/2x3x4/1,2,3
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str 1,2,3
out bool - : 1
case bool/2x3x4/_,_,0
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str _,_,0
out bool 2,3 : 0 1 1 1 1 0
case bool/2x3x4/_,1
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str _,1
out bool 2,4 : 1 0 0 1 1 0 0 1
case bool/2x3x4/^1,_,1..2
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str ^1,_,1..2
out bool 3,2 : 0 0 0 0 1 0
case bool/2x3x4/0..0,_|2,^1
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str 0..0,_|2,^1
out bool 1,2 : 1 0
case bool/2x3x4/_,new,_,0
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str _,new,_,0
out bool 2,1,3 : 0 1 1 1 1 0
case bool/2x3x4/1,1..^1,_|-2
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str 1,1..^1,_|-2
out bool 2,2 : 1 0 1 1
case bool/2x3x4/new,_,new
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str new,_,new
out bool 1,2,1,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
case bool/2x3x4/_,^1..0|-1
tol 0
in x bool 2,3,4 : 0 0 1 1 1 0 0 1 1 0 0 0 1 0 0 0 1 0 0 1 0 1 0 1
arg index str _,^1..0|-1
out bool 2,3,4 : 1 0 0 0 1 0 0 1 0 0 1 1 0 1 0 1 1 0 0 1 1 0 0 0
"""
