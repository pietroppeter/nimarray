## NumPy's values for `random_randint`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const randomRandintCases* = """
nimarray-reference 1
numpy 2.5.5
function random_randint
case 0/int64/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int64
out int64 9 : 5 0 3 3 7 9 3 5 2
case 0/int64/0..1/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 1
arg size ints 9
arg dtype str int64
out int64 9 : 0 0 0 0 0 0 0 0 0
case 0/int64/-5..5/9
tol 0
in seed uint32 - : 0
in low int64 - : -5
in high int64 - : 5
arg size ints 9
arg dtype str int64
out int64 9 : 0 -5 -2 -2 2 4 -2 0 -3
case 0/int64/0..2147483648/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 2147483648
arg size ints 9
arg dtype str int64
out int64 9 : 209652396 398764591 924231285 1478610112 441365315 1537364731 192771779 1491434855 1819583497
case 0/int64/0..4294967296/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 4294967296
arg size ints 9
arg dtype str int64
out int64 9 : 2357136044 2546248239 3071714933 3626093760 2588848963 3684848379 2340255427 3638918503 1819583497
case 0/int64/0..4294967297/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 4294967297
arg size ints 9
arg dtype str int64
out int64 9 : 2546248239 1277901399 243580376 1171049868 2051556033 3488238119 1686997841 602801999 2034131043
case 0/int64/-4611686018427387904..4611686018427387904/9
tol 0
in seed uint32 - : 0
in low int64 - : -4611686018427387904
in high int64 - : 4611686018427387904
arg size ints 9
arg dtype str int64
out int64 9 : -3711235831533098449 -642142871786238784 -2716036421228801285 -3783737528391729817 3203365596207111891 -1920414613809735950 3460373255228701271 2615250280207662552 3941382327821454732
case 0/int64/0..1000003/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 1000003
arg size ints 9
arg dtype str int64
out int64 9 : 985772 305711 435829 117952 963395 152315 882371 359783 304137
case 0/int64/-9223372036854775808..9223372036854775807/9
tol 0
in seed uint32 - : 0
in low int64 - : -9223372036854775808
in high int64 - : 9223372036854775807
arg size ints 9
arg dtype str int64
out int64 9 : 900450186894289455 3969543146641149120 1895649597198586619 827948490035658087 -1408320422220276013 2691271404617651954 -1151312763198686633 7226936298635050456 8553068346248842636
case 0/int64/1099511627776..1099511627779/9
tol 0
in seed uint32 - : 0
in low int64 - : 1099511627776
in high int64 - : 1099511627779
arg size ints 9
arg dtype str int64
out int64 9 : 1099511627776 1099511627777 1099511627776 1099511627777 1099511627777 1099511627778 1099511627776 1099511627778 1099511627776
case 0/int64/7..8/9
tol 0
in seed uint32 - : 0
in low int64 - : 7
in high int64 - : 8
arg size ints 9
arg dtype str int64
out int64 9 : 7 7 7 7 7 7 7 7 7
case 0/int64/0..4294967295/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 4294967295
arg size ints 9
arg dtype str int64
out int64 9 : 2357136044 2546248239 3071714933 3626093760 2588848963 3684848379 2340255427 3638918503 1819583497
case 0/int64/0..10/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int64
out int64 - : 5
case 0/int64/0..10/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int64
out int64 3,4 : 5 0 3 3 7 9 3 5 2 4 7 6
case 0/int32/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int32
out int32 9 : 5 0 3 3 7 9 3 5 2
case 0/int32/-2147483648..2147483648/9
tol 0
in seed uint32 - : 0
in low int64 - : -2147483648
in high int64 - : 2147483648
arg size ints 9
arg dtype str int32
out int32 9 : 209652396 398764591 924231285 1478610112 441365315 1537364731 192771779 1491434855 -327900151
case 0/int32/-7..100/9
tol 0
in seed uint32 - : 0
in low int64 - : -7
in high int64 - : 100
arg size ints 9
arg dtype str int32
out int32 9 : 37 40 57 60 60 96 2 76 14
case 0/int32/0..2147483648/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 2147483648
arg size ints 9
arg dtype str int32
out int32 9 : 209652396 398764591 924231285 1478610112 441365315 1537364731 192771779 1491434855 1819583497
case 0/int32/5..6/9
tol 0
in seed uint32 - : 0
in low int64 - : 5
in high int64 - : 6
arg size ints 9
arg dtype str int32
out int32 9 : 5 5 5 5 5 5 5 5 5
case 0/int32/0..10/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int32
out int32 - : 5
case 0/int32/0..10/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int32
out int32 3,4 : 5 0 3 3 7 9 3 5 2 4 7 6
case 0/int16/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int16
out int16 9 : 4 5 6 0 1 3 2 3 7
case 0/int16/-32768..32768/9
tol 0
in seed uint32 - : 0
in low int64 - : -32768
in high int64 - : 32768
arg size ints 9
arg dtype str int16
out int16 9 : -30036 3199 10799 6084 9845 14102 19648 22561 13123
case 0/int16/-300..300/9
tol 0
in seed uint32 - : 0
in low int64 - : -300
in high int64 - : 300
arg size ints 9
arg dtype str int16
out int16 9 : -173 259 -108 -267 290 59 -71 -291 -184
case 0/int16/0..32768/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 32768
arg size ints 9
arg dtype str int16
out int16 9 : 2732 3199 10799 6084 9845 14102 19648 22561 13123
case 0/int16/0..10/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int16
out int16 - : 4
case 0/int16/0..10/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int16
out int16 3,4 : 4 5 6 0 1 3 2 3 7 5 9 4
case 0/int8/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int8
out int8 9 : 4 7 5 6 6 7 0 1 8
case 0/int8/-128..128/9
tol 0
in seed uint32 - : 0
in low int64 - : -128
in high int64 - : 128
arg size ints 9
arg dtype str int8
out int8 9 : 44 -118 -1 12 -81 42 68 23 -11
case 0/int8/-3..4/9
tol 0
in seed uint32 - : 0
in low int64 - : -3
in high int64 - : 4
arg size ints 9
arg dtype str int8
out int8 9 : 1 -1 1 -1 1 2 3 3 -3
case 0/int8/0..127/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 127
arg size ints 9
arg dtype str int8
out int8 9 : 44 10 12 47 42 68 23 117 38
case 0/int8/0..10/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int8
out int8 - : 4
case 0/int8/0..10/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int8
out int8 3,4 : 4 7 5 6 6 7 0 1 8 3 3 2
case 0/uint8/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint8
out uint8 9 : 4 7 5 6 6 7 0 1 8
case 0/uint8/0..256/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 256
arg size ints 9
arg dtype str uint8
out uint8 9 : 172 10 127 140 47 170 196 151 117
case 0/uint8/0..200/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 200
arg size ints 9
arg dtype str uint8
out uint8 9 : 172 10 127 140 47 170 196 151 117
case 0/uint8/250..256/9
tol 0
in seed uint32 - : 0
in low int64 - : 250
in high int64 - : 256
arg size ints 9
arg dtype str uint8
out uint8 9 : 254 252 254 252 254 255 250 254 251
case 0/uint8/0..10/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint8
out uint8 - : 4
case 0/uint8/0..10/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint8
out uint8 3,4 : 4 7 5 6 6 7 0 1 8 3 3 2
case 0/uint16/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint16
out uint16 9 : 4 5 6 0 1 3 2 3 7
case 0/uint16/0..65536/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 65536
arg size ints 9
arg dtype str uint16
out uint16 9 : 2732 35967 43567 38852 42613 46870 52416 55329 45891
case 0/uint16/0..50000/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 50000
arg size ints 9
arg dtype str uint16
out uint16 9 : 2732 35967 43567 38852 42613 46870 45891 39502 21243
case 0/uint16/0..10/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint16
out uint16 - : 4
case 0/uint16/0..10/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint16
out uint16 3,4 : 4 5 6 0 1 3 2 3 7 5 9 4
case 0/uint32/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint32
out uint32 9 : 5 0 3 3 7 9 3 5 2
case 0/uint32/0..4294967296/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 4294967296
arg size ints 9
arg dtype str uint32
out uint32 9 : 2357136044 2546248239 3071714933 3626093760 2588848963 3684848379 2340255427 3638918503 1819583497
case 0/uint32/0..3000000000/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 3000000000
arg size ints 9
arg dtype str uint32
out uint32 9 : 2357136044 2546248239 2588848963 2340255427 1819583497 2678185683 2774094101 1650906866 1879422756
case 0/uint32/2147483648..4294967296/9
tol 0
in seed uint32 - : 0
in low int64 - : 2147483648
in high int64 - : 4294967296
arg size ints 9
arg dtype str uint32
out uint32 9 : 2357136044 2546248239 3071714933 3626093760 2588848963 3684848379 2340255427 3638918503 3967067145
case 0/uint32/0..10/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint32
out uint32 - : 5
case 0/uint32/0..10/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint32
out uint32 3,4 : 5 0 3 3 7 9 3 5 2 4 7 6
case 0/uint64/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint64
out uint64 9 : 5 0 3 3 7 9 3 5 2
case 0/uint64/0..8589934592/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 8589934592
arg size ints 9
arg dtype str uint64
out uint64 9 : 2546248239 7921061056 7979815675 7933885799 6973152979 5945874162 1277901399 243580376 1171049868
case 0/uint64/0..9223372036854775807/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 9223372036854775807
arg size ints 9
arg dtype str uint64
out uint64 9 : 900450186894289455 3969543146641149120 1895649597198586619 827948490035658087 7815051614634499795 2691271404617651954 8072059273656089175 7226936298635050456 8553068346248842636
case 0/uint64/4611686018427387904..4611686018427387909/9
tol 0
in seed uint32 - : 0
in low int64 - : 4611686018427387904
in high int64 - : 4611686018427387909
arg size ints 9
arg dtype str uint64
out uint64 9 : 4611686018427387908 4611686018427387904 4611686018427387907 4611686018427387907 4611686018427387907 4611686018427387905 4611686018427387907 4611686018427387906 4611686018427387908
case 0/uint64/0..10/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint64
out uint64 - : 5
case 0/uint64/0..10/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint64
out uint64 3,4 : 5 0 3 3 7 9 3 5 2 4 7 6
case 0/bool/0..2/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 2
arg size ints 9
arg dtype str bool
out bool 9 : 0 0 1 1 0 1 0 1 0
case 0/bool/0..1/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 1
arg size ints 9
arg dtype str bool
out bool 9 : 0 0 0 0 0 0 0 0 0
case 0/bool/1..2/9
tol 0
in seed uint32 - : 0
in low int64 - : 1
in high int64 - : 2
arg size ints 9
arg dtype str bool
out bool 9 : 1 1 1 1 1 1 1 1 1
case 0/bool/0..2/one
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 2
arg size none
arg dtype str bool
out bool - : 0
case 0/bool/0..2/3x4
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 2
arg size ints 3,4
arg dtype str bool
out bool 3,4 : 0 0 1 1 0 1 0 1 0 1 0 1
case 42/int64/0..10/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int64
out int64 9 : 6 3 7 4 6 9 2 6 7
case 42/int64/0..1/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 1
arg size ints 9
arg dtype str int64
out int64 9 : 0 0 0 0 0 0 0 0 0
case 42/int64/-5..5/9
tol 0
in seed uint32 - : 42
in low int64 - : -5
in high int64 - : 5
arg size ints 9
arg dtype str int64
out int64 9 : 1 -2 2 -1 1 4 -3 1 2
case 42/int64/0..2147483648/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 2147483648
arg size ints 9
arg dtype str int64
out int64 9 : 1608637542 1273642419 1935803228 787846414 996406378 1201263687 423734972 415968276 670094950
case 42/int64/0..4294967296/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 4294967296
arg size ints 9
arg dtype str int64
out int64 9 : 1608637542 3421126067 4083286876 787846414 3143890026 3348747335 2571218620 2563451924 670094950
case 42/int64/0..4294967297/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 4294967297
arg size ints 9
arg dtype str int64
out int64 9 : 3421126067 787846414 3348747335 2563451924 1914837113 429389014 1972458954 2652062880 2253890010
case 42/int64/-4611686018427387904..4611686018427387904/9
tol 0
in seed uint32 - : 42
in low int64 - : -4611686018427387904
in high int64 - : 4611686018427387904
arg size ints 9
arg dtype str int64
out int64 9 : 2297359619001564595 3702525538111689998 -332153208042826681 -2791758168952460268 -1733650121047795591 -1734094960886025002 -3540232508080564790 2143071682933157236 -2746443280927233177
case 42/int64/0..1000003/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 1000003
arg size ints 9
arg dtype str int64
out int64 9 : 121958 671155 131932 365838 259178 644167 110268 732180 54886
case 42/int64/-9223372036854775808..9223372036854775807/9
tol 0
in seed uint32 - : 42
in low int64 - : -9223372036854775808
in high int64 - : 9223372036854775807
arg size ints 9
arg dtype str int64
out int64 9 : -2314326399425823309 8314211556539077902 4279532810384561223 1819927849474927636 -6345336139475183495 -6345780979313412906 -8151918526507952694 6754757701360545140 1865242737500154727
case 42/int64/1099511627776..1099511627779/9
tol 0
in seed uint32 - : 42
in low int64 - : 1099511627776
in high int64 - : 1099511627779
arg size ints 9
arg dtype str int64
out int64 9 : 1099511627778 1099511627776 1099511627778 1099511627778 1099511627776 1099511627776 1099511627778 1099511627777 1099511627778
case 42/int64/7..8/9
tol 0
in seed uint32 - : 42
in low int64 - : 7
in high int64 - : 8
arg size ints 9
arg dtype str int64
out int64 9 : 7 7 7 7 7 7 7 7 7
case 42/int64/0..4294967295/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 4294967295
arg size ints 9
arg dtype str int64
out int64 9 : 1608637542 3421126067 4083286876 787846414 3143890026 3348747335 2571218620 2563451924 670094950
case 42/int64/0..10/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int64
out int64 - : 6
case 42/int64/0..10/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int64
out int64 3,4 : 6 3 7 4 6 9 2 6 7 4 3 7
case 42/int32/0..10/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int32
out int32 9 : 6 3 7 4 6 9 2 6 7
case 42/int32/-2147483648..2147483648/9
tol 0
in seed uint32 - : 42
in low int64 - : -2147483648
in high int64 - : 2147483648
arg size ints 9
arg dtype str int32
out int32 9 : -538846106 1273642419 1935803228 -1359637234 996406378 1201263687 423734972 415968276 -1477388698
case 42/int32/-7..100/9
tol 0
in seed uint32 - : 42
in low int64 - : -7
in high int64 - : 100
arg size ints 9
arg dtype str int32
out int32 9 : 95 44 85 7 99 64 53 13 95
case 42/int32/0..2147483648/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 2147483648
arg size ints 9
arg dtype str int32
out int32 9 : 1608637542 1273642419 1935803228 787846414 996406378 1201263687 423734972 415968276 670094950
case 42/int32/5..6/9
tol 0
in seed uint32 - : 42
in low int64 - : 5
in high int64 - : 6
arg size ints 9
arg dtype str int32
out int32 9 : 5 5 5 5 5 5 5 5 5
case 42/int32/0..10/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int32
out int32 - : 6
case 42/int32/0..10/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int32
out int32 3,4 : 6 3 7 4 6 9 2 6 7 4 3 7
case 42/int16/0..10/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int16
out int16 9 : 6 1 3 2 5 3 7 9 1
case 42/int16/-32768..32768/9
tol 0
in seed uint32 - : 42
in low int64 - : -32768
in high int64 - : 32768
arg size ints 9
arg dtype str int16
out int16 9 : 23654 -8223 -16973 19434 -31908 29538 5390 -20747 29802
case 42/int16/-300..300/9
tol 0
in seed uint32 - : 42
in low int64 - : -300
in high int64 - : 300
arg size ints 9
arg dtype str int16
out int16 9 : -198 135 -30 -194 -229 21 -280 -97 -179
case 42/int16/0..32768/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 32768
arg size ints 9
arg dtype str int16
out int16 9 : 23654 24545 15795 19434 860 29538 5390 12021 29802
case 42/int16/0..10/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int16
out int16 - : 6
case 42/int16/0..10/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int16
out int16 3,4 : 6 1 3 2 5 3 7 9 1 4 6 0
case 42/int8/0..10/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int8
out int8 9 : 6 1 3 3 2 3 5 5 4
case 42/int8/-128..128/9
tol 0
in seed uint32 - : 42
in low int64 - : -128
in high int64 - : 128
arg size ints 9
arg dtype str int8
out int8 9 : -26 92 97 -33 51 -67 106 75 -36
case 42/int8/-3..4/9
tol 0
in seed uint32 - : 42
in low int64 - : -3
in high int64 - : 4
arg size ints 9
arg dtype str int8
out int8 9 : 3 1 -2 0 2 -1 0 1 0
case 42/int8/0..127/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 127
arg size ints 9
arg dtype str int8
out int8 9 : 102 92 97 95 51 61 106 75 92
case 42/int8/0..10/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int8
out int8 - : 6
case 42/int8/0..10/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int8
out int8 3,4 : 6 1 3 3 2 3 5 5 4 3 7 4
case 42/uint8/0..10/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint8
out uint8 9 : 6 1 3 3 2 3 5 5 4
case 42/uint8/0..256/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 256
arg size ints 9
arg dtype str uint8
out uint8 9 : 102 220 225 95 179 61 234 203 92
case 42/uint8/0..200/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 200
arg size ints 9
arg dtype str uint8
out uint8 9 : 102 95 179 61 92 3 98 14 149
case 42/uint8/250..256/9
tol 0
in seed uint32 - : 42
in low int64 - : 250
in high int64 - : 256
arg size ints 9
arg dtype str uint8
out uint8 9 : 254 251 253 255 252 253 254 253 252
case 42/uint8/0..10/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint8
out uint8 - : 6
case 42/uint8/0..10/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint8
out uint8 3,4 : 6 1 3 3 2 3 5 5 4 3 7 4
case 42/uint16/0..10/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint16
out uint16 9 : 6 1 3 2 5 3 7 9 1
case 42/uint16/0..65536/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 65536
arg size ints 9
arg dtype str uint16
out uint16 9 : 56422 24545 15795 52202 860 62306 38158 12021 62570
case 42/uint16/0..50000/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 50000
arg size ints 9
arg dtype str uint16
out uint16 9 : 24545 15795 860 38158 12021 47971 44732 39233 11284
case 42/uint16/0..10/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint16
out uint16 - : 6
case 42/uint16/0..10/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint16
out uint16 3,4 : 6 1 3 2 5 3 7 9 1 4 6 0
case 42/uint32/0..10/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint32
out uint32 9 : 6 3 7 4 6 9 2 6 7
case 42/uint32/0..4294967296/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 4294967296
arg size ints 9
arg dtype str uint32
out uint32 9 : 1608637542 3421126067 4083286876 787846414 3143890026 3348747335 2571218620 2563451924 670094950
case 42/uint32/0..3000000000/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 3000000000
arg size ints 9
arg dtype str uint32
out uint32 9 : 1608637542 787846414 2571218620 2563451924 670094950 1914837113 669991378 429389014 249467210
case 42/uint32/2147483648..4294967296/9
tol 0
in seed uint32 - : 42
in low int64 - : 2147483648
in high int64 - : 4294967296
arg size ints 9
arg dtype str uint32
out uint32 9 : 3756121190 3421126067 4083286876 2935330062 3143890026 3348747335 2571218620 2563451924 2817578598
case 42/uint32/0..10/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint32
out uint32 - : 6
case 42/uint32/0..10/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint32
out uint32 3,4 : 6 3 7 4 6 9 2 6 7 4 3 7
case 42/uint64/0..10/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint64
out uint64 9 : 6 3 7 4 6 9 2 6 7
case 42/uint64/0..8589934592/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 8589934592
arg size ints 9
arg dtype str uint64
out uint64 9 : 3421126067 787846414 3348747335 2563451924 1914837113 429389014 1972458954 5728234868 4908575591
case 42/uint64/0..9223372036854775807/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 9223372036854775807
arg size ints 9
arg dtype str uint64
out uint64 9 : 6909045637428952499 8314211556539077902 4279532810384561223 1819927849474927636 2878035897379592313 2877591057541362902 1071453510346823114 6754757701360545140 1865242737500154727
case 42/uint64/4611686018427387904..4611686018427387909/9
tol 0
in seed uint32 - : 42
in low int64 - : 4611686018427387904
in high int64 - : 4611686018427387909
arg size ints 9
arg dtype str uint64
out uint64 9 : 4611686018427387907 4611686018427387908 4611686018427387906 4611686018427387908 4611686018427387908 4611686018427387905 4611686018427387906 4611686018427387906 4611686018427387906
case 42/uint64/0..10/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint64
out uint64 - : 6
case 42/uint64/0..10/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint64
out uint64 3,4 : 6 3 7 4 6 9 2 6 7 4 3 7
case 42/bool/0..2/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 2
arg size ints 9
arg dtype str bool
out bool 9 : 0 1 1 0 0 1 1 0 0
case 42/bool/0..1/9
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 1
arg size ints 9
arg dtype str bool
out bool 9 : 0 0 0 0 0 0 0 0 0
case 42/bool/1..2/9
tol 0
in seed uint32 - : 42
in low int64 - : 1
in high int64 - : 2
arg size ints 9
arg dtype str bool
out bool 9 : 1 1 1 1 1 1 1 1 1
case 42/bool/0..2/one
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 2
arg size none
arg dtype str bool
out bool - : 0
case 42/bool/0..2/3x4
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 2
arg size ints 3,4
arg dtype str bool
out bool 3,4 : 0 1 1 0 0 1 1 0 0 0 1 1
case array3/int64/0..10/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int64
out int64 9 : 9 3 5 5 9 3 3 5 8
case array3/int64/0..1/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 1
arg size ints 9
arg dtype str int64
out int64 9 : 0 0 0 0 0 0 0 0 0
case array3/int64/-5..5/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -5
in high int64 - : 5
arg size ints 9
arg dtype str int64
out int64 9 : 4 -2 0 0 4 -2 -2 0 3
case array3/int64/0..2147483648/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 2147483648
arg size ints 9
arg dtype str int64
out int64 9 : 471850590 1552691353 1660851139 392716381 2045850693 734748445 1707929498 1874344021 126555321
case array3/int64/0..4294967296/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 4294967296
arg size ints 9
arg dtype str int64
out int64 9 : 2619334238 1552691353 3808334787 2540200029 2045850693 2882232093 3855413146 1874344021 126555321
case array3/int64/0..4294967297/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 4294967297
arg size ints 9
arg dtype str int64
out int64 9 : 1552691353 1874344021 3831596684 1477131780 3024146607 3852602024 2324713707 2070086234 1925995436
case array3/int64/-4611686018427387904..4611686018427387904/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -4611686018427387904
in high int64 - : 4611686018427387904
arg size ints 9
arg dtype str int64
out int64 9 : -2585103164226391911 2521615309642162269 4175175803388780317 2723815321230653525 -4068135051314152493 3010006938493748876 -2855617604256134813 3735393691652833576 -3030843503165096444
case array3/int64/0..1000003/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 1000003
arg size ints 9
arg dtype str int64
out int64 9 : 798873 955331 548957 78917 745245 847770 538709 726201 703443
case array3/int64/-9223372036854775808..9223372036854775807/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -9223372036854775808
in high int64 - : 9223372036854775807
arg size ints 9
arg dtype str int64
out int64 9 : 2026582854200995993 7133301328069550173 -436510215038607587 7335501339658041429 -8679821069741540397 7621692956921136780 1756068414171253091 8347079710080221480 1580842515262291460
case array3/int64/1099511627776..1099511627779/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 1099511627776
in high int64 - : 1099511627779
arg size ints 9
arg dtype str int64
out int64 9 : 1099511627778 1099511627777 1099511627777 1099511627777 1099511627777 1099511627778 1099511627777 1099511627777 1099511627776
case array3/int64/7..8/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 7
in high int64 - : 8
arg size ints 9
arg dtype str int64
out int64 9 : 7 7 7 7 7 7 7 7 7
case array3/int64/0..4294967295/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 4294967295
arg size ints 9
arg dtype str int64
out int64 9 : 2619334238 1552691353 3808334787 2540200029 2045850693 2882232093 3855413146 1874344021 126555321
case array3/int64/0..10/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int64
out int64 - : 9
case array3/int64/0..10/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int64
out int64 3,4 : 9 3 5 5 9 3 3 5 8 4 4 8
case array3/int32/0..10/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int32
out int32 9 : 9 3 5 5 9 3 3 5 8
case array3/int32/-2147483648..2147483648/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -2147483648
in high int64 - : 2147483648
arg size ints 9
arg dtype str int32
out int32 9 : 471850590 -594792295 1660851139 392716381 -101632955 734748445 1707929498 -273139627 -2020928327
case array3/int32/-7..100/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -7
in high int64 - : 100
arg size ints 9
arg dtype str int32
out int32 9 : 87 18 60 86 62 22 19 78 50
case array3/int32/0..2147483648/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 2147483648
arg size ints 9
arg dtype str int32
out int32 9 : 471850590 1552691353 1660851139 392716381 2045850693 734748445 1707929498 1874344021 126555321
case array3/int32/5..6/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 5
in high int64 - : 6
arg size ints 9
arg dtype str int32
out int32 9 : 5 5 5 5 5 5 5 5 5
case array3/int32/0..10/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int32
out int32 - : 9
case array3/int32/0..10/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int32
out int32 3,4 : 9 3 5 5 9 3 3 5 8 4 4 8
case array3/int16/0..10/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int16
out int16 9 : 9 3 8 5 1 5 8 9 3
case array3/int16/-32768..32768/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -32768
in high int64 - : 32768
arg size ints 9
arg dtype str int16
out int16 9 : 24158 7199 -20327 -9076 5059 25342 -8099 5992 -19387
case array3/int16/-300..300/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -300
in high int64 - : 300
arg size ints 9
arg dtype str int16
out int16 9 : -269 -147 -160 -207 -231 197 160 -215 -115
case array3/int16/0..32768/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 32768
arg size ints 9
arg dtype str int16
out int16 9 : 24158 7199 12441 23692 5059 25342 24669 5992 13381
case array3/int16/0..10/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int16
out int16 - : 9
case array3/int16/0..10/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int16
out int16 3,4 : 9 3 8 5 1 5 8 9 3 5 1 3
case array3/int8/0..10/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int8
out int8 9 : 9 0 3 3 2 0 8 7 5
case array3/int8/-128..128/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -128
in high int64 - : 128
arg size ints 9
arg dtype str int8
out int8 9 : -34 94 -97 28 25 -80 12 -36 67
case array3/int8/-3..4/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : -3
in high int64 - : 4
arg size ints 9
arg dtype str int8
out int8 9 : 3 3 1 -2 -3 1 1 0 0
case array3/int8/0..127/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 127
arg size ints 9
arg dtype str int8
out int8 9 : 94 94 31 28 25 48 12 92 67
case array3/int8/0..10/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str int8
out int8 - : 9
case array3/int8/0..10/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str int8
out int8 3,4 : 9 0 3 3 2 0 8 7 5 4 1 9
case array3/uint8/0..10/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint8
out uint8 9 : 9 0 3 3 2 0 8 7 5
case array3/uint8/0..256/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 256
arg size ints 9
arg dtype str uint8
out uint8 9 : 94 222 31 156 153 48 140 92 195
case array3/uint8/0..200/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 200
arg size ints 9
arg dtype str uint8
out uint8 9 : 94 31 156 153 48 140 92 195 147
case array3/uint8/250..256/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 250
in high int64 - : 256
arg size ints 9
arg dtype str uint8
out uint8 9 : 254 251 250 254 254 253 253 252 255
case array3/uint8/0..10/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint8
out uint8 - : 9
case array3/uint8/0..10/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint8
out uint8 3,4 : 9 0 3 3 2 0 8 7 5 4 1 9
case array3/uint16/0..10/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint16
out uint16 9 : 9 3 8 5 1 5 8 9 3
case array3/uint16/0..65536/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 65536
arg size ints 9
arg dtype str uint16
out uint16 9 : 56926 39967 12441 23692 37827 58110 24669 38760 13381
case array3/uint16/0..50000/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 50000
arg size ints 9
arg dtype str uint16
out uint16 9 : 39967 12441 23692 37827 24669 38760 13381 31217 24349
case array3/uint16/0..10/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint16
out uint16 - : 9
case array3/uint16/0..10/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint16
out uint16 3,4 : 9 3 8 5 1 5 8 9 3 5 1 3
case array3/uint32/0..10/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint32
out uint32 9 : 9 3 5 5 9 3 3 5 8
case array3/uint32/0..4294967296/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 4294967296
arg size ints 9
arg dtype str uint32
out uint32 9 : 2619334238 1552691353 3808334787 2540200029 2045850693 2882232093 3855413146 1874344021 126555321
case array3/uint32/0..3000000000/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 3000000000
arg size ints 9
arg dtype str uint32
out uint32 9 : 2619334238 1552691353 2540200029 2045850693 2882232093 1874344021 126555321 2283453395 2556350187
case array3/uint32/2147483648..4294967296/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 2147483648
in high int64 - : 4294967296
arg size ints 9
arg dtype str uint32
out uint32 9 : 2619334238 3700175001 3808334787 2540200029 4193334341 2882232093 3855413146 4021827669 2274038969
case array3/uint32/0..10/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint32
out uint32 - : 9
case array3/uint32/0..10/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint32
out uint32 3,4 : 9 3 5 5 9 3 3 5 8 4 4 8
case array3/uint64/0..10/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str uint64
out uint64 9 : 9 3 5 5 9 3 3 5 8
case array3/uint64/0..8589934592/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 8589934592
arg size ints 9
arg dtype str uint64
out uint64 9 : 1552691353 6835167325 7177199389 1874344021 6578420691 3831596684 5032511843 6563283240 1477131780
case array3/uint64/0..9223372036854775807/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 9223372036854775807
arg size ints 9
arg dtype str uint64
out uint64 9 : 2026582854200995993 7133301328069550173 8786861821816168221 7335501339658041429 543550967113235411 7621692956921136780 1756068414171253091 8347079710080221480 1580842515262291460
case array3/uint64/4611686018427387904..4611686018427387909/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 4611686018427387904
in high int64 - : 4611686018427387909
arg size ints 9
arg dtype str uint64
out uint64 9 : 4611686018427387905 4611686018427387907 4611686018427387906 4611686018427387905 4611686018427387907 4611686018427387908 4611686018427387908 4611686018427387907 4611686018427387907
case array3/uint64/0..10/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size none
arg dtype str uint64
out uint64 - : 9
case array3/uint64/0..10/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 10
arg size ints 3,4
arg dtype str uint64
out uint64 3,4 : 9 3 5 5 9 3 3 5 8 4 4 8
case array3/bool/0..2/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 2
arg size ints 9
arg dtype str bool
out bool 9 : 0 1 1 1 1 0 1 0 0
case array3/bool/0..1/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 1
arg size ints 9
arg dtype str bool
out bool 9 : 0 0 0 0 0 0 0 0 0
case array3/bool/1..2/9
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 1
in high int64 - : 2
arg size ints 9
arg dtype str bool
out bool 9 : 1 1 1 1 1 1 1 1 1
case array3/bool/0..2/one
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 2
arg size none
arg dtype str bool
out bool - : 0
case array3/bool/0..2/3x4
tol 0
in seed int64 3 : 1 2 3
in low int64 - : 0
in high int64 - : 2
arg size ints 3,4
arg dtype str bool
out bool 3,4 : 0 1 1 1 1 0 1 0 0 1 1 1
case 42/int64/0..10/700
tol 0
in seed uint32 - : 42
in low int64 - : 0
in high int64 - : 10
arg size ints 700
arg dtype str int64
out int64 700 : 6 3 7 4 6 9 2 6 7 4 3 7 7 2 5 4 1 7 5 1 4 0 9 5 8 0 9 2 6 3 8 2 4 2 6 4 8 6 1 3 8 1 9 8 9 4 1 3 6 7 2 0 3 1 7 3 1 5 5 9 3 5 1 9 1 9 3 7 6 8 7 4 1 4 7 9 8 8 0 8 6 8 7 0 7 7 2 0 7 2 2 0 4 9 6 9 8 6 8 7 1 0 6 6 7 4 2 7 5 2 0 2 4 2 0 4 9 6 6 8 9 9 2 6 0 3 3 4 6 6 3 6 2 5 1 9 8 4 5 3 9 6 8 6 0 0 8 8 3 8 2 6 5 7 8 4 0 2 9 7 5 7 8 3 0 0 9 3 6 1 2 0 4 0 7 0 0 1 1 5 6 4 0 0 2 1 4 9 5 6 3 6 7 0 5 7 4 3 1 5 5 0 8 5 2 3 3 2 9 2 2 3 6 3 8 0 7 6 1 7 0 8 8 1 6 9 2 6 9 8 3 0 1 0 4 4 6 8 8 2 2 2 3 7 5 7 0 7 3 0 7 3 5 7 3 2 8 2 8 1 1 1 5 2 8 3 0 3 0 4 3 7 7 6 2 0 0 2 5 6 5 5 5 2 5 7 1 4 0 0 4 2 3 2 0 0 4 5 2 8 4 7 0 4 2 0 3 4 6 0 2 1 8 9 5 9 2 7 7 1 5 6 1 9 1 9 0 7 0 8 5 6 9 6 9 2 1 8 7 9 6 8 3 3 0 7 2 6 1 1 6 5 2 8 9 5 9 9 5 0 3 9 5 5 4 0 7 4 4 6 3 5 3 2 6 7 3 1 9 2 0 7 2 9 6 9 4 9 4 6 8 4 0 9 9 0 1 5 8 7 4 0 6 4 5 6 2 9 2 4 5 8 4 0 3 4 9 9 4 6 3 0 4 6 9 9 5 4 3 1 3 9 9 2 9 0 7 4 3 7 6 1 0 3 7 1 2 0 0 2 4 2 0 0 7 9 1 2 1 2 6 0 9 7 9 9 9 1 2 8 6 3 9 4 1 7 3 8 4 8 3 9 4 8 7 2 0 2 3 1 0 6 7 6 4 0 6 6 8 2 8 0 0 3 8 5 2 0 3 8 2 8 6 3 2 9 4 4 2 8 3 4 3 4 6 8 6 4 9 9 6 9 4 2 6 1 8 9 9 0 5 6 7 9 8 1 9 1 4 4 5 2 7 0 5 3 0 6 8 3 3 5 2 5 6 9 9 2 6 2 1 9 3 7 8 6 0 2 8 0 8 7 0 5 4 5 9 4 5 4 4 3 2 2 3 8 1 8 0 0 4 5 5 2 6 8 9 7 5 7 4 7 9 3 9 7 9 1 4 8 3 5 0 8 0 4 3 2 5 1 2 4 8 1 9 7 1 4 6 7 0 5 0 1 0 4 9 8 5 0 0 1 8 2 0 4 6 5 0 4 4 5 2 4 6 4 4 4 9 9 2 0 4 8 0 2 3 0 0 7 1 7 6 9 9 1 5 5 2 1 0 5 4 8 0 6 4 4 1 2
case 42/uint8/0..200/50/after-bytes8:3,random_sample:1
tol 0
in seed uint32 - : 42
arg before str bytes8:3,random_sample:1
in low int64 - : 0
in high int64 - : 200
arg size ints 50
arg dtype str uint8
out uint8 50 : 106 99 187 71 153 199 188 174 65 153 20 44 152 102 39 121 24 34 114 65 39 151 25 74 145 14 85 145 117 87 184 189 116 109 85 99 172 153 103 146 36 151 62 68 181 130 160 160 166 149
"""
