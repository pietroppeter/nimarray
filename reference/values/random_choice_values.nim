## NumPy's values for `random_choice`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const randomChoiceCases* = """
nimarray-reference 1
numpy 2.5.5
function random_choice
case 0/n10/6
tol 0
in seed uint32 - : 0
arg a int 10
arg size ints 6
arg replace bool 1
out int64 6 : 5 0 3 3 7 9
case 0/n10/one
tol 0
in seed uint32 - : 0
arg a int 10
arg size none
arg replace bool 1
out int64 - : 5
case 0/n10/2x3
tol 0
in seed uint32 - : 0
arg a int 10
arg size ints 2,3
arg replace bool 1
out int64 2,3 : 5 0 3 3 7 9
case 0/n10/6/apart
tol 0
in seed uint32 - : 0
arg a int 10
arg size ints 6
arg replace bool 0
out int64 6 : 2 8 4 9 1 6
case 0/n10/10/apart
tol 0
in seed uint32 - : 0
arg a int 10
arg size ints 10
arg replace bool 0
out int64 10 : 2 8 4 9 1 6 7 3 0 5
case 0/n10/one/apart
tol 0
in seed uint32 - : 0
arg a int 10
arg size none
arg replace bool 0
out int64 - : 2
case 0/n5/p/8
tol 0
in seed uint32 - : 0
arg a int 5
arg size ints 8
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 8 : 2 3 3 2 2 3 2 4
case 0/n5/p/one
tol 0
in seed uint32 - : 0
arg a int 5
arg size none
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 - : 2
case 0/n3/p-with-zero/8
tol 0
in seed uint32 - : 0
arg a int 3
arg size ints 8
arg replace bool 1
in p float64 3 : 3fe0000000000000 0000000000000000 3fe0000000000000
out int64 8 : 2 2 2 2 0 2 0 2
case 0/n5/p/4/apart
tol 0
in seed uint32 - : 0
arg a int 5
arg size ints 4
arg replace bool 0
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 4 : 2 3 1 4
case 0/n5/p/5/apart
tol 0
in seed uint32 - : 0
arg a int 5
arg size ints 5
arg replace bool 0
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 5 : 2 3 4 1 0
case 0/x5/4
tol 0
in seed uint32 - : 0
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 4
arg replace bool 1
out float64 4 : 4049400000000000 4025000000000000 4044400000000000 4044400000000000
case 0/x5/one
tol 0
in seed uint32 - : 0
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size none
arg replace bool 1
out float64 - : 4049400000000000
case 0/x5/3/apart
tol 0
in seed uint32 - : 0
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 3
arg replace bool 0
out float64 3 : 403e800000000000 4025000000000000 4034800000000000
case 0/x5/p/2x2
tol 0
in seed uint32 - : 0
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 2,2
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out float64 2,2 : 403e800000000000 4044400000000000 4044400000000000 403e800000000000
case 42/n10/6
tol 0
in seed uint32 - : 42
arg a int 10
arg size ints 6
arg replace bool 1
out int64 6 : 6 3 7 4 6 9
case 42/n10/one
tol 0
in seed uint32 - : 42
arg a int 10
arg size none
arg replace bool 1
out int64 - : 6
case 42/n10/2x3
tol 0
in seed uint32 - : 42
arg a int 10
arg size ints 2,3
arg replace bool 1
out int64 2,3 : 6 3 7 4 6 9
case 42/n10/6/apart
tol 0
in seed uint32 - : 42
arg a int 10
arg size ints 6
arg replace bool 0
out int64 6 : 8 1 5 0 7 2
case 42/n10/10/apart
tol 0
in seed uint32 - : 42
arg a int 10
arg size ints 10
arg replace bool 0
out int64 10 : 8 1 5 0 7 2 9 4 3 6
case 42/n10/one/apart
tol 0
in seed uint32 - : 42
arg a int 10
arg size none
arg replace bool 0
out int64 - : 8
case 42/n5/p/8
tol 0
in seed uint32 - : 42
arg a int 5
arg size ints 8
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 8 : 2 4 3 2 1 1 0 4
case 42/n5/p/one
tol 0
in seed uint32 - : 42
arg a int 5
arg size none
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 - : 2
case 42/n3/p-with-zero/8
tol 0
in seed uint32 - : 42
arg a int 3
arg size ints 8
arg replace bool 1
in p float64 3 : 3fe0000000000000 0000000000000000 3fe0000000000000
out int64 8 : 0 2 2 2 0 0 0 2
case 42/n5/p/4/apart
tol 0
in seed uint32 - : 42
arg a int 5
arg size ints 4
arg replace bool 0
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 4 : 2 4 3 0
case 42/n5/p/5/apart
tol 0
in seed uint32 - : 42
arg a int 5
arg size ints 5
arg replace bool 0
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 5 : 2 4 3 1 0
case 42/x5/4
tol 0
in seed uint32 - : 42
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 4
arg replace bool 1
out float64 4 : 4044400000000000 4049400000000000 403e800000000000 4049400000000000
case 42/x5/one
tol 0
in seed uint32 - : 42
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size none
arg replace bool 1
out float64 - : 4044400000000000
case 42/x5/3/apart
tol 0
in seed uint32 - : 42
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 3
arg replace bool 0
out float64 3 : 4034800000000000 4049400000000000 403e800000000000
case 42/x5/p/2x2
tol 0
in seed uint32 - : 42
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 2,2
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out float64 2,2 : 403e800000000000 4049400000000000 4044400000000000 403e800000000000
case array3/n10/6
tol 0
in seed int64 3 : 1 2 3
arg a int 10
arg size ints 6
arg replace bool 1
out int64 6 : 9 3 5 5 9 3
case array3/n10/one
tol 0
in seed int64 3 : 1 2 3
arg a int 10
arg size none
arg replace bool 1
out int64 - : 9
case array3/n10/2x3
tol 0
in seed int64 3 : 1 2 3
arg a int 10
arg size ints 2,3
arg replace bool 1
out int64 2,3 : 9 3 5 5 9 3
case array3/n10/6/apart
tol 0
in seed int64 3 : 1 2 3
arg a int 10
arg size ints 6
arg replace bool 0
out int64 6 : 0 4 8 1 2 6
case array3/n10/10/apart
tol 0
in seed int64 3 : 1 2 3
arg a int 10
arg size ints 10
arg replace bool 0
out int64 10 : 0 4 8 1 2 6 7 5 3 9
case array3/n10/one/apart
tol 0
in seed int64 3 : 1 2 3
arg a int 10
arg size none
arg replace bool 0
out int64 - : 0
case array3/n5/p/8
tol 0
in seed int64 3 : 1 2 3
arg a int 5
arg size ints 8
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 8 : 3 4 2 4 0 4 2 4
case array3/n5/p/one
tol 0
in seed int64 3 : 1 2 3
arg a int 5
arg size none
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 - : 3
case array3/n3/p-with-zero/8
tol 0
in seed int64 3 : 1 2 3
arg a int 3
arg size ints 8
arg replace bool 1
in p float64 3 : 3fe0000000000000 0000000000000000 3fe0000000000000
out int64 8 : 2 2 0 2 0 2 2 2
case array3/n5/p/4/apart
tol 0
in seed int64 3 : 1 2 3
arg a int 5
arg size ints 4
arg replace bool 0
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 4 : 3 4 2 0
case array3/n5/p/5/apart
tol 0
in seed int64 3 : 1 2 3
arg a int 5
arg size ints 5
arg replace bool 0
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out int64 5 : 3 4 2 0 1
case array3/x5/4
tol 0
in seed int64 3 : 1 2 3
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 4
arg replace bool 1
out float64 4 : 4034800000000000 4044400000000000 403e800000000000 4034800000000000
case array3/x5/one
tol 0
in seed int64 3 : 1 2 3
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size none
arg replace bool 1
out float64 - : 4034800000000000
case array3/x5/3/apart
tol 0
in seed int64 3 : 1 2 3
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 3
arg replace bool 0
out float64 3 : 4025000000000000 403e800000000000 4049400000000000
case array3/x5/p/2x2
tol 0
in seed int64 3 : 1 2 3
in x float64 5 : 4025000000000000 4034800000000000 403e800000000000 4044400000000000 4049400000000000
arg size ints 2,2
arg replace bool 1
in p float64 5 : 3fb999999999999a 3fc999999999999a 3fd3333333333333 3fc3333333333333 3fd0000000000000
out float64 2,2 : 4044400000000000 4049400000000000 403e800000000000 4049400000000000
"""
