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
case float64/scalar/a#0
tol 0
in x float64 - : bffe8d23ae31f328
arg index str a
in a bool - : 1
out float64 1 : bffe8d23ae31f328
case int16/scalar/a#0
tol 0
in x int16 - : 32767
arg index str a
in a bool - : 1
out int16 1 : 32767
case bool/scalar/a#0
tol 0
in x bool - : 0
arg index str a
in a bool - : 1
out bool 1 : 0
case float64/scalar/a#1
tol 0
in x float64 - : bffe8d23ae31f328
arg index str a
in a bool - : 0
out float64 0 :
case int16/scalar/a#1
tol 0
in x int16 - : 32767
arg index str a
in a bool - : 0
out int16 0 :
case bool/scalar/a#1
tol 0
in x bool - : 0
arg index str a
in a bool - : 0
out bool 0 :
case float64/7/a#0
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
out float64 6 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48
case int16/7/a#0
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
out int16 6 : 32767 -32768 -75 14 87 -93
case bool/7/a#0
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 1 1 1 1 1 1 0
out bool 6 : 1 0 0 1 1 0
case float64/7/a#1
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
out float64 0 :
case int16/7/a#1
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
out int16 0 :
case bool/7/a#1
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 0 0 0 0 0 0 0
out bool 0 :
case float64/7/a#2
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
out float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
case int16/7/a#2
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
out int16 7 : 32767 -32768 -75 14 87 -93 68
case bool/7/a#2
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a bool 7 : 1 1 1 1 1 1 1
out bool 7 : 1 0 0 1 1 0 1
case float64/7/a#3
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str a
in a int64 4 : 2 0 0 -1
out float64 4 : 3fe50b3895b74858 bfede79c2de2e4a8 bfede79c2de2e4a8 bfd2918dc176a7c8
case int16/7/a#3
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str a
in a int64 4 : 2 0 0 -1
out int16 4 : -75 32767 32767 68
case bool/7/a#3
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 4 : 2 0 0 -1
out bool 4 : 0 1 1 1
case float64/7/a#4
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str a
in a int64 2,2 : 0 1 6 -7
out float64 2,2 : bfede79c2de2e4a8 bff663b2c2e6dd3e bfd2918dc176a7c8 bfede79c2de2e4a8
case int16/7/a#4
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str a
in a int64 2,2 : 0 1 6 -7
out int16 2,2 : 32767 -32768 68 32767
case bool/7/a#4
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 2,2 : 0 1 6 -7
out bool 2,2 : 1 0 1 1
case float64/7/a#5
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str a
in a uint8 2 : 6 1
out float64 2 : bfd2918dc176a7c8 bff663b2c2e6dd3e
case int16/7/a#5
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str a
in a uint8 2 : 6 1
out int16 2 : 68 -32768
case bool/7/a#5
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a uint8 2 : 6 1
out bool 2 : 1 0
case float64/7/a#6
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str a
in a int64 0 :
out float64 0 :
case int16/7/a#6
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str a
in a int64 0 :
out int16 0 :
case bool/7/a#6
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a
in a int64 0 :
out bool 0 :
case float64/7/new,a#7
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str new,a
in a int64 2 : 3 1
out float64 1,2 : bff47d56f3994950 bff663b2c2e6dd3e
case int16/7/new,a#7
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str new,a
in a int64 2 : 3 1
out int16 1,2 : 14 -32768
case bool/7/new,a#7
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str new,a
in a int64 2 : 3 1
out bool 1,2 : 1 0
case float64/7/a,new#8
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
out float64 5,1 : bfede79c2de2e4a8 bff663b2c2e6dd3e bff47d56f3994950 3ff6b22db55464c8 bfd2918dc176a7c8
case int16/7/a,new#8
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
out int16 5,1 : 32767 -32768 14 87 68
case bool/7/a,new#8
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str a,new
in a bool 7 : 1 1 0 1 1 0 1
out bool 5,1 : 1 0 1 1 1
case float64/7/rest,a#9
tol 0
in x float64 7 : bfede79c2de2e4a8 bff663b2c2e6dd3e 3fe50b3895b74858 bff47d56f3994950 3ff6b22db55464c8 bfeccc24b6895e48 bfd2918dc176a7c8
arg index str rest,a
in a int64 2 : 5 5
out float64 2 : bfeccc24b6895e48 bfeccc24b6895e48
case int16/7/rest,a#9
tol 0
in x int16 7 : 32767 -32768 -75 14 87 -93 68
arg index str rest,a
in a int64 2 : 5 5
out int16 2 : -93 -93
case bool/7/rest,a#9
tol 0
in x bool 7 : 1 0 0 1 1 0 1
arg index str rest,a
in a int64 2 : 5 5
out bool 2 : 0 0
case float64/3x4/a#0
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
out float64 8 : 3fe8b79e88adb838 bff80b2b76b01648 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c
case int16/3x4/a#0
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
out int16 8 : 32767 -27 20 -1 100 -96 6 83
case bool/3x4/a#0
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3,4 : 1 0 1 0 0 1 1 1 1 1 1 0
out bool 8 : 0 0 0 1 1 0 0 0
case float64/3x4/a#1
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a
in a bool 3 : 1 1 1
out float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
case int16/3x4/a#1
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a
in a bool 3 : 1 1 1
out int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
case bool/3x4/a#1
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3 : 1 1 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case float64/3x4/_,a#2
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str _,a
in a bool 4 : 1 0 1 1
out float64 3,3 : 3fe8b79e88adb838 bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ffb316a25ea9b8c 3fed71ab1984fcfc
case int16/3x4/_,a#2
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str _,a
in a bool 4 : 1 0 1 1
out int16 3,3 : 32767 -27 -66 -80 -1 100 -96 83 64
case bool/3x4/_,a#2
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a bool 4 : 1 0 1 1
out bool 3,3 : 0 0 0 1 1 1 0 0 0
case float64/3x4/1,a#3
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str 1,a
in a bool 4 : 1 0 1 1
out float64 3 : 3fb37aa61a8283a0 3fd63dd7d1e150e0 3ffaa2bdf20e594c
case int16/3x4/1,a#3
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str 1,a
in a bool 4 : 1 0 1 1
out int16 3 : -80 -1 100
case bool/3x4/1,a#3
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 1,a
in a bool 4 : 1 0 1 1
out bool 3 : 1 1 1
case float64/3x4/a,^1#4
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,^1
in a bool 3 : 1 1 1
out float64 3 : 3fc69d2002ff2f80 3ffaa2bdf20e594c 3fed71ab1984fcfc
case int16/3x4/a,^1#4
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,^1
in a bool 3 : 1 1 1
out int16 3 : -66 100 64
case bool/3x4/a,^1#4
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,^1
in a bool 3 : 1 1 1
out bool 3 : 0 1 0
case float64/3x4/0..1,a#5
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str 0..1,a
in a bool 4 : 1 0 1 1
out float64 2,3 : 3fe8b79e88adb838 bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3fd63dd7d1e150e0 3ffaa2bdf20e594c
case int16/3x4/0..1,a#5
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str 0..1,a
in a bool 4 : 1 0 1 1
out int16 2,3 : 32767 -27 -66 -80 -1 100
case bool/3x4/0..1,a#5
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 0..1,a
in a bool 4 : 1 0 1 1
out bool 2,3 : 0 0 0 1 1 1
case float64/3x4/a,_|2#6
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,_|2
in a bool 3 : 1 1 1
out float64 3,2 : 3fe8b79e88adb838 bff80b2b76b01648 3fb37aa61a8283a0 3fd63dd7d1e150e0 3ff18d59b3d61c7e 3ffb316a25ea9b8c
case int16/3x4/a,_|2#6
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,_|2
in a bool 3 : 1 1 1
out int16 3,2 : 32767 -27 -80 -1 -96 83
case bool/3x4/a,_|2#6
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,_|2
in a bool 3 : 1 1 1
out bool 3,2 : 0 0 1 1 0 0
case float64/3x4/a#7
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
out float64 0 :
case int16/3x4/a#7
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
out int16 0 :
case bool/3x4/a#7
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a bool 3,4 : 0 0 0 0 0 0 0 0 0 0 0 0
out bool 0 :
case float64/3x4/a#8
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a
in a int64 2 : 2 0
out float64 2,4 : 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80
case int16/3x4/a#8
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a
in a int64 2 : 2 0
out int16 2,4 : -96 6 83 64 32767 -32768 -27 -66
case bool/3x4/a#8
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 2 : 2 0
out bool 2,4 : 0 0 0 0 0 0 0 0
case float64/3x4/a#9
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a
in a int64 4 : -1 0 2 2
out float64 4,4 : 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
case int16/3x4/a#9
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a
in a int64 4 : -1 0 2 2
out int16 4,4 : -96 6 83 64 32767 -32768 -27 -66 -96 6 83 64 -96 6 83 64
case bool/3x4/a#9
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a
in a int64 4 : -1 0 2 2
out bool 4,4 : 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
case float64/3x4/_,a#10
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str _,a
in a int64 3 : 3 -4 1
out float64 3,3 : 3fc69d2002ff2f80 3fe8b79e88adb838 bff319249eb3848e 3ffaa2bdf20e594c 3fb37aa61a8283a0 3ff633472cb2a178 3fed71ab1984fcfc 3ff18d59b3d61c7e 3ff50d2a60710866
case int16/3x4/_,a#10
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str _,a
in a int64 3 : 3 -4 1
out int16 3,3 : -66 32767 -32768 100 -80 20 64 -96 6
case bool/3x4/_,a#10
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 3 : 3 -4 1
out bool 3,3 : 0 0 0 1 1 0 0 0 0
case float64/3x4/_|-1,a#11
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str _|-1,a
in a int64 2 : 0 3
out float64 3,2 : 3ff18d59b3d61c7e 3fed71ab1984fcfc 3fb37aa61a8283a0 3ffaa2bdf20e594c 3fe8b79e88adb838 3fc69d2002ff2f80
case int16/3x4/_|-1,a#11
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str _|-1,a
in a int64 2 : 0 3
out int16 3,2 : -96 64 -80 100 32767 -66
case bool/3x4/_|-1,a#11
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _|-1,a
in a int64 2 : 0 3
out bool 3,2 : 0 0 1 1 0 0
case float64/3x4/1,a#12
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str 1,a
in a int64 3 : 3 3 0
out float64 3 : 3ffaa2bdf20e594c 3ffaa2bdf20e594c 3fb37aa61a8283a0
case int16/3x4/1,a#12
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str 1,a
in a int64 3 : 3 3 0
out int16 3 : 100 100 -80
case bool/3x4/1,a#12
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str 1,a
in a int64 3 : 3 3 0
out bool 3 : 1 1 1
case float64/3x4/a,2#13
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,2
in a int64 2 : 2 -1
out float64 2 : 3ffb316a25ea9b8c 3ffb316a25ea9b8c
case int16/3x4/a,2#13
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,2
in a int64 2 : 2 -1
out int16 2 : 83 83
case bool/3x4/a,2#13
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,2
in a int64 2 : 2 -1
out bool 2 : 0 0
case float64/3x4/a,1..2#14
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,1..2
in a int64 2 : 1 0
out float64 2,2 : 3ff633472cb2a178 3fd63dd7d1e150e0 bff319249eb3848e bff80b2b76b01648
case int16/3x4/a,1..2#14
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,1..2
in a int64 2 : 1 0
out int16 2,2 : 20 -1 -32768 -27
case bool/3x4/a,1..2#14
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,1..2
in a int64 2 : 1 0
out bool 2,2 : 0 1 0 0
case float64/3x4/_,a#15
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str _,a
in a int64 2,2 : 0 1 2 3
out float64 3,2,2 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
case int16/3x4/_,a#15
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str _,a
in a int64 2,2 : 0 1 2 3
out int16 3,2,2 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
case bool/3x4/_,a#15
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str _,a
in a int64 2,2 : 0 1 2 3
out bool 3,2,2 : 0 0 0 0 1 0 1 1 0 0 0 0
case float64/3x4/a,b#16
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
out float64 3 : bff319249eb3848e 3fed71ab1984fcfc 3fb37aa61a8283a0
case int16/3x4/a,b#16
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
out int16 3 : -32768 64 -80
case bool/3x4/a,b#16
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 3 : 0 2 1
in b int64 3 : 1 -1 0
out bool 3 : 0 0 1
case float64/3x4/a,b#17
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
out float64 2,2 : bff319249eb3848e 3fc69d2002ff2f80 3ff50d2a60710866 3fed71ab1984fcfc
case int16/3x4/a,b#17
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
out int16 2,2 : -32768 -66 6 64
case bool/3x4/a,b#17
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 2,1 : 0 -1
in b int64 2 : 1 3
out bool 2,2 : 0 0 0 0
case float64/3x4/a,b#18
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
out float64 4 : 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
case int16/3x4/a,b#18
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
out int16 4 : -96 6 83 64
case bool/3x4/a,b#18
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b
in a int64 1 : 2
in b int64 4 : 0 1 2 3
out bool 4 : 0 0 0 0
case float64/3x4/b,a#19
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
out float64 2 : 3ff18d59b3d61c7e 3ff50d2a60710866
case int16/3x4/b,a#19
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
out int16 2 : -96 6
case bool/3x4/b,a#19
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str b,a
in a int64 2 : 0 1
in b int64 2 : 2 2
out bool 2 : 0 0
case float64/3x4/a,b,new#20
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
out float64 2,1 : bff319249eb3848e 3fed71ab1984fcfc
case int16/3x4/a,b,new#20
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
out int16 2,1 : -32768 64
case bool/3x4/a,b,new#20
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,b,new
in a int64 2 : 0 2
in b int64 2 : 1 3
out bool 2,1 : 0 0
case float64/3x4/rest,a#21
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str rest,a
in a int64 2 : 1 2
out float64 3,2 : bff319249eb3848e bff80b2b76b01648 3ff633472cb2a178 3fd63dd7d1e150e0 3ff50d2a60710866 3ffb316a25ea9b8c
case int16/3x4/rest,a#21
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str rest,a
in a int64 2 : 1 2
out int16 3,2 : -32768 -27 20 -1 6 83
case bool/3x4/rest,a#21
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str rest,a
in a int64 2 : 1 2
out bool 3,2 : 0 0 0 1 0 0
case float64/3x4/a,rest#22
tol 0
in x float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
arg index str a,rest
in a bool 3 : 1 1 1
out float64 3,4 : 3fe8b79e88adb838 bff319249eb3848e bff80b2b76b01648 3fc69d2002ff2f80 3fb37aa61a8283a0 3ff633472cb2a178 3fd63dd7d1e150e0 3ffaa2bdf20e594c 3ff18d59b3d61c7e 3ff50d2a60710866 3ffb316a25ea9b8c 3fed71ab1984fcfc
case int16/3x4/a,rest#22
tol 0
in x int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
arg index str a,rest
in a bool 3 : 1 1 1
out int16 3,4 : 32767 -32768 -27 -66 -80 20 -1 100 -96 6 83 64
case bool/3x4/a,rest#22
tol 0
in x bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
arg index str a,rest
in a bool 3 : 1 1 1
out bool 3,4 : 0 0 0 0 1 0 1 1 0 0 0 0
case float64/2x3x4/a#0
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
out float64 12 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e bfea1fb0e75b7e38 3fe2c18d44666d3c bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3faf978a27242080
case int16/2x3x4/a#0
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
out int16 12 : 32767 -32768 76 -5 88 73 4 -8 -43 -17 97 -14
case bool/2x3x4/a#0
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3,4 : 1 1 0 1 1 0 0 0 0 0 1 1 1 0 0 1 1 1 1 0 0 0 0 1
out bool 12 : 0 1 0 1 1 1 1 0 0 0 1 1
case float64/2x3x4/a#1
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
out float64 2,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c
case int16/2x3x4/a#1
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
out int16 2,4 : 32767 -32768 1 76 4 -90 99 -8
case bool/2x3x4/a#1
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a bool 2,3 : 1 0 0 1 0 0
out bool 2,4 : 0 1 0 0 1 1 0 0
case float64/2x3x4/_,a#2
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
out float64 2,5 : bfea1fb0e75b7e38 3fe2c18d44666d3c bfe5cbac561fe7a0 bfdb4a5f770fd038 bffe05aff6bab4a0 bfe777cad979d55c bff55b19c63ecd7e bfeaa1042abe1698 3ff6852d5ef72e08 3ff37db42c0e5c30
case int16/2x3x4/_,a#2
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
out int16 2,5 : 76 -5 -71 -84 46 -8 -43 97 36 -47
case bool/2x3x4/_,a#2
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
out bool 2,5 : 0 1 0 1 1 0 0 1 1 1
case float64/2x3x4/1,a#3
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
out float64 5 : bfe777cad979d55c bff55b19c63ecd7e bfeaa1042abe1698 3ff6852d5ef72e08 3ff37db42c0e5c30
case int16/2x3x4/1,a#3
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
out int16 5 : -8 -43 97 36 -47
case bool/2x3x4/1,a#3
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,a
in a bool 3,4 : 0 0 0 1 1 0 1 0 1 1 0 0
out bool 5 : 0 0 1 1 1
case float64/2x3x4/a,0#4
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
out float64 2 : 3ff96f1fdb0f60b4 3fb6d1270bde1280
case int16/2x3x4/a,0#4
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
out int16 2 : 32767 4
case bool/2x3x4/a,0#4
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,0
in a bool 2,3 : 1 0 0 1 0 0
out bool 2 : 0 1
case float64/2x3x4/_,a#5
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str _,a
in a bool 3 : 0 1 0
out float64 2,1,4 : 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa
case int16/2x3x4/_,a#5
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str _,a
in a bool 3 : 0 1 0
out int16 2,1,4 : -5 75 -71 -20 -43 -17 97 77
case bool/2x3x4/_,a#5
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a bool 3 : 0 1 0
out bool 2,1,4 : 1 1 0 1 0 0 1 1
case float64/2x3x4/_,a,1..2#6
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str _,a,1..2
in a bool 3 : 0 1 0
out float64 2,1,2 : 3ff9dc53f1ae21be bfe5cbac561fe7a0 bff713607d62505c bfeaa1042abe1698
case int16/2x3x4/_,a,1..2#6
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str _,a,1..2
in a bool 3 : 0 1 0
out int16 2,1,2 : 75 -71 -17 97
case bool/2x3x4/_,a,1..2#6
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,1..2
in a bool 3 : 0 1 0
out bool 2,1,2 : 1 0 0 1
case float64/2x3x4/rest,a#7
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str rest,a
in a bool 4 : 0 1 0 0
out float64 2,3,1 : 3ff612cbcafe2a2e 3ff9dc53f1ae21be bffe05aff6bab4a0 3ff2781a2007543c bff713607d62505c 3ff37db42c0e5c30
case int16/2x3x4/rest,a#7
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str rest,a
in a bool 4 : 0 1 0 0
out int16 2,3,1 : -32768 75 46 -90 -17 -47
case bool/2x3x4/rest,a#7
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a bool 4 : 0 1 0 0
out bool 2,3,1 : 1 1 1 1 0 1
case float64/2x3x4/a#8
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str a
in a int64 3 : 1 0 1
out float64 3,3,4 : 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
case int16/2x3x4/a#8
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str a
in a int64 3 : 1 0 1
out int16 3,3,4 : 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
case bool/2x3x4/a#8
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a
in a int64 3 : 1 0 1
out bool 3,3,4 : 1 1 0 0 0 0 1 1 1 1 0 1 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case float64/2x3x4/_,a#9
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str _,a
in a int64 2 : 2 -3
out float64 2,2,4 : bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c
case int16/2x3x4/_,a#9
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str _,a
in a int64 2 : 2 -3
out int16 2,2,4 : -84 46 88 73 32767 -32768 1 76 36 -47 33 -14 4 -90 99 -8
case bool/2x3x4/_,a#9
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a
in a int64 2 : 2 -3
out bool 2,2,4 : 1 1 1 1 0 1 0 0 1 1 0 1 1 1 0 0
case float64/2x3x4/rest,a#10
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str rest,a
in a int64 2 : 3 0
out float64 2,3,2 : bfea1fb0e75b7e38 3ff96f1fdb0f60b4 bfff933d7d6b54a4 3fe2c18d44666d3c 3ff4e222c5f1b404 bfdb4a5f770fd038 bfe777cad979d55c 3fb6d1270bde1280 3fffc003e0ce64fa bff55b19c63ecd7e 3faf978a27242080 3ff6852d5ef72e08
case int16/2x3x4/rest,a#10
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str rest,a
in a int64 2 : 3 0
out int16 2,3,2 : 76 32767 -20 -5 73 -84 -8 4 77 -43 -14 36
case bool/2x3x4/rest,a#10
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,a
in a int64 2 : 3 0
out bool 2,3,2 : 0 0 1 1 1 1 0 1 1 0 1 1
case float64/2x3x4/a,b#11
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
out float64 2,4 : bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
case int16/2x3x4/a,b#11
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
out int16 2,4 : -84 46 88 73 36 -47 33 -14
case bool/2x3x4/a,b#11
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b
in a int64 2 : 0 1
in b int64 2 : 2 -1
out bool 2,4 : 1 1 1 1 1 1 0 1
case float64/2x3x4/_,a,b#12
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
out float64 2,3 : bfea1fb0e75b7e38 bfed4055567e29bc bfdb4a5f770fd038 bfe777cad979d55c bfbc80e62e2a1480 3ff6852d5ef72e08
case int16/2x3x4/_,a,b#12
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
out int16 2,3 : 76 88 -84 -8 33 36
case bool/2x3x4/_,a,b#12
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,b
in a int64 3 : 0 2 2
in b int64 3 : 3 -2 0
out bool 2,3 : 0 1 1 0 0 1
case float64/2x3x4/1,a,b#13
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
out float64 2 : bfe777cad979d55c 3faf978a27242080
case int16/2x3x4/1,a,b#13
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
out int16 2 : -8 -14
case bool/2x3x4/1,a,b#13
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,a,b
in a int64 2 : 0 2
in b int64 2 : 3 3
out bool 2 : 0 1
case float64/2x3x4/_,a,^1#14
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str _,a,^1
in a int64 2 : 2 0
out float64 2,2 : 3ff4e222c5f1b404 bfea1fb0e75b7e38 3faf978a27242080 bfe777cad979d55c
case int16/2x3x4/_,a,^1#14
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str _,a,^1
in a int64 2 : 2 0
out int16 2,2 : 73 76 -14 -8
case bool/2x3x4/_,a,^1#14
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,a,^1
in a int64 2 : 2 0
out bool 2,2 : 1 0 1 0
case float64/2x3x4/0..0,a,b#15
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
out float64 1,2,2 : 3fe2c18d44666d3c 3fe2c18d44666d3c bfff933d7d6b54a4 bfff933d7d6b54a4
case int16/2x3x4/0..0,a,b#15
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
out int16 1,2,2 : -5 -5 -20 -20
case bool/2x3x4/0..0,a,b#15
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0..0,a,b
in a int64 2 : 1 1
in b int64 2,1 : 0 3
out bool 1,2,2 : 1 1 1 1
case float64/2x3x4/a,b,_|-1#16
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
out float64 2,4 : bfe777cad979d55c 3fff3c7e54aa57e6 3ff2781a2007543c 3fb6d1270bde1280 3ff4e222c5f1b404 bfed4055567e29bc bffe05aff6bab4a0 bfdb4a5f770fd038
case int16/2x3x4/a,b,_|-1#16
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
out int16 2,4 : -8 99 -90 4 73 88 46 -84
case bool/2x3x4/a,b,_|-1#16
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str a,b,_|-1
in a int64 2 : 1 0
in b int64 2 : 0 2
out bool 2,4 : 0 0 1 1 1 1 1 1
case float64/2x3x4/rest,1,a#17
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str rest,1,a
in a int64 2 : 0 3
out float64 2,2 : 3fe2c18d44666d3c bfff933d7d6b54a4 bff55b19c63ecd7e 3fffc003e0ce64fa
case int16/2x3x4/rest,1,a#17
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str rest,1,a
in a int64 2 : 0 3
out int16 2,2 : -5 -20 -43 77
case bool/2x3x4/rest,1,a#17
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,1,a
in a int64 2 : 0 3
out bool 2,2 : 1 1 0 1
case float64/2x3x4/rest#18
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str rest
out float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
case int16/2x3x4/rest#18
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str rest
out int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
case bool/2x3x4/rest#18
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest
out bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case float64/2x3x4/rest,0#19
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str rest,0
out float64 2,3 : 3ff96f1fdb0f60b4 3fe2c18d44666d3c bfdb4a5f770fd038 3fb6d1270bde1280 bff55b19c63ecd7e 3ff6852d5ef72e08
case int16/2x3x4/rest,0#19
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str rest,0
out int16 2,3 : 32767 -5 -84 4 -43 36
case bool/2x3x4/rest,0#19
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,0
out bool 2,3 : 0 1 1 1 0 1
case float64/2x3x4/0,rest,^1#20
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str 0,rest,^1
out float64 3 : bfea1fb0e75b7e38 bfff933d7d6b54a4 3ff4e222c5f1b404
case int16/2x3x4/0,rest,^1#20
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str 0,rest,^1
out int16 3 : 76 -20 73
case bool/2x3x4/0,rest,^1#20
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 0,rest,^1
out bool 3 : 0 1 1
case float64/2x3x4/rest,new#21
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str rest,new
out float64 2,3,4,1 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
case int16/2x3x4/rest,new#21
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str rest,new
out int16 2,3,4,1 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
case bool/2x3x4/rest,new#21
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str rest,new
out bool 2,3,4,1 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
case float64/2x3x4/1,rest#22
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str 1,rest
out float64 3,4 : 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
case int16/2x3x4/1,rest#22
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str 1,rest
out int16 3,4 : 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
case bool/2x3x4/1,rest#22
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str 1,rest
out bool 3,4 : 1 1 0 0 0 0 1 1 1 1 0 1
case float64/2x3x4/_,1,2,rest#23
tol 0
in x float64 2,3,4 : 3ff96f1fdb0f60b4 3ff612cbcafe2a2e 3ff922278f8449b8 bfea1fb0e75b7e38 3fe2c18d44666d3c 3ff9dc53f1ae21be bfe5cbac561fe7a0 bfff933d7d6b54a4 bfdb4a5f770fd038 bffe05aff6bab4a0 bfed4055567e29bc 3ff4e222c5f1b404 3fb6d1270bde1280 3ff2781a2007543c 3fff3c7e54aa57e6 bfe777cad979d55c bff55b19c63ecd7e bff713607d62505c bfeaa1042abe1698 3fffc003e0ce64fa 3ff6852d5ef72e08 3ff37db42c0e5c30 bfbc80e62e2a1480 3faf978a27242080
arg index str _,1,2,rest
out float64 2 : bfe5cbac561fe7a0 bfeaa1042abe1698
case int16/2x3x4/_,1,2,rest#23
tol 0
in x int16 2,3,4 : 32767 -32768 1 76 -5 75 -71 -20 -84 46 88 73 4 -90 99 -8 -43 -17 97 77 36 -47 33 -14
arg index str _,1,2,rest
out int16 2 : -71 97
case bool/2x3x4/_,1,2,rest#23
tol 0
in x bool 2,3,4 : 0 1 0 0 1 1 0 1 1 1 1 1 1 1 0 0 0 0 1 1 1 1 0 1
arg index str _,1,2,rest
out bool 2 : 0 1
case complex128/3x4/_,1
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str _,1
out complex128 3 : 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fe9a315a6c5cabc 3ffa7e69a802da04
case complex128/3x4/1
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 1
out complex128 4 : 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c
case complex128/3x4/_|-1,_|2
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str _|-1,_|2
out complex128 3,2 : bfff971de15a2810 bff1ac7825631ea0 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3fff0380d523151a bfe8fcddeab5069c 3fd36238b7a70a50 bfea7bff18446804 bff439a4e199abe6 bfceecfc02d08ee0 3fe5b803f8d8817c bffa80de59fcb540
case complex128/3x4/^1,0
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str ^1,0
out complex128 - : bfff971de15a2810 bff1ac7825631ea0
case complex128/3x4/0,1..2
tol 0
in x complex128 3,4 : bff439a4e199abe6 bfceecfc02d08ee0 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540 bffec34a412bab28 bfe2c67cc57f5e20 3fff0380d523151a bfe8fcddeab5069c 3fee4e33bd8043a4 3fbcbd8ab0bf0b00 3fd36238b7a70a50 bfea7bff18446804 3ff7e137e58624d4 3fff4fec2a19619c bfff971de15a2810 bff1ac7825631ea0 3fe9a315a6c5cabc 3ffa7e69a802da04 bfee4bceb7a2aa0c bfccf34b8bc0cb30 3ff2e63c5506c6ac 3fdb6288f8edeaa8
arg index str 0,1..2
out complex128 2 : 3ff7e9cb0e76bd0c 3ff3426ae2981ec6 3fe5b803f8d8817c bffa80de59fcb540
case complex64/3x4/_,1
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str _,1
out complex64 3 : 3fc0f64e bfa6164d 3fb76861 bf7af12f bf8da10c bfbe1633
case complex64/3x4/1
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 1
out complex64 4 : 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246
case complex64/3x4/_|-1,_|2
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str _|-1,_|2
out complex64 3,2 : 3eb4b6ca bee408f0 3efeba2a 3e5bba0c 3ff3f099 bcc0bb5e bfdc2314 bfc148e0 bd6fe614 bfe8fa4f 3f13ea0a 3f4effdd
case complex64/3x4/^1,0
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str ^1,0
out complex64 - : 3eb4b6ca bee408f0
case complex64/3x4/0,1..2
tol 0
in x complex64 3,4 : bd6fe614 bfe8fa4f 3fc0f64e bfa6164d 3f13ea0a 3f4effdd bffe0346 bf459c5a 3ff3f099 bcc0bb5e 3fb76861 bf7af12f bfdc2314 bfc148e0 bf619fc7 3ea32246 3eb4b6ca bee408f0 bf8da10c bfbe1633 3efeba2a 3e5bba0c bec92707 bd5d5990
arg index str 0,1..2
out complex64 2 : 3fc0f64e bfa6164d 3f13ea0a 3f4effdd
"""
