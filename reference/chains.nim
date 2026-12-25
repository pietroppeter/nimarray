## NumPy's answers for chains of views: written by tools/chains.py, do not edit.
## A line: operations | shape | strides in items | offset | shared or apart | items.
const viewChains* = """
numpy 2.5.5
reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
step0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
rev0 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
tail0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
pick0 |  |  | 1 | shared | 1
new0 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; T | 6 2 | 1 6 | 0 | shared | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; step0 | 1 6 | 12 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; rev0 | 2 6 | -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; tail0 | 1 6 | 6 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; pick0 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; step1 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 6; rev1 | 2 6 | 6 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; tail1 | 2 5 | 6 1 | 1 | shared | 1 2 3 4 5 7 8 9 10 11
reshape 2 6; pick1 | 2 | 6 | 1 | shared | 1 7
reshape 2 6; diag0 | 2 | 7 | 0 | shared | 0 7
reshape 2 6; diag1 | 2 | 7 | 1 | shared | 1 8
reshape 2 6; new0 | 1 2 6 | 12 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; copy | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; T | 4 3 | 1 4 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; step0 | 2 4 | 8 1 | 0 | shared | 0 1 2 3 8 9 10 11
reshape 3 4; rev0 | 3 4 | -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; tail0 | 2 4 | 4 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 3 4; pick0 | 4 | 1 | 4 | shared | 4 5 6 7
reshape 3 4; step1 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
reshape 3 4; rev1 | 3 4 | 4 -1 | 3 | shared | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; tail1 | 3 3 | 4 1 | 1 | shared | 1 2 3 5 6 7 9 10 11
reshape 3 4; pick1 | 3 | 4 | 1 | shared | 1 5 9
reshape 3 4; diag0 | 3 | 5 | 0 | shared | 0 5 10
reshape 3 4; diag1 | 3 | 5 | 1 | shared | 1 6 11
reshape 3 4; new0 | 1 3 4 | 12 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; copy | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; T | 3 4 | 1 3 | 0 | shared | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; step0 | 2 3 | 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 4 3; rev0 | 4 3 | -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; tail0 | 3 3 | 3 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
reshape 4 3; pick0 | 3 | 1 | 3 | shared | 3 4 5
reshape 4 3; step1 | 4 2 | 3 2 | 0 | shared | 0 2 3 5 6 8 9 11
reshape 4 3; rev1 | 4 3 | 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; tail1 | 4 2 | 3 1 | 1 | shared | 1 2 4 5 7 8 10 11
reshape 4 3; pick1 | 4 | 3 | 1 | shared | 1 4 7 10
reshape 4 3; diag0 | 3 | 4 | 0 | shared | 0 4 8
reshape 4 3; diag1 | 2 | 4 | 1 | shared | 1 5
reshape 4 3; new0 | 1 4 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; copy | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; T | 2 6 | 1 2 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; step0 | 3 2 | 4 1 | 0 | shared | 0 1 4 5 8 9
reshape 6 2; rev0 | 6 2 | -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; tail0 | 5 2 | 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 6 2; pick0 | 2 | 1 | 2 | shared | 2 3
reshape 6 2; step1 | 6 1 | 2 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; rev1 | 6 2 | 2 -1 | 1 | shared | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; tail1 | 6 1 | 2 1 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; pick1 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; diag0 | 2 | 3 | 0 | shared | 0 3
reshape 6 2; diag1 | 1 | 3 | 1 | shared | 1
reshape 6 2; new0 | 1 6 2 | 12 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; T | 3 2 2 | 1 3 6 | 0 | shared | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; step0 | 1 2 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 2 3; rev0 | 2 2 3 | -6 3 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; tail0 | 1 2 3 | 6 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; pick0 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; step1 | 2 1 3 | 6 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 2 2 3; rev1 | 2 2 3 | 6 -3 1 | 3 | shared | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 2 3; tail1 | 2 1 3 | 6 3 1 | 3 | shared | 3 4 5 9 10 11
reshape 2 2 3; pick1 | 2 3 | 6 1 | 3 | shared | 3 4 5 9 10 11
reshape 2 2 3; diag0 | 2 2 | 6 4 | 0 | shared | 0 4 6 10
reshape 2 2 3; diag1 | 2 2 | 6 4 | 1 | shared | 1 5 7 11
reshape 2 2 3; copy | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
step0; reshape 2 3 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
step0; reshape 3 2 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
step0; step0 | 3 | 4 | 0 | shared | 0 4 8
step0; rev0 | 6 | -2 | 10 | shared | 10 8 6 4 2 0
step0; tail0 | 5 | 2 | 2 | shared | 2 4 6 8 10
step0; pick0 |  |  | 2 | shared | 2
step0; new0 | 1 6 | 12 2 | 0 | shared | 0 2 4 6 8 10
step0; copy | 6 | 1 | 0 | apart | 0 2 4 6 8 10
rev0; reshape 2 6 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 3 4 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 2 3 | 2 2 3 | -6 -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; step0 | 6 | -2 | 11 | shared | 11 9 7 5 3 1
rev0; rev0 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; tail0 | 11 | -1 | 10 | shared | 10 9 8 7 6 5 4 3 2 1 0
rev0; pick0 |  |  | 10 | shared | 10
rev0; new0 | 1 12 | -12 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; copy | 12 | 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
tail0; step0 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
tail0; rev0 | 11 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1
tail0; tail0 | 10 | 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
tail0; pick0 |  |  | 2 | shared | 2
tail0; new0 | 1 11 | 11 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
tail0; copy | 11 | 1 | 0 | apart | 1 2 3 4 5 6 7 8 9 10 11
pick0; reshape 1 | 1 | 1 | 1 | shared | 1
pick0; new0 | 1 | 1 | 1 | shared | 1
pick0; copy |  |  | 0 | apart | 1
new0; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T | 12 1 | 1 12 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; step1 | 1 6 | 12 2 | 0 | shared | 0 2 4 6 8 10
new0; rev1 | 1 12 | 12 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; tail1 | 1 11 | 12 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
new0; pick1 | 1 | 12 | 1 | shared | 1
new0; diag0 | 1 | 13 | 0 | shared | 0
new0; diag1 | 1 | 13 | 1 | shared | 1
new0; new0 | 1 1 12 | 12 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy | 1 12 | 12 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; step0 | 6 | 2 | 0 | apart | 0 2 4 6 8 10
copy; rev0 | 12 | -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; tail0 | 11 | 1 | 1 | apart | 1 2 3 4 5 6 7 8 9 10 11
copy; pick0 |  |  | 1 | apart | 1
copy; new0 | 1 12 | 12 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12; step0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 6; reshape 12; rev0 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 2 6; reshape 12; tail0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12; pick0 |  |  | 1 | shared | 1
reshape 2 6; reshape 12; new0 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 12; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4; T | 4 3 | 1 4 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 2 6; reshape 3 4; step0 | 2 4 | 8 1 | 0 | shared | 0 1 2 3 8 9 10 11
reshape 2 6; reshape 3 4; rev0 | 3 4 | -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 2 6; reshape 3 4; tail0 | 2 4 | 4 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4; pick0 | 4 | 1 | 4 | shared | 4 5 6 7
reshape 2 6; reshape 3 4; step1 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 6; reshape 3 4; rev1 | 3 4 | 4 -1 | 3 | shared | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 2 6; reshape 3 4; tail1 | 3 3 | 4 1 | 1 | shared | 1 2 3 5 6 7 9 10 11
reshape 2 6; reshape 3 4; pick1 | 3 | 4 | 1 | shared | 1 5 9
reshape 2 6; reshape 3 4; diag0 | 3 | 5 | 0 | shared | 0 5 10
reshape 2 6; reshape 3 4; diag1 | 3 | 5 | 1 | shared | 1 6 11
reshape 2 6; reshape 3 4; new0 | 1 3 4 | 12 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 3 4; copy | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3; T | 3 4 | 1 3 | 0 | shared | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 2 6; reshape 4 3; step0 | 2 3 | 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 2 6; reshape 4 3; rev0 | 4 3 | -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 2 6; reshape 4 3; tail0 | 3 3 | 3 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3; pick0 | 3 | 1 | 3 | shared | 3 4 5
reshape 2 6; reshape 4 3; step1 | 4 2 | 3 2 | 0 | shared | 0 2 3 5 6 8 9 11
reshape 2 6; reshape 4 3; rev1 | 4 3 | 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 2 6; reshape 4 3; tail1 | 4 2 | 3 1 | 1 | shared | 1 2 4 5 7 8 10 11
reshape 2 6; reshape 4 3; pick1 | 4 | 3 | 1 | shared | 1 4 7 10
reshape 2 6; reshape 4 3; diag0 | 3 | 4 | 0 | shared | 0 4 8
reshape 2 6; reshape 4 3; diag1 | 2 | 4 | 1 | shared | 1 5
reshape 2 6; reshape 4 3; new0 | 1 4 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 4 3; copy | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2; T | 2 6 | 1 2 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 2 6; reshape 6 2; step0 | 3 2 | 4 1 | 0 | shared | 0 1 4 5 8 9
reshape 2 6; reshape 6 2; rev0 | 6 2 | -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 2 6; reshape 6 2; tail0 | 5 2 | 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2; pick0 | 2 | 1 | 2 | shared | 2 3
reshape 2 6; reshape 6 2; step1 | 6 1 | 2 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 6; reshape 6 2; rev1 | 6 2 | 2 -1 | 1 | shared | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 2 6; reshape 6 2; tail1 | 6 1 | 2 1 | 1 | shared | 1 3 5 7 9 11
reshape 2 6; reshape 6 2; pick1 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
reshape 2 6; reshape 6 2; diag0 | 2 | 3 | 0 | shared | 0 3
reshape 2 6; reshape 6 2; diag1 | 1 | 3 | 1 | shared | 1
reshape 2 6; reshape 6 2; new0 | 1 6 2 | 12 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 6 2; copy | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3; T | 3 2 2 | 1 3 6 | 0 | shared | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 6; reshape 2 2 3; step0 | 1 2 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; reshape 2 2 3; rev0 | 2 2 3 | -6 3 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; reshape 2 2 3; tail0 | 1 2 3 | 6 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3; pick0 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; reshape 2 2 3; step1 | 2 1 3 | 6 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 2 6; reshape 2 2 3; rev1 | 2 2 3 | 6 -3 1 | 3 | shared | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 6; reshape 2 2 3; tail1 | 2 1 3 | 6 3 1 | 3 | shared | 3 4 5 9 10 11
reshape 2 6; reshape 2 2 3; pick1 | 2 3 | 6 1 | 3 | shared | 3 4 5 9 10 11
reshape 2 6; reshape 2 2 3; diag0 | 2 2 | 6 4 | 0 | shared | 0 4 6 10
reshape 2 6; reshape 2 2 3; diag1 | 2 2 | 6 4 | 1 | shared | 1 5 7 11
reshape 2 6; reshape 2 2 3; copy | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; T; reshape 12 | 12 | 1 | 0 | apart | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; T; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; T; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; T; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; T; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; T; T | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; T; step0 | 3 2 | 2 6 | 0 | shared | 0 6 2 8 4 10
reshape 2 6; T; rev0 | 6 2 | -1 6 | 5 | shared | 5 11 4 10 3 9 2 8 1 7 0 6
reshape 2 6; T; tail0 | 5 2 | 1 6 | 1 | shared | 1 7 2 8 3 9 4 10 5 11
reshape 2 6; T; pick0 | 2 | 6 | 1 | shared | 1 7
reshape 2 6; T; step1 | 6 1 | 1 12 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; T; rev1 | 6 2 | 1 -6 | 6 | shared | 6 0 7 1 8 2 9 3 10 4 11 5
reshape 2 6; T; tail1 | 6 1 | 1 6 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; T; pick1 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; T; diag0 | 2 | 7 | 0 | shared | 0 7
reshape 2 6; T; diag1 | 1 | 7 | 6 | shared | 6
reshape 2 6; T; new0 | 1 6 2 | 6 1 6 | 0 | shared | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; T; copy | 6 2 | 2 1 | 0 | apart | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; step0; reshape 6 | 6 | 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; step0; reshape 2 3 | 2 3 | 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; step0; reshape 3 2 | 3 2 | 2 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; step0; T | 6 1 | 1 12 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; step0; step1 | 1 3 | 12 2 | 0 | shared | 0 2 4
reshape 2 6; step0; rev1 | 1 6 | 12 -1 | 5 | shared | 5 4 3 2 1 0
reshape 2 6; step0; tail1 | 1 5 | 12 1 | 1 | shared | 1 2 3 4 5
reshape 2 6; step0; pick1 | 1 | 12 | 1 | shared | 1
reshape 2 6; step0; diag0 | 1 | 13 | 0 | shared | 0
reshape 2 6; step0; diag1 | 1 | 13 | 1 | shared | 1
reshape 2 6; step0; new0 | 1 1 6 | 6 6 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; step0; copy | 1 6 | 6 1 | 0 | apart | 0 1 2 3 4 5
reshape 2 6; rev0; reshape 12 | 12 | 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; rev0; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; rev0; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; rev0; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; rev0; reshape 2 2 3 | 2 2 3 | -6 3 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; rev0; T | 6 2 | 1 -6 | 6 | shared | 6 0 7 1 8 2 9 3 10 4 11 5
reshape 2 6; rev0; step0 | 1 6 | -12 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; rev0; rev0 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; rev0; tail0 | 1 6 | -6 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; rev0; pick0 | 6 | 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; rev0; step1 | 2 3 | -6 2 | 6 | shared | 6 8 10 0 2 4
reshape 2 6; rev0; rev1 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 2 6; rev0; tail1 | 2 5 | -6 1 | 7 | shared | 7 8 9 10 11 1 2 3 4 5
reshape 2 6; rev0; pick1 | 2 | -6 | 7 | shared | 7 1
reshape 2 6; rev0; diag0 | 2 | -5 | 6 | shared | 6 1
reshape 2 6; rev0; diag1 | 2 | -5 | 7 | shared | 7 2
reshape 2 6; rev0; new0 | 1 2 6 | -12 -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; rev0; copy | 2 6 | 6 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; tail0; reshape 6 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; tail0; reshape 2 3 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; tail0; reshape 3 2 | 3 2 | 2 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; tail0; T | 6 1 | 1 6 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; tail0; step1 | 1 3 | 6 2 | 6 | shared | 6 8 10
reshape 2 6; tail0; rev1 | 1 6 | 6 -1 | 11 | shared | 11 10 9 8 7 6
reshape 2 6; tail0; tail1 | 1 5 | 6 1 | 7 | shared | 7 8 9 10 11
reshape 2 6; tail0; pick1 | 1 | 6 | 7 | shared | 7
reshape 2 6; tail0; diag0 | 1 | 7 | 6 | shared | 6
reshape 2 6; tail0; diag1 | 1 | 7 | 7 | shared | 7
reshape 2 6; tail0; new0 | 1 1 6 | 6 6 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; tail0; copy | 1 6 | 6 1 | 0 | apart | 6 7 8 9 10 11
reshape 2 6; pick0; reshape 2 3 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; pick0; reshape 3 2 | 3 2 | 2 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; pick0; step0 | 3 | 2 | 6 | shared | 6 8 10
reshape 2 6; pick0; rev0 | 6 | -1 | 11 | shared | 11 10 9 8 7 6
reshape 2 6; pick0; tail0 | 5 | 1 | 7 | shared | 7 8 9 10 11
reshape 2 6; pick0; pick0 |  |  | 7 | shared | 7
reshape 2 6; pick0; new0 | 1 6 | 6 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; pick0; copy | 6 | 1 | 0 | apart | 6 7 8 9 10 11
reshape 2 6; step1; reshape 6 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 6; step1; reshape 3 2 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 6; step1; T | 3 2 | 2 6 | 0 | shared | 0 6 2 8 4 10
reshape 2 6; step1; step0 | 1 3 | 12 2 | 0 | shared | 0 2 4
reshape 2 6; step1; rev0 | 2 3 | -6 2 | 6 | shared | 6 8 10 0 2 4
reshape 2 6; step1; tail0 | 1 3 | 6 2 | 6 | shared | 6 8 10
reshape 2 6; step1; pick0 | 3 | 2 | 6 | shared | 6 8 10
reshape 2 6; step1; step1 | 2 2 | 6 4 | 0 | shared | 0 4 6 10
reshape 2 6; step1; rev1 | 2 3 | 6 -2 | 4 | shared | 4 2 0 10 8 6
reshape 2 6; step1; tail1 | 2 2 | 6 2 | 2 | shared | 2 4 8 10
reshape 2 6; step1; pick1 | 2 | 6 | 2 | shared | 2 8
reshape 2 6; step1; diag0 | 2 | 8 | 0 | shared | 0 8
reshape 2 6; step1; diag1 | 2 | 8 | 2 | shared | 2 10
reshape 2 6; step1; new0 | 1 2 3 | 12 6 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 6; step1; copy | 2 3 | 3 1 | 0 | apart | 0 2 4 6 8 10
reshape 2 6; rev1; reshape 12 | 12 | 1 | 0 | apart | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; rev1; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; rev1; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; rev1; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; rev1; reshape 2 2 3 | 2 2 3 | 6 -3 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; rev1; T | 6 2 | -1 6 | 5 | shared | 5 11 4 10 3 9 2 8 1 7 0 6
reshape 2 6; rev1; step0 | 1 6 | 12 -1 | 5 | shared | 5 4 3 2 1 0
reshape 2 6; rev1; rev0 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 2 6; rev1; tail0 | 1 6 | 6 -1 | 11 | shared | 11 10 9 8 7 6
reshape 2 6; rev1; pick0 | 6 | -1 | 11 | shared | 11 10 9 8 7 6
reshape 2 6; rev1; step1 | 2 3 | 6 -2 | 5 | shared | 5 3 1 11 9 7
reshape 2 6; rev1; rev1 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; rev1; tail1 | 2 5 | 6 -1 | 4 | shared | 4 3 2 1 0 10 9 8 7 6
reshape 2 6; rev1; pick1 | 2 | 6 | 4 | shared | 4 10
reshape 2 6; rev1; diag0 | 2 | 5 | 5 | shared | 5 10
reshape 2 6; rev1; diag1 | 2 | 5 | 4 | shared | 4 9
reshape 2 6; rev1; new0 | 1 2 6 | 12 6 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; rev1; copy | 2 6 | 6 1 | 0 | apart | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; tail1; reshape 10 | 10 | 1 | 0 | apart | 1 2 3 4 5 7 8 9 10 11
reshape 2 6; tail1; reshape 5 2 | 5 2 | 2 1 | 0 | apart | 1 2 3 4 5 7 8 9 10 11
reshape 2 6; tail1; T | 5 2 | 1 6 | 1 | shared | 1 7 2 8 3 9 4 10 5 11
reshape 2 6; tail1; step0 | 1 5 | 12 1 | 1 | shared | 1 2 3 4 5
reshape 2 6; tail1; rev0 | 2 5 | -6 1 | 7 | shared | 7 8 9 10 11 1 2 3 4 5
reshape 2 6; tail1; tail0 | 1 5 | 6 1 | 7 | shared | 7 8 9 10 11
reshape 2 6; tail1; pick0 | 5 | 1 | 7 | shared | 7 8 9 10 11
reshape 2 6; tail1; step1 | 2 3 | 6 2 | 1 | shared | 1 3 5 7 9 11
reshape 2 6; tail1; rev1 | 2 5 | 6 -1 | 5 | shared | 5 4 3 2 1 11 10 9 8 7
reshape 2 6; tail1; tail1 | 2 4 | 6 1 | 2 | shared | 2 3 4 5 8 9 10 11
reshape 2 6; tail1; pick1 | 2 | 6 | 2 | shared | 2 8
reshape 2 6; tail1; diag0 | 2 | 7 | 1 | shared | 1 8
reshape 2 6; tail1; diag1 | 2 | 7 | 2 | shared | 2 9
reshape 2 6; tail1; new0 | 1 2 5 | 12 6 1 | 1 | shared | 1 2 3 4 5 7 8 9 10 11
reshape 2 6; tail1; copy | 2 5 | 5 1 | 0 | apart | 1 2 3 4 5 7 8 9 10 11
reshape 2 6; pick1; step0 | 1 | 12 | 1 | shared | 1
reshape 2 6; pick1; rev0 | 2 | -6 | 7 | shared | 7 1
reshape 2 6; pick1; tail0 | 1 | 6 | 7 | shared | 7
reshape 2 6; pick1; pick0 |  |  | 7 | shared | 7
reshape 2 6; pick1; new0 | 1 2 | 12 6 | 1 | shared | 1 7
reshape 2 6; pick1; copy | 2 | 1 | 0 | apart | 1 7
reshape 2 6; diag0; step0 | 1 | 14 | 0 | shared | 0
reshape 2 6; diag0; rev0 | 2 | -7 | 7 | shared | 7 0
reshape 2 6; diag0; tail0 | 1 | 7 | 7 | shared | 7
reshape 2 6; diag0; pick0 |  |  | 7 | shared | 7
reshape 2 6; diag0; new0 | 1 2 | 14 7 | 0 | shared | 0 7
reshape 2 6; diag0; copy | 2 | 1 | 0 | apart | 0 7
reshape 2 6; diag1; step0 | 1 | 14 | 1 | shared | 1
reshape 2 6; diag1; rev0 | 2 | -7 | 8 | shared | 8 1
reshape 2 6; diag1; tail0 | 1 | 7 | 8 | shared | 8
reshape 2 6; diag1; pick0 |  |  | 8 | shared | 8
reshape 2 6; diag1; new0 | 1 2 | 14 7 | 1 | shared | 1 8
reshape 2 6; diag1; copy | 2 | 1 | 0 | apart | 1 8
reshape 2 6; new0; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; new0; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; new0; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; new0; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; new0; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; new0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; new0; T | 6 2 1 | 1 6 12 | 0 | shared | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; new0; step1 | 1 1 6 | 12 12 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 6; new0; rev1 | 1 2 6 | 12 -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; new0; tail1 | 1 1 6 | 12 6 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; new0; pick1 | 1 6 | 12 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 6; new0; diag0 | 1 2 | 12 7 | 0 | shared | 0 7
reshape 2 6; new0; diag1 | 1 2 | 12 7 | 1 | shared | 1 8
reshape 2 6; new0; copy | 1 2 6 | 12 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; copy; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; copy; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; copy; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; copy; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; copy; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; copy; T | 6 2 | 1 6 | 0 | apart | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 6; copy; step0 | 1 6 | 12 1 | 0 | apart | 0 1 2 3 4 5
reshape 2 6; copy; rev0 | 2 6 | -6 1 | 6 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 6; copy; tail0 | 1 6 | 6 1 | 6 | apart | 6 7 8 9 10 11
reshape 2 6; copy; pick0 | 6 | 1 | 6 | apart | 6 7 8 9 10 11
reshape 2 6; copy; step1 | 2 3 | 6 2 | 0 | apart | 0 2 4 6 8 10
reshape 2 6; copy; rev1 | 2 6 | 6 -1 | 5 | apart | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 6; copy; tail1 | 2 5 | 6 1 | 1 | apart | 1 2 3 4 5 7 8 9 10 11
reshape 2 6; copy; pick1 | 2 | 6 | 1 | apart | 1 7
reshape 2 6; copy; diag0 | 2 | 7 | 0 | apart | 0 7
reshape 2 6; copy; diag1 | 2 | 7 | 1 | apart | 1 8
reshape 2 6; copy; new0 | 1 2 6 | 12 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 6; copy; copy | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12; step0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 3 4; reshape 12; rev0 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 3 4; reshape 12; tail0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12; pick0 |  |  | 1 | shared | 1
reshape 3 4; reshape 12; new0 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 12; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 6; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 6; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 6; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 6; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 6; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 6; T | 6 2 | 1 6 | 0 | shared | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 3 4; reshape 2 6; step0 | 1 6 | 12 1 | 0 | shared | 0 1 2 3 4 5
reshape 3 4; reshape 2 6; rev0 | 2 6 | -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 3 4; reshape 2 6; tail0 | 1 6 | 6 1 | 6 | shared | 6 7 8 9 10 11
reshape 3 4; reshape 2 6; pick0 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 3 4; reshape 2 6; step1 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
reshape 3 4; reshape 2 6; rev1 | 2 6 | 6 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 3 4; reshape 2 6; tail1 | 2 5 | 6 1 | 1 | shared | 1 2 3 4 5 7 8 9 10 11
reshape 3 4; reshape 2 6; pick1 | 2 | 6 | 1 | shared | 1 7
reshape 3 4; reshape 2 6; diag0 | 2 | 7 | 0 | shared | 0 7
reshape 3 4; reshape 2 6; diag1 | 2 | 7 | 1 | shared | 1 8
reshape 3 4; reshape 2 6; new0 | 1 2 6 | 12 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 6; copy | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3; T | 3 4 | 1 3 | 0 | shared | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 3 4; reshape 4 3; step0 | 2 3 | 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 3 4; reshape 4 3; rev0 | 4 3 | -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 3 4; reshape 4 3; tail0 | 3 3 | 3 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3; pick0 | 3 | 1 | 3 | shared | 3 4 5
reshape 3 4; reshape 4 3; step1 | 4 2 | 3 2 | 0 | shared | 0 2 3 5 6 8 9 11
reshape 3 4; reshape 4 3; rev1 | 4 3 | 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 3 4; reshape 4 3; tail1 | 4 2 | 3 1 | 1 | shared | 1 2 4 5 7 8 10 11
reshape 3 4; reshape 4 3; pick1 | 4 | 3 | 1 | shared | 1 4 7 10
reshape 3 4; reshape 4 3; diag0 | 3 | 4 | 0 | shared | 0 4 8
reshape 3 4; reshape 4 3; diag1 | 2 | 4 | 1 | shared | 1 5
reshape 3 4; reshape 4 3; new0 | 1 4 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 4 3; copy | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2; T | 2 6 | 1 2 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 3 4; reshape 6 2; step0 | 3 2 | 4 1 | 0 | shared | 0 1 4 5 8 9
reshape 3 4; reshape 6 2; rev0 | 6 2 | -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 3 4; reshape 6 2; tail0 | 5 2 | 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2; pick0 | 2 | 1 | 2 | shared | 2 3
reshape 3 4; reshape 6 2; step1 | 6 1 | 2 2 | 0 | shared | 0 2 4 6 8 10
reshape 3 4; reshape 6 2; rev1 | 6 2 | 2 -1 | 1 | shared | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 3 4; reshape 6 2; tail1 | 6 1 | 2 1 | 1 | shared | 1 3 5 7 9 11
reshape 3 4; reshape 6 2; pick1 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
reshape 3 4; reshape 6 2; diag0 | 2 | 3 | 0 | shared | 0 3
reshape 3 4; reshape 6 2; diag1 | 1 | 3 | 1 | shared | 1
reshape 3 4; reshape 6 2; new0 | 1 6 2 | 12 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 6 2; copy | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3; T | 3 2 2 | 1 3 6 | 0 | shared | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 3 4; reshape 2 2 3; step0 | 1 2 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 3 4; reshape 2 2 3; rev0 | 2 2 3 | -6 3 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 3 4; reshape 2 2 3; tail0 | 1 2 3 | 6 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3; pick0 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 3 4; reshape 2 2 3; step1 | 2 1 3 | 6 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 3 4; reshape 2 2 3; rev1 | 2 2 3 | 6 -3 1 | 3 | shared | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 3 4; reshape 2 2 3; tail1 | 2 1 3 | 6 3 1 | 3 | shared | 3 4 5 9 10 11
reshape 3 4; reshape 2 2 3; pick1 | 2 3 | 6 1 | 3 | shared | 3 4 5 9 10 11
reshape 3 4; reshape 2 2 3; diag0 | 2 2 | 6 4 | 0 | shared | 0 4 6 10
reshape 3 4; reshape 2 2 3; diag1 | 2 2 | 6 4 | 1 | shared | 1 5 7 11
reshape 3 4; reshape 2 2 3; copy | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; T; reshape 12 | 12 | 1 | 0 | apart | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; T; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; T; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; T; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; T; reshape 2 2 3 | 2 2 3 | 2 1 4 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; T; T | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; T; step0 | 2 3 | 2 4 | 0 | shared | 0 4 8 2 6 10
reshape 3 4; T; rev0 | 4 3 | -1 4 | 3 | shared | 3 7 11 2 6 10 1 5 9 0 4 8
reshape 3 4; T; tail0 | 3 3 | 1 4 | 1 | shared | 1 5 9 2 6 10 3 7 11
reshape 3 4; T; pick0 | 3 | 4 | 1 | shared | 1 5 9
reshape 3 4; T; step1 | 4 2 | 1 8 | 0 | shared | 0 8 1 9 2 10 3 11
reshape 3 4; T; rev1 | 4 3 | 1 -4 | 8 | shared | 8 4 0 9 5 1 10 6 2 11 7 3
reshape 3 4; T; tail1 | 4 2 | 1 4 | 4 | shared | 4 8 5 9 6 10 7 11
reshape 3 4; T; pick1 | 4 | 1 | 4 | shared | 4 5 6 7
reshape 3 4; T; diag0 | 3 | 5 | 0 | shared | 0 5 10
reshape 3 4; T; diag1 | 2 | 5 | 4 | shared | 4 9
reshape 3 4; T; new0 | 1 4 3 | 4 1 4 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; T; copy | 4 3 | 3 1 | 0 | apart | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; step0; reshape 8 | 8 | 1 | 0 | apart | 0 1 2 3 8 9 10 11
reshape 3 4; step0; reshape 4 2 | 4 2 | 2 1 | 0 | apart | 0 1 2 3 8 9 10 11
reshape 3 4; step0; T | 4 2 | 1 8 | 0 | shared | 0 8 1 9 2 10 3 11
reshape 3 4; step0; step0 | 1 4 | 16 1 | 0 | shared | 0 1 2 3
reshape 3 4; step0; rev0 | 2 4 | -8 1 | 8 | shared | 8 9 10 11 0 1 2 3
reshape 3 4; step0; tail0 | 1 4 | 8 1 | 8 | shared | 8 9 10 11
reshape 3 4; step0; pick0 | 4 | 1 | 8 | shared | 8 9 10 11
reshape 3 4; step0; step1 | 2 2 | 8 2 | 0 | shared | 0 2 8 10
reshape 3 4; step0; rev1 | 2 4 | 8 -1 | 3 | shared | 3 2 1 0 11 10 9 8
reshape 3 4; step0; tail1 | 2 3 | 8 1 | 1 | shared | 1 2 3 9 10 11
reshape 3 4; step0; pick1 | 2 | 8 | 1 | shared | 1 9
reshape 3 4; step0; diag0 | 2 | 9 | 0 | shared | 0 9
reshape 3 4; step0; diag1 | 2 | 9 | 1 | shared | 1 10
reshape 3 4; step0; new0 | 1 2 4 | 16 8 1 | 0 | shared | 0 1 2 3 8 9 10 11
reshape 3 4; step0; copy | 2 4 | 4 1 | 0 | apart | 0 1 2 3 8 9 10 11
reshape 3 4; rev0; reshape 12 | 12 | 1 | 0 | apart | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; rev0; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; rev0; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; rev0; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; rev0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; rev0; T | 4 3 | 1 -4 | 8 | shared | 8 4 0 9 5 1 10 6 2 11 7 3
reshape 3 4; rev0; step0 | 2 4 | -8 1 | 8 | shared | 8 9 10 11 0 1 2 3
reshape 3 4; rev0; rev0 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; rev0; tail0 | 2 4 | -4 1 | 4 | shared | 4 5 6 7 0 1 2 3
reshape 3 4; rev0; pick0 | 4 | 1 | 4 | shared | 4 5 6 7
reshape 3 4; rev0; step1 | 3 2 | -4 2 | 8 | shared | 8 10 4 6 0 2
reshape 3 4; rev0; rev1 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 3 4; rev0; tail1 | 3 3 | -4 1 | 9 | shared | 9 10 11 5 6 7 1 2 3
reshape 3 4; rev0; pick1 | 3 | -4 | 9 | shared | 9 5 1
reshape 3 4; rev0; diag0 | 3 | -3 | 8 | shared | 8 5 2
reshape 3 4; rev0; diag1 | 3 | -3 | 9 | shared | 9 6 3
reshape 3 4; rev0; new0 | 1 3 4 | -12 -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; rev0; copy | 3 4 | 4 1 | 0 | apart | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; tail0; reshape 8 | 8 | 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 3 4; tail0; reshape 4 2 | 4 2 | 2 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 3 4; tail0; T | 4 2 | 1 4 | 4 | shared | 4 8 5 9 6 10 7 11
reshape 3 4; tail0; step0 | 1 4 | 8 1 | 4 | shared | 4 5 6 7
reshape 3 4; tail0; rev0 | 2 4 | -4 1 | 8 | shared | 8 9 10 11 4 5 6 7
reshape 3 4; tail0; tail0 | 1 4 | 4 1 | 8 | shared | 8 9 10 11
reshape 3 4; tail0; pick0 | 4 | 1 | 8 | shared | 8 9 10 11
reshape 3 4; tail0; step1 | 2 2 | 4 2 | 4 | shared | 4 6 8 10
reshape 3 4; tail0; rev1 | 2 4 | 4 -1 | 7 | shared | 7 6 5 4 11 10 9 8
reshape 3 4; tail0; tail1 | 2 3 | 4 1 | 5 | shared | 5 6 7 9 10 11
reshape 3 4; tail0; pick1 | 2 | 4 | 5 | shared | 5 9
reshape 3 4; tail0; diag0 | 2 | 5 | 4 | shared | 4 9
reshape 3 4; tail0; diag1 | 2 | 5 | 5 | shared | 5 10
reshape 3 4; tail0; new0 | 1 2 4 | 8 4 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 3 4; tail0; copy | 2 4 | 4 1 | 0 | apart | 4 5 6 7 8 9 10 11
reshape 3 4; pick0; reshape 2 2 | 2 2 | 2 1 | 4 | shared | 4 5 6 7
reshape 3 4; pick0; step0 | 2 | 2 | 4 | shared | 4 6
reshape 3 4; pick0; rev0 | 4 | -1 | 7 | shared | 7 6 5 4
reshape 3 4; pick0; tail0 | 3 | 1 | 5 | shared | 5 6 7
reshape 3 4; pick0; pick0 |  |  | 5 | shared | 5
reshape 3 4; pick0; new0 | 1 4 | 4 1 | 4 | shared | 4 5 6 7
reshape 3 4; pick0; copy | 4 | 1 | 0 | apart | 4 5 6 7
reshape 3 4; step1; reshape 6 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 3 4; step1; reshape 2 3 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
reshape 3 4; step1; T | 2 3 | 2 4 | 0 | shared | 0 4 8 2 6 10
reshape 3 4; step1; step0 | 2 2 | 8 2 | 0 | shared | 0 2 8 10
reshape 3 4; step1; rev0 | 3 2 | -4 2 | 8 | shared | 8 10 4 6 0 2
reshape 3 4; step1; tail0 | 2 2 | 4 2 | 4 | shared | 4 6 8 10
reshape 3 4; step1; pick0 | 2 | 2 | 4 | shared | 4 6
reshape 3 4; step1; step1 | 3 1 | 4 4 | 0 | shared | 0 4 8
reshape 3 4; step1; rev1 | 3 2 | 4 -2 | 2 | shared | 2 0 6 4 10 8
reshape 3 4; step1; tail1 | 3 1 | 4 2 | 2 | shared | 2 6 10
reshape 3 4; step1; pick1 | 3 | 4 | 2 | shared | 2 6 10
reshape 3 4; step1; diag0 | 2 | 6 | 0 | shared | 0 6
reshape 3 4; step1; diag1 | 1 | 6 | 2 | shared | 2
reshape 3 4; step1; new0 | 1 3 2 | 12 4 2 | 0 | shared | 0 2 4 6 8 10
reshape 3 4; step1; copy | 3 2 | 2 1 | 0 | apart | 0 2 4 6 8 10
reshape 3 4; rev1; reshape 12 | 12 | 1 | 0 | apart | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; rev1; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; rev1; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; rev1; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; rev1; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; rev1; T | 4 3 | -1 4 | 3 | shared | 3 7 11 2 6 10 1 5 9 0 4 8
reshape 3 4; rev1; step0 | 2 4 | 8 -1 | 3 | shared | 3 2 1 0 11 10 9 8
reshape 3 4; rev1; rev0 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 3 4; rev1; tail0 | 2 4 | 4 -1 | 7 | shared | 7 6 5 4 11 10 9 8
reshape 3 4; rev1; pick0 | 4 | -1 | 7 | shared | 7 6 5 4
reshape 3 4; rev1; step1 | 3 2 | 4 -2 | 3 | shared | 3 1 7 5 11 9
reshape 3 4; rev1; rev1 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; rev1; tail1 | 3 3 | 4 -1 | 2 | shared | 2 1 0 6 5 4 10 9 8
reshape 3 4; rev1; pick1 | 3 | 4 | 2 | shared | 2 6 10
reshape 3 4; rev1; diag0 | 3 | 3 | 3 | shared | 3 6 9
reshape 3 4; rev1; diag1 | 3 | 3 | 2 | shared | 2 5 8
reshape 3 4; rev1; new0 | 1 3 4 | 12 4 -1 | 3 | shared | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; rev1; copy | 3 4 | 4 1 | 0 | apart | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; tail1; reshape 9 | 9 | 1 | 0 | apart | 1 2 3 5 6 7 9 10 11
reshape 3 4; tail1; T | 3 3 | 1 4 | 1 | shared | 1 5 9 2 6 10 3 7 11
reshape 3 4; tail1; step0 | 2 3 | 8 1 | 1 | shared | 1 2 3 9 10 11
reshape 3 4; tail1; rev0 | 3 3 | -4 1 | 9 | shared | 9 10 11 5 6 7 1 2 3
reshape 3 4; tail1; tail0 | 2 3 | 4 1 | 5 | shared | 5 6 7 9 10 11
reshape 3 4; tail1; pick0 | 3 | 1 | 5 | shared | 5 6 7
reshape 3 4; tail1; step1 | 3 2 | 4 2 | 1 | shared | 1 3 5 7 9 11
reshape 3 4; tail1; rev1 | 3 3 | 4 -1 | 3 | shared | 3 2 1 7 6 5 11 10 9
reshape 3 4; tail1; tail1 | 3 2 | 4 1 | 2 | shared | 2 3 6 7 10 11
reshape 3 4; tail1; pick1 | 3 | 4 | 2 | shared | 2 6 10
reshape 3 4; tail1; diag0 | 3 | 5 | 1 | shared | 1 6 11
reshape 3 4; tail1; diag1 | 2 | 5 | 2 | shared | 2 7
reshape 3 4; tail1; new0 | 1 3 3 | 12 4 1 | 1 | shared | 1 2 3 5 6 7 9 10 11
reshape 3 4; tail1; copy | 3 3 | 3 1 | 0 | apart | 1 2 3 5 6 7 9 10 11
reshape 3 4; pick1; step0 | 2 | 8 | 1 | shared | 1 9
reshape 3 4; pick1; rev0 | 3 | -4 | 9 | shared | 9 5 1
reshape 3 4; pick1; tail0 | 2 | 4 | 5 | shared | 5 9
reshape 3 4; pick1; pick0 |  |  | 5 | shared | 5
reshape 3 4; pick1; new0 | 1 3 | 12 4 | 1 | shared | 1 5 9
reshape 3 4; pick1; copy | 3 | 1 | 0 | apart | 1 5 9
reshape 3 4; diag0; step0 | 2 | 10 | 0 | shared | 0 10
reshape 3 4; diag0; rev0 | 3 | -5 | 10 | shared | 10 5 0
reshape 3 4; diag0; tail0 | 2 | 5 | 5 | shared | 5 10
reshape 3 4; diag0; pick0 |  |  | 5 | shared | 5
reshape 3 4; diag0; new0 | 1 3 | 15 5 | 0 | shared | 0 5 10
reshape 3 4; diag0; copy | 3 | 1 | 0 | apart | 0 5 10
reshape 3 4; diag1; step0 | 2 | 10 | 1 | shared | 1 11
reshape 3 4; diag1; rev0 | 3 | -5 | 11 | shared | 11 6 1
reshape 3 4; diag1; tail0 | 2 | 5 | 6 | shared | 6 11
reshape 3 4; diag1; pick0 |  |  | 6 | shared | 6
reshape 3 4; diag1; new0 | 1 3 | 15 5 | 1 | shared | 1 6 11
reshape 3 4; diag1; copy | 3 | 1 | 0 | apart | 1 6 11
reshape 3 4; new0; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; new0; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; new0; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; new0; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; new0; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; new0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; new0; T | 4 3 1 | 1 4 12 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; new0; step1 | 1 2 4 | 12 8 1 | 0 | shared | 0 1 2 3 8 9 10 11
reshape 3 4; new0; rev1 | 1 3 4 | 12 -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; new0; tail1 | 1 2 4 | 12 4 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 3 4; new0; pick1 | 1 4 | 12 1 | 4 | shared | 4 5 6 7
reshape 3 4; new0; diag0 | 1 3 | 12 5 | 0 | shared | 0 5 10
reshape 3 4; new0; diag1 | 1 3 | 12 5 | 1 | shared | 1 6 11
reshape 3 4; new0; copy | 1 3 4 | 12 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; copy; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; copy; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; copy; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; copy; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; copy; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; copy; T | 4 3 | 1 4 | 0 | apart | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 3 4; copy; step0 | 2 4 | 8 1 | 0 | apart | 0 1 2 3 8 9 10 11
reshape 3 4; copy; rev0 | 3 4 | -4 1 | 8 | apart | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 3 4; copy; tail0 | 2 4 | 4 1 | 4 | apart | 4 5 6 7 8 9 10 11
reshape 3 4; copy; pick0 | 4 | 1 | 4 | apart | 4 5 6 7
reshape 3 4; copy; step1 | 3 2 | 4 2 | 0 | apart | 0 2 4 6 8 10
reshape 3 4; copy; rev1 | 3 4 | 4 -1 | 3 | apart | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 3 4; copy; tail1 | 3 3 | 4 1 | 1 | apart | 1 2 3 5 6 7 9 10 11
reshape 3 4; copy; pick1 | 3 | 4 | 1 | apart | 1 5 9
reshape 3 4; copy; diag0 | 3 | 5 | 0 | apart | 0 5 10
reshape 3 4; copy; diag1 | 3 | 5 | 1 | apart | 1 6 11
reshape 3 4; copy; new0 | 1 3 4 | 12 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 3 4; copy; copy | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12; step0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 4 3; reshape 12; rev0 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 4 3; reshape 12; tail0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12; pick0 |  |  | 1 | shared | 1
reshape 4 3; reshape 12; new0 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 12; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 6; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 6; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 6; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 6; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 6; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 6; T | 6 2 | 1 6 | 0 | shared | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 4 3; reshape 2 6; step0 | 1 6 | 12 1 | 0 | shared | 0 1 2 3 4 5
reshape 4 3; reshape 2 6; rev0 | 2 6 | -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 4 3; reshape 2 6; tail0 | 1 6 | 6 1 | 6 | shared | 6 7 8 9 10 11
reshape 4 3; reshape 2 6; pick0 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 4 3; reshape 2 6; step1 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
reshape 4 3; reshape 2 6; rev1 | 2 6 | 6 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 4 3; reshape 2 6; tail1 | 2 5 | 6 1 | 1 | shared | 1 2 3 4 5 7 8 9 10 11
reshape 4 3; reshape 2 6; pick1 | 2 | 6 | 1 | shared | 1 7
reshape 4 3; reshape 2 6; diag0 | 2 | 7 | 0 | shared | 0 7
reshape 4 3; reshape 2 6; diag1 | 2 | 7 | 1 | shared | 1 8
reshape 4 3; reshape 2 6; new0 | 1 2 6 | 12 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 6; copy | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4; T | 4 3 | 1 4 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 4 3; reshape 3 4; step0 | 2 4 | 8 1 | 0 | shared | 0 1 2 3 8 9 10 11
reshape 4 3; reshape 3 4; rev0 | 3 4 | -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 4 3; reshape 3 4; tail0 | 2 4 | 4 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4; pick0 | 4 | 1 | 4 | shared | 4 5 6 7
reshape 4 3; reshape 3 4; step1 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
reshape 4 3; reshape 3 4; rev1 | 3 4 | 4 -1 | 3 | shared | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 4 3; reshape 3 4; tail1 | 3 3 | 4 1 | 1 | shared | 1 2 3 5 6 7 9 10 11
reshape 4 3; reshape 3 4; pick1 | 3 | 4 | 1 | shared | 1 5 9
reshape 4 3; reshape 3 4; diag0 | 3 | 5 | 0 | shared | 0 5 10
reshape 4 3; reshape 3 4; diag1 | 3 | 5 | 1 | shared | 1 6 11
reshape 4 3; reshape 3 4; new0 | 1 3 4 | 12 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 3 4; copy | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2; T | 2 6 | 1 2 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 4 3; reshape 6 2; step0 | 3 2 | 4 1 | 0 | shared | 0 1 4 5 8 9
reshape 4 3; reshape 6 2; rev0 | 6 2 | -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 4 3; reshape 6 2; tail0 | 5 2 | 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2; pick0 | 2 | 1 | 2 | shared | 2 3
reshape 4 3; reshape 6 2; step1 | 6 1 | 2 2 | 0 | shared | 0 2 4 6 8 10
reshape 4 3; reshape 6 2; rev1 | 6 2 | 2 -1 | 1 | shared | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 4 3; reshape 6 2; tail1 | 6 1 | 2 1 | 1 | shared | 1 3 5 7 9 11
reshape 4 3; reshape 6 2; pick1 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
reshape 4 3; reshape 6 2; diag0 | 2 | 3 | 0 | shared | 0 3
reshape 4 3; reshape 6 2; diag1 | 1 | 3 | 1 | shared | 1
reshape 4 3; reshape 6 2; new0 | 1 6 2 | 12 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 6 2; copy | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3; T | 3 2 2 | 1 3 6 | 0 | shared | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 4 3; reshape 2 2 3; step0 | 1 2 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 4 3; reshape 2 2 3; rev0 | 2 2 3 | -6 3 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 4 3; reshape 2 2 3; tail0 | 1 2 3 | 6 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3; pick0 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 4 3; reshape 2 2 3; step1 | 2 1 3 | 6 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 4 3; reshape 2 2 3; rev1 | 2 2 3 | 6 -3 1 | 3 | shared | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 4 3; reshape 2 2 3; tail1 | 2 1 3 | 6 3 1 | 3 | shared | 3 4 5 9 10 11
reshape 4 3; reshape 2 2 3; pick1 | 2 3 | 6 1 | 3 | shared | 3 4 5 9 10 11
reshape 4 3; reshape 2 2 3; diag0 | 2 2 | 6 4 | 0 | shared | 0 4 6 10
reshape 4 3; reshape 2 2 3; diag1 | 2 2 | 6 4 | 1 | shared | 1 5 7 11
reshape 4 3; reshape 2 2 3; copy | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; T; reshape 12 | 12 | 1 | 0 | apart | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; T; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; T; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; T; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; T; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; T; T | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; T; step0 | 2 4 | 2 3 | 0 | shared | 0 3 6 9 2 5 8 11
reshape 4 3; T; rev0 | 3 4 | -1 3 | 2 | shared | 2 5 8 11 1 4 7 10 0 3 6 9
reshape 4 3; T; tail0 | 2 4 | 1 3 | 1 | shared | 1 4 7 10 2 5 8 11
reshape 4 3; T; pick0 | 4 | 3 | 1 | shared | 1 4 7 10
reshape 4 3; T; step1 | 3 2 | 1 6 | 0 | shared | 0 6 1 7 2 8
reshape 4 3; T; rev1 | 3 4 | 1 -3 | 9 | shared | 9 6 3 0 10 7 4 1 11 8 5 2
reshape 4 3; T; tail1 | 3 3 | 1 3 | 3 | shared | 3 6 9 4 7 10 5 8 11
reshape 4 3; T; pick1 | 3 | 1 | 3 | shared | 3 4 5
reshape 4 3; T; diag0 | 3 | 4 | 0 | shared | 0 4 8
reshape 4 3; T; diag1 | 3 | 4 | 3 | shared | 3 7 11
reshape 4 3; T; new0 | 1 3 4 | 3 1 3 | 0 | shared | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; T; copy | 3 4 | 4 1 | 0 | apart | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; step0; reshape 6 | 6 | 1 | 0 | apart | 0 1 2 6 7 8
reshape 4 3; step0; reshape 3 2 | 3 2 | 2 1 | 0 | apart | 0 1 2 6 7 8
reshape 4 3; step0; T | 3 2 | 1 6 | 0 | shared | 0 6 1 7 2 8
reshape 4 3; step0; step0 | 1 3 | 12 1 | 0 | shared | 0 1 2
reshape 4 3; step0; rev0 | 2 3 | -6 1 | 6 | shared | 6 7 8 0 1 2
reshape 4 3; step0; tail0 | 1 3 | 6 1 | 6 | shared | 6 7 8
reshape 4 3; step0; pick0 | 3 | 1 | 6 | shared | 6 7 8
reshape 4 3; step0; step1 | 2 2 | 6 2 | 0 | shared | 0 2 6 8
reshape 4 3; step0; rev1 | 2 3 | 6 -1 | 2 | shared | 2 1 0 8 7 6
reshape 4 3; step0; tail1 | 2 2 | 6 1 | 1 | shared | 1 2 7 8
reshape 4 3; step0; pick1 | 2 | 6 | 1 | shared | 1 7
reshape 4 3; step0; diag0 | 2 | 7 | 0 | shared | 0 7
reshape 4 3; step0; diag1 | 2 | 7 | 1 | shared | 1 8
reshape 4 3; step0; new0 | 1 2 3 | 12 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 4 3; step0; copy | 2 3 | 3 1 | 0 | apart | 0 1 2 6 7 8
reshape 4 3; rev0; reshape 12 | 12 | 1 | 0 | apart | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; rev0; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; rev0; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; rev0; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; rev0; reshape 2 2 3 | 2 2 3 | -6 -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; rev0; T | 3 4 | 1 -3 | 9 | shared | 9 6 3 0 10 7 4 1 11 8 5 2
reshape 4 3; rev0; step0 | 2 3 | -6 1 | 9 | shared | 9 10 11 3 4 5
reshape 4 3; rev0; rev0 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; rev0; tail0 | 3 3 | -3 1 | 6 | shared | 6 7 8 3 4 5 0 1 2
reshape 4 3; rev0; pick0 | 3 | 1 | 6 | shared | 6 7 8
reshape 4 3; rev0; step1 | 4 2 | -3 2 | 9 | shared | 9 11 6 8 3 5 0 2
reshape 4 3; rev0; rev1 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 4 3; rev0; tail1 | 4 2 | -3 1 | 10 | shared | 10 11 7 8 4 5 1 2
reshape 4 3; rev0; pick1 | 4 | -3 | 10 | shared | 10 7 4 1
reshape 4 3; rev0; diag0 | 3 | -2 | 9 | shared | 9 7 5
reshape 4 3; rev0; diag1 | 2 | -2 | 10 | shared | 10 8
reshape 4 3; rev0; new0 | 1 4 3 | -12 -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; rev0; copy | 4 3 | 3 1 | 0 | apart | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; tail0; reshape 9 | 9 | 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
reshape 4 3; tail0; T | 3 3 | 1 3 | 3 | shared | 3 6 9 4 7 10 5 8 11
reshape 4 3; tail0; step0 | 2 3 | 6 1 | 3 | shared | 3 4 5 9 10 11
reshape 4 3; tail0; rev0 | 3 3 | -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5
reshape 4 3; tail0; tail0 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 4 3; tail0; pick0 | 3 | 1 | 6 | shared | 6 7 8
reshape 4 3; tail0; step1 | 3 2 | 3 2 | 3 | shared | 3 5 6 8 9 11
reshape 4 3; tail0; rev1 | 3 3 | 3 -1 | 5 | shared | 5 4 3 8 7 6 11 10 9
reshape 4 3; tail0; tail1 | 3 2 | 3 1 | 4 | shared | 4 5 7 8 10 11
reshape 4 3; tail0; pick1 | 3 | 3 | 4 | shared | 4 7 10
reshape 4 3; tail0; diag0 | 3 | 4 | 3 | shared | 3 7 11
reshape 4 3; tail0; diag1 | 2 | 4 | 4 | shared | 4 8
reshape 4 3; tail0; new0 | 1 3 3 | 9 3 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
reshape 4 3; tail0; copy | 3 3 | 3 1 | 0 | apart | 3 4 5 6 7 8 9 10 11
reshape 4 3; pick0; step0 | 2 | 2 | 3 | shared | 3 5
reshape 4 3; pick0; rev0 | 3 | -1 | 5 | shared | 5 4 3
reshape 4 3; pick0; tail0 | 2 | 1 | 4 | shared | 4 5
reshape 4 3; pick0; pick0 |  |  | 4 | shared | 4
reshape 4 3; pick0; new0 | 1 3 | 3 1 | 3 | shared | 3 4 5
reshape 4 3; pick0; copy | 3 | 1 | 0 | apart | 3 4 5
reshape 4 3; step1; reshape 8 | 8 | 1 | 0 | apart | 0 2 3 5 6 8 9 11
reshape 4 3; step1; reshape 2 4 | 2 4 | 4 1 | 0 | apart | 0 2 3 5 6 8 9 11
reshape 4 3; step1; T | 2 4 | 2 3 | 0 | shared | 0 3 6 9 2 5 8 11
reshape 4 3; step1; step0 | 2 2 | 6 2 | 0 | shared | 0 2 6 8
reshape 4 3; step1; rev0 | 4 2 | -3 2 | 9 | shared | 9 11 6 8 3 5 0 2
reshape 4 3; step1; tail0 | 3 2 | 3 2 | 3 | shared | 3 5 6 8 9 11
reshape 4 3; step1; pick0 | 2 | 2 | 3 | shared | 3 5
reshape 4 3; step1; step1 | 4 1 | 3 4 | 0 | shared | 0 3 6 9
reshape 4 3; step1; rev1 | 4 2 | 3 -2 | 2 | shared | 2 0 5 3 8 6 11 9
reshape 4 3; step1; tail1 | 4 1 | 3 2 | 2 | shared | 2 5 8 11
reshape 4 3; step1; pick1 | 4 | 3 | 2 | shared | 2 5 8 11
reshape 4 3; step1; diag0 | 2 | 5 | 0 | shared | 0 5
reshape 4 3; step1; diag1 | 1 | 5 | 2 | shared | 2
reshape 4 3; step1; new0 | 1 4 2 | 12 3 2 | 0 | shared | 0 2 3 5 6 8 9 11
reshape 4 3; step1; copy | 4 2 | 2 1 | 0 | apart | 0 2 3 5 6 8 9 11
reshape 4 3; rev1; reshape 12 | 12 | 1 | 0 | apart | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; rev1; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; rev1; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; rev1; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; rev1; reshape 2 2 3 | 2 2 3 | 6 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; rev1; T | 3 4 | -1 3 | 2 | shared | 2 5 8 11 1 4 7 10 0 3 6 9
reshape 4 3; rev1; step0 | 2 3 | 6 -1 | 2 | shared | 2 1 0 8 7 6
reshape 4 3; rev1; rev0 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 4 3; rev1; tail0 | 3 3 | 3 -1 | 5 | shared | 5 4 3 8 7 6 11 10 9
reshape 4 3; rev1; pick0 | 3 | -1 | 5 | shared | 5 4 3
reshape 4 3; rev1; step1 | 4 2 | 3 -2 | 2 | shared | 2 0 5 3 8 6 11 9
reshape 4 3; rev1; rev1 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; rev1; tail1 | 4 2 | 3 -1 | 1 | shared | 1 0 4 3 7 6 10 9
reshape 4 3; rev1; pick1 | 4 | 3 | 1 | shared | 1 4 7 10
reshape 4 3; rev1; diag0 | 3 | 2 | 2 | shared | 2 4 6
reshape 4 3; rev1; diag1 | 2 | 2 | 1 | shared | 1 3
reshape 4 3; rev1; new0 | 1 4 3 | 12 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; rev1; copy | 4 3 | 3 1 | 0 | apart | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; tail1; reshape 8 | 8 | 1 | 0 | apart | 1 2 4 5 7 8 10 11
reshape 4 3; tail1; reshape 2 4 | 2 4 | 4 1 | 0 | apart | 1 2 4 5 7 8 10 11
reshape 4 3; tail1; T | 2 4 | 1 3 | 1 | shared | 1 4 7 10 2 5 8 11
reshape 4 3; tail1; step0 | 2 2 | 6 1 | 1 | shared | 1 2 7 8
reshape 4 3; tail1; rev0 | 4 2 | -3 1 | 10 | shared | 10 11 7 8 4 5 1 2
reshape 4 3; tail1; tail0 | 3 2 | 3 1 | 4 | shared | 4 5 7 8 10 11
reshape 4 3; tail1; pick0 | 2 | 1 | 4 | shared | 4 5
reshape 4 3; tail1; step1 | 4 1 | 3 2 | 1 | shared | 1 4 7 10
reshape 4 3; tail1; rev1 | 4 2 | 3 -1 | 2 | shared | 2 1 5 4 8 7 11 10
reshape 4 3; tail1; tail1 | 4 1 | 3 1 | 2 | shared | 2 5 8 11
reshape 4 3; tail1; pick1 | 4 | 3 | 2 | shared | 2 5 8 11
reshape 4 3; tail1; diag0 | 2 | 4 | 1 | shared | 1 5
reshape 4 3; tail1; diag1 | 1 | 4 | 2 | shared | 2
reshape 4 3; tail1; new0 | 1 4 2 | 12 3 1 | 1 | shared | 1 2 4 5 7 8 10 11
reshape 4 3; tail1; copy | 4 2 | 2 1 | 0 | apart | 1 2 4 5 7 8 10 11
reshape 4 3; pick1; reshape 2 2 | 2 2 | 6 3 | 1 | shared | 1 4 7 10
reshape 4 3; pick1; step0 | 2 | 6 | 1 | shared | 1 7
reshape 4 3; pick1; rev0 | 4 | -3 | 10 | shared | 10 7 4 1
reshape 4 3; pick1; tail0 | 3 | 3 | 4 | shared | 4 7 10
reshape 4 3; pick1; pick0 |  |  | 4 | shared | 4
reshape 4 3; pick1; new0 | 1 4 | 12 3 | 1 | shared | 1 4 7 10
reshape 4 3; pick1; copy | 4 | 1 | 0 | apart | 1 4 7 10
reshape 4 3; diag0; step0 | 2 | 8 | 0 | shared | 0 8
reshape 4 3; diag0; rev0 | 3 | -4 | 8 | shared | 8 4 0
reshape 4 3; diag0; tail0 | 2 | 4 | 4 | shared | 4 8
reshape 4 3; diag0; pick0 |  |  | 4 | shared | 4
reshape 4 3; diag0; new0 | 1 3 | 12 4 | 0 | shared | 0 4 8
reshape 4 3; diag0; copy | 3 | 1 | 0 | apart | 0 4 8
reshape 4 3; diag1; step0 | 1 | 8 | 1 | shared | 1
reshape 4 3; diag1; rev0 | 2 | -4 | 5 | shared | 5 1
reshape 4 3; diag1; tail0 | 1 | 4 | 5 | shared | 5
reshape 4 3; diag1; pick0 |  |  | 5 | shared | 5
reshape 4 3; diag1; new0 | 1 2 | 8 4 | 1 | shared | 1 5
reshape 4 3; diag1; copy | 2 | 1 | 0 | apart | 1 5
reshape 4 3; new0; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; new0; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; new0; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; new0; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; new0; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; new0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; new0; T | 3 4 1 | 1 3 12 | 0 | shared | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; new0; step1 | 1 2 3 | 12 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 4 3; new0; rev1 | 1 4 3 | 12 -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; new0; tail1 | 1 3 3 | 12 3 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
reshape 4 3; new0; pick1 | 1 3 | 12 1 | 3 | shared | 3 4 5
reshape 4 3; new0; diag0 | 1 3 | 12 4 | 0 | shared | 0 4 8
reshape 4 3; new0; diag1 | 1 2 | 12 4 | 1 | shared | 1 5
reshape 4 3; new0; copy | 1 4 3 | 12 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; copy; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; copy; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; copy; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; copy; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; copy; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; copy; T | 3 4 | 1 3 | 0 | apart | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 4 3; copy; step0 | 2 3 | 6 1 | 0 | apart | 0 1 2 6 7 8
reshape 4 3; copy; rev0 | 4 3 | -3 1 | 9 | apart | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 4 3; copy; tail0 | 3 3 | 3 1 | 3 | apart | 3 4 5 6 7 8 9 10 11
reshape 4 3; copy; pick0 | 3 | 1 | 3 | apart | 3 4 5
reshape 4 3; copy; step1 | 4 2 | 3 2 | 0 | apart | 0 2 3 5 6 8 9 11
reshape 4 3; copy; rev1 | 4 3 | 3 -1 | 2 | apart | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 4 3; copy; tail1 | 4 2 | 3 1 | 1 | apart | 1 2 4 5 7 8 10 11
reshape 4 3; copy; pick1 | 4 | 3 | 1 | apart | 1 4 7 10
reshape 4 3; copy; diag0 | 3 | 4 | 0 | apart | 0 4 8
reshape 4 3; copy; diag1 | 2 | 4 | 1 | apart | 1 5
reshape 4 3; copy; new0 | 1 4 3 | 12 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 4 3; copy; copy | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12; step0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; reshape 12; rev0 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 6 2; reshape 12; tail0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12; pick0 |  |  | 1 | shared | 1
reshape 6 2; reshape 12; new0 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 12; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 6; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 6; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 6; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 6; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 6; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 6; T | 6 2 | 1 6 | 0 | shared | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 6 2; reshape 2 6; step0 | 1 6 | 12 1 | 0 | shared | 0 1 2 3 4 5
reshape 6 2; reshape 2 6; rev0 | 2 6 | -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 6 2; reshape 2 6; tail0 | 1 6 | 6 1 | 6 | shared | 6 7 8 9 10 11
reshape 6 2; reshape 2 6; pick0 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 6 2; reshape 2 6; step1 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; reshape 2 6; rev1 | 2 6 | 6 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 6 2; reshape 2 6; tail1 | 2 5 | 6 1 | 1 | shared | 1 2 3 4 5 7 8 9 10 11
reshape 6 2; reshape 2 6; pick1 | 2 | 6 | 1 | shared | 1 7
reshape 6 2; reshape 2 6; diag0 | 2 | 7 | 0 | shared | 0 7
reshape 6 2; reshape 2 6; diag1 | 2 | 7 | 1 | shared | 1 8
reshape 6 2; reshape 2 6; new0 | 1 2 6 | 12 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 6; copy | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4; T | 4 3 | 1 4 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 6 2; reshape 3 4; step0 | 2 4 | 8 1 | 0 | shared | 0 1 2 3 8 9 10 11
reshape 6 2; reshape 3 4; rev0 | 3 4 | -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 6 2; reshape 3 4; tail0 | 2 4 | 4 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4; pick0 | 4 | 1 | 4 | shared | 4 5 6 7
reshape 6 2; reshape 3 4; step1 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; reshape 3 4; rev1 | 3 4 | 4 -1 | 3 | shared | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 6 2; reshape 3 4; tail1 | 3 3 | 4 1 | 1 | shared | 1 2 3 5 6 7 9 10 11
reshape 6 2; reshape 3 4; pick1 | 3 | 4 | 1 | shared | 1 5 9
reshape 6 2; reshape 3 4; diag0 | 3 | 5 | 0 | shared | 0 5 10
reshape 6 2; reshape 3 4; diag1 | 3 | 5 | 1 | shared | 1 6 11
reshape 6 2; reshape 3 4; new0 | 1 3 4 | 12 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 3 4; copy | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3; T | 3 4 | 1 3 | 0 | shared | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 6 2; reshape 4 3; step0 | 2 3 | 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 6 2; reshape 4 3; rev0 | 4 3 | -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 6 2; reshape 4 3; tail0 | 3 3 | 3 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3; pick0 | 3 | 1 | 3 | shared | 3 4 5
reshape 6 2; reshape 4 3; step1 | 4 2 | 3 2 | 0 | shared | 0 2 3 5 6 8 9 11
reshape 6 2; reshape 4 3; rev1 | 4 3 | 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 6 2; reshape 4 3; tail1 | 4 2 | 3 1 | 1 | shared | 1 2 4 5 7 8 10 11
reshape 6 2; reshape 4 3; pick1 | 4 | 3 | 1 | shared | 1 4 7 10
reshape 6 2; reshape 4 3; diag0 | 3 | 4 | 0 | shared | 0 4 8
reshape 6 2; reshape 4 3; diag1 | 2 | 4 | 1 | shared | 1 5
reshape 6 2; reshape 4 3; new0 | 1 4 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 4 3; copy | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3; T | 3 2 2 | 1 3 6 | 0 | shared | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 6 2; reshape 2 2 3; step0 | 1 2 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 6 2; reshape 2 2 3; rev0 | 2 2 3 | -6 3 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 6 2; reshape 2 2 3; tail0 | 1 2 3 | 6 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3; pick0 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 6 2; reshape 2 2 3; step1 | 2 1 3 | 6 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 6 2; reshape 2 2 3; rev1 | 2 2 3 | 6 -3 1 | 3 | shared | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 6 2; reshape 2 2 3; tail1 | 2 1 3 | 6 3 1 | 3 | shared | 3 4 5 9 10 11
reshape 6 2; reshape 2 2 3; pick1 | 2 3 | 6 1 | 3 | shared | 3 4 5 9 10 11
reshape 6 2; reshape 2 2 3; diag0 | 2 2 | 6 4 | 0 | shared | 0 4 6 10
reshape 6 2; reshape 2 2 3; diag1 | 2 2 | 6 4 | 1 | shared | 1 5 7 11
reshape 6 2; reshape 2 2 3; copy | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; T; reshape 12 | 12 | 1 | 0 | apart | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; T; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; T; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; T; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; T; reshape 2 2 3 | 2 2 3 | 1 6 2 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; T; T | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; T; step0 | 1 6 | 2 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; T; rev0 | 2 6 | -1 2 | 1 | shared | 1 3 5 7 9 11 0 2 4 6 8 10
reshape 6 2; T; tail0 | 1 6 | 1 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; T; pick0 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; T; step1 | 2 3 | 1 4 | 0 | shared | 0 4 8 1 5 9
reshape 6 2; T; rev1 | 2 6 | 1 -2 | 10 | shared | 10 8 6 4 2 0 11 9 7 5 3 1
reshape 6 2; T; tail1 | 2 5 | 1 2 | 2 | shared | 2 4 6 8 10 3 5 7 9 11
reshape 6 2; T; pick1 | 2 | 1 | 2 | shared | 2 3
reshape 6 2; T; diag0 | 2 | 3 | 0 | shared | 0 3
reshape 6 2; T; diag1 | 2 | 3 | 2 | shared | 2 5
reshape 6 2; T; new0 | 1 2 6 | 2 1 2 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; T; copy | 2 6 | 6 1 | 0 | apart | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; step0; reshape 6 | 6 | 1 | 0 | apart | 0 1 4 5 8 9
reshape 6 2; step0; reshape 2 3 | 2 3 | 3 1 | 0 | apart | 0 1 4 5 8 9
reshape 6 2; step0; T | 2 3 | 1 4 | 0 | shared | 0 4 8 1 5 9
reshape 6 2; step0; step0 | 2 2 | 8 1 | 0 | shared | 0 1 8 9
reshape 6 2; step0; rev0 | 3 2 | -4 1 | 8 | shared | 8 9 4 5 0 1
reshape 6 2; step0; tail0 | 2 2 | 4 1 | 4 | shared | 4 5 8 9
reshape 6 2; step0; pick0 | 2 | 1 | 4 | shared | 4 5
reshape 6 2; step0; step1 | 3 1 | 4 2 | 0 | shared | 0 4 8
reshape 6 2; step0; rev1 | 3 2 | 4 -1 | 1 | shared | 1 0 5 4 9 8
reshape 6 2; step0; tail1 | 3 1 | 4 1 | 1 | shared | 1 5 9
reshape 6 2; step0; pick1 | 3 | 4 | 1 | shared | 1 5 9
reshape 6 2; step0; diag0 | 2 | 5 | 0 | shared | 0 5
reshape 6 2; step0; diag1 | 1 | 5 | 1 | shared | 1
reshape 6 2; step0; new0 | 1 3 2 | 12 4 1 | 0 | shared | 0 1 4 5 8 9
reshape 6 2; step0; copy | 3 2 | 2 1 | 0 | apart | 0 1 4 5 8 9
reshape 6 2; rev0; reshape 12 | 12 | 1 | 0 | apart | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; rev0; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; rev0; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; rev0; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; rev0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; rev0; T | 2 6 | 1 -2 | 10 | shared | 10 8 6 4 2 0 11 9 7 5 3 1
reshape 6 2; rev0; step0 | 3 2 | -4 1 | 10 | shared | 10 11 6 7 2 3
reshape 6 2; rev0; rev0 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; rev0; tail0 | 5 2 | -2 1 | 8 | shared | 8 9 6 7 4 5 2 3 0 1
reshape 6 2; rev0; pick0 | 2 | 1 | 8 | shared | 8 9
reshape 6 2; rev0; step1 | 6 1 | -2 2 | 10 | shared | 10 8 6 4 2 0
reshape 6 2; rev0; rev1 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 6 2; rev0; tail1 | 6 1 | -2 1 | 11 | shared | 11 9 7 5 3 1
reshape 6 2; rev0; pick1 | 6 | -2 | 11 | shared | 11 9 7 5 3 1
reshape 6 2; rev0; diag0 | 2 | -1 | 10 | shared | 10 9
reshape 6 2; rev0; diag1 | 1 | -1 | 11 | shared | 11
reshape 6 2; rev0; new0 | 1 6 2 | -12 -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; rev0; copy | 6 2 | 2 1 | 0 | apart | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; tail0; reshape 10 | 10 | 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 6 2; tail0; reshape 2 5 | 2 5 | 5 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 6 2; tail0; T | 2 5 | 1 2 | 2 | shared | 2 4 6 8 10 3 5 7 9 11
reshape 6 2; tail0; step0 | 3 2 | 4 1 | 2 | shared | 2 3 6 7 10 11
reshape 6 2; tail0; rev0 | 5 2 | -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3
reshape 6 2; tail0; tail0 | 4 2 | 2 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 6 2; tail0; pick0 | 2 | 1 | 4 | shared | 4 5
reshape 6 2; tail0; step1 | 5 1 | 2 2 | 2 | shared | 2 4 6 8 10
reshape 6 2; tail0; rev1 | 5 2 | 2 -1 | 3 | shared | 3 2 5 4 7 6 9 8 11 10
reshape 6 2; tail0; tail1 | 5 1 | 2 1 | 3 | shared | 3 5 7 9 11
reshape 6 2; tail0; pick1 | 5 | 2 | 3 | shared | 3 5 7 9 11
reshape 6 2; tail0; diag0 | 2 | 3 | 2 | shared | 2 5
reshape 6 2; tail0; diag1 | 1 | 3 | 3 | shared | 3
reshape 6 2; tail0; new0 | 1 5 2 | 10 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 6 2; tail0; copy | 5 2 | 2 1 | 0 | apart | 2 3 4 5 6 7 8 9 10 11
reshape 6 2; pick0; step0 | 1 | 2 | 2 | shared | 2
reshape 6 2; pick0; rev0 | 2 | -1 | 3 | shared | 3 2
reshape 6 2; pick0; tail0 | 1 | 1 | 3 | shared | 3
reshape 6 2; pick0; pick0 |  |  | 3 | shared | 3
reshape 6 2; pick0; new0 | 1 2 | 2 1 | 2 | shared | 2 3
reshape 6 2; pick0; copy | 2 | 1 | 0 | apart | 2 3
reshape 6 2; step1; reshape 6 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; step1; reshape 2 3 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; step1; reshape 3 2 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; step1; T | 1 6 | 2 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; step1; step0 | 3 1 | 4 2 | 0 | shared | 0 4 8
reshape 6 2; step1; rev0 | 6 1 | -2 2 | 10 | shared | 10 8 6 4 2 0
reshape 6 2; step1; tail0 | 5 1 | 2 2 | 2 | shared | 2 4 6 8 10
reshape 6 2; step1; pick0 | 1 | 2 | 2 | shared | 2
reshape 6 2; step1; diag0 | 1 | 4 | 0 | shared | 0
reshape 6 2; step1; new0 | 1 6 1 | 12 2 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; step1; copy | 6 1 | 1 1 | 0 | apart | 0 2 4 6 8 10
reshape 6 2; rev1; reshape 12 | 12 | 1 | 0 | apart | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; rev1; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; rev1; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; rev1; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; rev1; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; rev1; T | 2 6 | -1 2 | 1 | shared | 1 3 5 7 9 11 0 2 4 6 8 10
reshape 6 2; rev1; step0 | 3 2 | 4 -1 | 1 | shared | 1 0 5 4 9 8
reshape 6 2; rev1; rev0 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 6 2; rev1; tail0 | 5 2 | 2 -1 | 3 | shared | 3 2 5 4 7 6 9 8 11 10
reshape 6 2; rev1; pick0 | 2 | -1 | 3 | shared | 3 2
reshape 6 2; rev1; step1 | 6 1 | 2 -2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; rev1; rev1 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; rev1; tail1 | 6 1 | 2 -1 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; rev1; pick1 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 6 2; rev1; diag0 | 2 | 1 | 1 | shared | 1 2
reshape 6 2; rev1; diag1 | 1 | 1 | 0 | shared | 0
reshape 6 2; rev1; new0 | 1 6 2 | 12 2 -1 | 1 | shared | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; rev1; copy | 6 2 | 2 1 | 0 | apart | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; tail1; reshape 6 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; tail1; reshape 2 3 | 2 3 | 6 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; tail1; reshape 3 2 | 3 2 | 4 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; tail1; T | 1 6 | 1 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; tail1; step0 | 3 1 | 4 1 | 1 | shared | 1 5 9
reshape 6 2; tail1; rev0 | 6 1 | -2 1 | 11 | shared | 11 9 7 5 3 1
reshape 6 2; tail1; tail0 | 5 1 | 2 1 | 3 | shared | 3 5 7 9 11
reshape 6 2; tail1; pick0 | 1 | 1 | 3 | shared | 3
reshape 6 2; tail1; diag0 | 1 | 3 | 1 | shared | 1
reshape 6 2; tail1; new0 | 1 6 1 | 12 2 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; tail1; copy | 6 1 | 1 1 | 0 | apart | 1 3 5 7 9 11
reshape 6 2; pick1; reshape 2 3 | 2 3 | 6 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; pick1; reshape 3 2 | 3 2 | 4 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; pick1; step0 | 3 | 4 | 1 | shared | 1 5 9
reshape 6 2; pick1; rev0 | 6 | -2 | 11 | shared | 11 9 7 5 3 1
reshape 6 2; pick1; tail0 | 5 | 2 | 3 | shared | 3 5 7 9 11
reshape 6 2; pick1; pick0 |  |  | 3 | shared | 3
reshape 6 2; pick1; new0 | 1 6 | 12 2 | 1 | shared | 1 3 5 7 9 11
reshape 6 2; pick1; copy | 6 | 1 | 0 | apart | 1 3 5 7 9 11
reshape 6 2; diag0; step0 | 1 | 6 | 0 | shared | 0
reshape 6 2; diag0; rev0 | 2 | -3 | 3 | shared | 3 0
reshape 6 2; diag0; tail0 | 1 | 3 | 3 | shared | 3
reshape 6 2; diag0; pick0 |  |  | 3 | shared | 3
reshape 6 2; diag0; new0 | 1 2 | 6 3 | 0 | shared | 0 3
reshape 6 2; diag0; copy | 2 | 1 | 0 | apart | 0 3
reshape 6 2; diag1; new0 | 1 1 | 1 1 | 1 | shared | 1
reshape 6 2; diag1; copy | 1 | 1 | 0 | apart | 1
reshape 6 2; new0; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; new0; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; new0; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; new0; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; new0; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; new0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; new0; T | 2 6 1 | 1 2 12 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; new0; step1 | 1 3 2 | 12 4 1 | 0 | shared | 0 1 4 5 8 9
reshape 6 2; new0; rev1 | 1 6 2 | 12 -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; new0; tail1 | 1 5 2 | 12 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 6 2; new0; pick1 | 1 2 | 12 1 | 2 | shared | 2 3
reshape 6 2; new0; diag0 | 1 2 | 12 3 | 0 | shared | 0 3
reshape 6 2; new0; diag1 | 1 1 | 12 3 | 1 | shared | 1
reshape 6 2; new0; copy | 1 6 2 | 12 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy; T | 2 6 | 1 2 | 0 | apart | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 6 2; copy; step0 | 3 2 | 4 1 | 0 | apart | 0 1 4 5 8 9
reshape 6 2; copy; rev0 | 6 2 | -2 1 | 10 | apart | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 6 2; copy; tail0 | 5 2 | 2 1 | 2 | apart | 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy; pick0 | 2 | 1 | 2 | apart | 2 3
reshape 6 2; copy; step1 | 6 1 | 2 2 | 0 | apart | 0 2 4 6 8 10
reshape 6 2; copy; rev1 | 6 2 | 2 -1 | 1 | apart | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 6 2; copy; tail1 | 6 1 | 2 1 | 1 | apart | 1 3 5 7 9 11
reshape 6 2; copy; pick1 | 6 | 2 | 1 | apart | 1 3 5 7 9 11
reshape 6 2; copy; diag0 | 2 | 3 | 0 | apart | 0 3
reshape 6 2; copy; diag1 | 1 | 3 | 1 | apart | 1
reshape 6 2; copy; new0 | 1 6 2 | 12 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 6 2; copy; copy | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12; step0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 2 3; reshape 12; rev0 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
reshape 2 2 3; reshape 12; tail0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12; pick0 |  |  | 1 | shared | 1
reshape 2 2 3; reshape 12; new0 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 12; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; T | 6 2 | 1 6 | 0 | shared | 0 6 1 7 2 8 3 9 4 10 5 11
reshape 2 2 3; reshape 2 6; step0 | 1 6 | 12 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 2 3; reshape 2 6; rev0 | 2 6 | -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; reshape 2 6; tail0 | 1 6 | 6 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; pick0 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; step1 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 2 3; reshape 2 6; rev1 | 2 6 | 6 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
reshape 2 2 3; reshape 2 6; tail1 | 2 5 | 6 1 | 1 | shared | 1 2 3 4 5 7 8 9 10 11
reshape 2 2 3; reshape 2 6; pick1 | 2 | 6 | 1 | shared | 1 7
reshape 2 2 3; reshape 2 6; diag0 | 2 | 7 | 0 | shared | 0 7
reshape 2 2 3; reshape 2 6; diag1 | 2 | 7 | 1 | shared | 1 8
reshape 2 2 3; reshape 2 6; new0 | 1 2 6 | 12 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 2 6; copy | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4; T | 4 3 | 1 4 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
reshape 2 2 3; reshape 3 4; step0 | 2 4 | 8 1 | 0 | shared | 0 1 2 3 8 9 10 11
reshape 2 2 3; reshape 3 4; rev0 | 3 4 | -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
reshape 2 2 3; reshape 3 4; tail0 | 2 4 | 4 1 | 4 | shared | 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4; pick0 | 4 | 1 | 4 | shared | 4 5 6 7
reshape 2 2 3; reshape 3 4; step1 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 2 3; reshape 3 4; rev1 | 3 4 | 4 -1 | 3 | shared | 3 2 1 0 7 6 5 4 11 10 9 8
reshape 2 2 3; reshape 3 4; tail1 | 3 3 | 4 1 | 1 | shared | 1 2 3 5 6 7 9 10 11
reshape 2 2 3; reshape 3 4; pick1 | 3 | 4 | 1 | shared | 1 5 9
reshape 2 2 3; reshape 3 4; diag0 | 3 | 5 | 0 | shared | 0 5 10
reshape 2 2 3; reshape 3 4; diag1 | 3 | 5 | 1 | shared | 1 6 11
reshape 2 2 3; reshape 3 4; new0 | 1 3 4 | 12 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 3 4; copy | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3; T | 3 4 | 1 3 | 0 | shared | 0 3 6 9 1 4 7 10 2 5 8 11
reshape 2 2 3; reshape 4 3; step0 | 2 3 | 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 2 2 3; reshape 4 3; rev0 | 4 3 | -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 2 2 3; reshape 4 3; tail0 | 3 3 | 3 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3; pick0 | 3 | 1 | 3 | shared | 3 4 5
reshape 2 2 3; reshape 4 3; step1 | 4 2 | 3 2 | 0 | shared | 0 2 3 5 6 8 9 11
reshape 2 2 3; reshape 4 3; rev1 | 4 3 | 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
reshape 2 2 3; reshape 4 3; tail1 | 4 2 | 3 1 | 1 | shared | 1 2 4 5 7 8 10 11
reshape 2 2 3; reshape 4 3; pick1 | 4 | 3 | 1 | shared | 1 4 7 10
reshape 2 2 3; reshape 4 3; diag0 | 3 | 4 | 0 | shared | 0 4 8
reshape 2 2 3; reshape 4 3; diag1 | 2 | 4 | 1 | shared | 1 5
reshape 2 2 3; reshape 4 3; new0 | 1 4 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 4 3; copy | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2; T | 2 6 | 1 2 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
reshape 2 2 3; reshape 6 2; step0 | 3 2 | 4 1 | 0 | shared | 0 1 4 5 8 9
reshape 2 2 3; reshape 6 2; rev0 | 6 2 | -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
reshape 2 2 3; reshape 6 2; tail0 | 5 2 | 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2; pick0 | 2 | 1 | 2 | shared | 2 3
reshape 2 2 3; reshape 6 2; step1 | 6 1 | 2 2 | 0 | shared | 0 2 4 6 8 10
reshape 2 2 3; reshape 6 2; rev1 | 6 2 | 2 -1 | 1 | shared | 1 0 3 2 5 4 7 6 9 8 11 10
reshape 2 2 3; reshape 6 2; tail1 | 6 1 | 2 1 | 1 | shared | 1 3 5 7 9 11
reshape 2 2 3; reshape 6 2; pick1 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
reshape 2 2 3; reshape 6 2; diag0 | 2 | 3 | 0 | shared | 0 3
reshape 2 2 3; reshape 6 2; diag1 | 1 | 3 | 1 | shared | 1
reshape 2 2 3; reshape 6 2; new0 | 1 6 2 | 12 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; reshape 6 2; copy | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; T; reshape 12 | 12 | 1 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; T; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; T; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; T; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; T; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; T; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; T; T | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; T; step0 | 2 2 2 | 2 3 6 | 0 | shared | 0 6 3 9 2 8 5 11
reshape 2 2 3; T; rev0 | 3 2 2 | -1 3 6 | 2 | shared | 2 8 5 11 1 7 4 10 0 6 3 9
reshape 2 2 3; T; tail0 | 2 2 2 | 1 3 6 | 1 | shared | 1 7 4 10 2 8 5 11
reshape 2 2 3; T; pick0 | 2 2 | 3 6 | 1 | shared | 1 7 4 10
reshape 2 2 3; T; step1 | 3 1 2 | 1 6 6 | 0 | shared | 0 6 1 7 2 8
reshape 2 2 3; T; rev1 | 3 2 2 | 1 -3 6 | 3 | shared | 3 9 0 6 4 10 1 7 5 11 2 8
reshape 2 2 3; T; tail1 | 3 1 2 | 1 3 6 | 3 | shared | 3 9 4 10 5 11
reshape 2 2 3; T; pick1 | 3 2 | 1 6 | 3 | shared | 3 9 4 10 5 11
reshape 2 2 3; T; diag0 | 3 2 | 1 9 | 0 | shared | 0 9 1 10 2 11
reshape 2 2 3; T; diag1 | 3 1 | 1 9 | 6 | shared | 6 7 8
reshape 2 2 3; T; copy | 3 2 2 | 4 2 1 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; step0; reshape 6 | 6 | 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 2 3; step0; reshape 2 3 | 2 3 | 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 2 3; step0; reshape 3 2 | 3 2 | 2 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 2 3; step0; T | 3 2 1 | 1 3 12 | 0 | shared | 0 3 1 4 2 5
reshape 2 2 3; step0; step1 | 1 1 3 | 12 6 1 | 0 | shared | 0 1 2
reshape 2 2 3; step0; rev1 | 1 2 3 | 12 -3 1 | 3 | shared | 3 4 5 0 1 2
reshape 2 2 3; step0; tail1 | 1 1 3 | 12 3 1 | 3 | shared | 3 4 5
reshape 2 2 3; step0; pick1 | 1 3 | 12 1 | 3 | shared | 3 4 5
reshape 2 2 3; step0; diag0 | 1 2 | 12 4 | 0 | shared | 0 4
reshape 2 2 3; step0; diag1 | 1 2 | 12 4 | 1 | shared | 1 5
reshape 2 2 3; step0; copy | 1 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5
reshape 2 2 3; rev0; reshape 12 | 12 | 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; rev0; reshape 2 6 | 2 6 | -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; rev0; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; rev0; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; rev0; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; rev0; T | 3 2 2 | 1 3 -6 | 6 | shared | 6 0 9 3 7 1 10 4 8 2 11 5
reshape 2 2 3; rev0; step0 | 1 2 3 | -12 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; rev0; rev0 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; rev0; tail0 | 1 2 3 | -6 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 2 3; rev0; pick0 | 2 3 | 3 1 | 0 | shared | 0 1 2 3 4 5
reshape 2 2 3; rev0; step1 | 2 1 3 | -6 6 1 | 6 | shared | 6 7 8 0 1 2
reshape 2 2 3; rev0; rev1 | 2 2 3 | -6 -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 2 2 3; rev0; tail1 | 2 1 3 | -6 3 1 | 9 | shared | 9 10 11 3 4 5
reshape 2 2 3; rev0; pick1 | 2 3 | -6 1 | 9 | shared | 9 10 11 3 4 5
reshape 2 2 3; rev0; diag0 | 2 2 | -6 4 | 6 | shared | 6 10 0 4
reshape 2 2 3; rev0; diag1 | 2 2 | -6 4 | 7 | shared | 7 11 1 5
reshape 2 2 3; rev0; copy | 2 2 3 | 6 3 1 | 0 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; tail0; reshape 6 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; tail0; reshape 2 3 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; tail0; reshape 3 2 | 3 2 | 2 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; tail0; T | 3 2 1 | 1 3 6 | 6 | shared | 6 9 7 10 8 11
reshape 2 2 3; tail0; step1 | 1 1 3 | 6 6 1 | 6 | shared | 6 7 8
reshape 2 2 3; tail0; rev1 | 1 2 3 | 6 -3 1 | 9 | shared | 9 10 11 6 7 8
reshape 2 2 3; tail0; tail1 | 1 1 3 | 6 3 1 | 9 | shared | 9 10 11
reshape 2 2 3; tail0; pick1 | 1 3 | 6 1 | 9 | shared | 9 10 11
reshape 2 2 3; tail0; diag0 | 1 2 | 6 4 | 6 | shared | 6 10
reshape 2 2 3; tail0; diag1 | 1 2 | 6 4 | 7 | shared | 7 11
reshape 2 2 3; tail0; copy | 1 2 3 | 6 3 1 | 0 | apart | 6 7 8 9 10 11
reshape 2 2 3; pick0; reshape 6 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; pick0; reshape 3 2 | 3 2 | 2 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; pick0; T | 3 2 | 1 3 | 6 | shared | 6 9 7 10 8 11
reshape 2 2 3; pick0; step0 | 1 3 | 6 1 | 6 | shared | 6 7 8
reshape 2 2 3; pick0; rev0 | 2 3 | -3 1 | 9 | shared | 9 10 11 6 7 8
reshape 2 2 3; pick0; tail0 | 1 3 | 3 1 | 9 | shared | 9 10 11
reshape 2 2 3; pick0; pick0 | 3 | 1 | 9 | shared | 9 10 11
reshape 2 2 3; pick0; step1 | 2 2 | 3 2 | 6 | shared | 6 8 9 11
reshape 2 2 3; pick0; rev1 | 2 3 | 3 -1 | 8 | shared | 8 7 6 11 10 9
reshape 2 2 3; pick0; tail1 | 2 2 | 3 1 | 7 | shared | 7 8 10 11
reshape 2 2 3; pick0; pick1 | 2 | 3 | 7 | shared | 7 10
reshape 2 2 3; pick0; diag0 | 2 | 4 | 6 | shared | 6 10
reshape 2 2 3; pick0; diag1 | 2 | 4 | 7 | shared | 7 11
reshape 2 2 3; pick0; new0 | 1 2 3 | 6 3 1 | 6 | shared | 6 7 8 9 10 11
reshape 2 2 3; pick0; copy | 2 3 | 3 1 | 0 | apart | 6 7 8 9 10 11
reshape 2 2 3; step1; reshape 6 | 6 | 1 | 0 | apart | 0 1 2 6 7 8
reshape 2 2 3; step1; reshape 2 3 | 2 3 | 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 2 2 3; step1; reshape 3 2 | 3 2 | 2 1 | 0 | apart | 0 1 2 6 7 8
reshape 2 2 3; step1; T | 3 1 2 | 1 6 6 | 0 | shared | 0 6 1 7 2 8
reshape 2 2 3; step1; step0 | 1 1 3 | 12 6 1 | 0 | shared | 0 1 2
reshape 2 2 3; step1; rev0 | 2 1 3 | -6 6 1 | 6 | shared | 6 7 8 0 1 2
reshape 2 2 3; step1; tail0 | 1 1 3 | 6 6 1 | 6 | shared | 6 7 8
reshape 2 2 3; step1; pick0 | 1 3 | 6 1 | 6 | shared | 6 7 8
reshape 2 2 3; step1; diag0 | 2 1 | 6 7 | 0 | shared | 0 6
reshape 2 2 3; step1; diag1 | 2 1 | 6 7 | 1 | shared | 1 7
reshape 2 2 3; step1; copy | 2 1 3 | 3 3 1 | 0 | apart | 0 1 2 6 7 8
reshape 2 2 3; rev1; reshape 12 | 12 | 1 | 0 | apart | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 2 3; rev1; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 2 3; rev1; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 2 3; rev1; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 2 3; rev1; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 2 3; rev1; T | 3 2 2 | 1 -3 6 | 3 | shared | 3 9 0 6 4 10 1 7 5 11 2 8
reshape 2 2 3; rev1; step0 | 1 2 3 | 12 -3 1 | 3 | shared | 3 4 5 0 1 2
reshape 2 2 3; rev1; rev0 | 2 2 3 | -6 -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
reshape 2 2 3; rev1; tail0 | 1 2 3 | 6 -3 1 | 9 | shared | 9 10 11 6 7 8
reshape 2 2 3; rev1; pick0 | 2 3 | -3 1 | 9 | shared | 9 10 11 6 7 8
reshape 2 2 3; rev1; step1 | 2 1 3 | 6 -6 1 | 3 | shared | 3 4 5 9 10 11
reshape 2 2 3; rev1; rev1 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; rev1; tail1 | 2 1 3 | 6 -3 1 | 0 | shared | 0 1 2 6 7 8
reshape 2 2 3; rev1; pick1 | 2 3 | 6 1 | 0 | shared | 0 1 2 6 7 8
reshape 2 2 3; rev1; diag0 | 2 2 | 6 -2 | 3 | shared | 3 1 9 7
reshape 2 2 3; rev1; diag1 | 2 2 | 6 -2 | 4 | shared | 4 2 10 8
reshape 2 2 3; rev1; copy | 2 2 3 | 6 3 1 | 0 | apart | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 2 3; tail1; reshape 6 | 6 | 1 | 0 | apart | 3 4 5 9 10 11
reshape 2 2 3; tail1; reshape 2 3 | 2 3 | 6 1 | 3 | shared | 3 4 5 9 10 11
reshape 2 2 3; tail1; reshape 3 2 | 3 2 | 2 1 | 0 | apart | 3 4 5 9 10 11
reshape 2 2 3; tail1; T | 3 1 2 | 1 3 6 | 3 | shared | 3 9 4 10 5 11
reshape 2 2 3; tail1; step0 | 1 1 3 | 12 3 1 | 3 | shared | 3 4 5
reshape 2 2 3; tail1; rev0 | 2 1 3 | -6 3 1 | 9 | shared | 9 10 11 3 4 5
reshape 2 2 3; tail1; tail0 | 1 1 3 | 6 3 1 | 9 | shared | 9 10 11
reshape 2 2 3; tail1; pick0 | 1 3 | 3 1 | 9 | shared | 9 10 11
reshape 2 2 3; tail1; diag0 | 2 1 | 6 4 | 3 | shared | 3 9
reshape 2 2 3; tail1; diag1 | 2 1 | 6 4 | 4 | shared | 4 10
reshape 2 2 3; tail1; copy | 2 1 3 | 3 3 1 | 0 | apart | 3 4 5 9 10 11
reshape 2 2 3; pick1; reshape 6 | 6 | 1 | 0 | apart | 3 4 5 9 10 11
reshape 2 2 3; pick1; reshape 3 2 | 3 2 | 2 1 | 0 | apart | 3 4 5 9 10 11
reshape 2 2 3; pick1; T | 3 2 | 1 6 | 3 | shared | 3 9 4 10 5 11
reshape 2 2 3; pick1; step0 | 1 3 | 12 1 | 3 | shared | 3 4 5
reshape 2 2 3; pick1; rev0 | 2 3 | -6 1 | 9 | shared | 9 10 11 3 4 5
reshape 2 2 3; pick1; tail0 | 1 3 | 6 1 | 9 | shared | 9 10 11
reshape 2 2 3; pick1; pick0 | 3 | 1 | 9 | shared | 9 10 11
reshape 2 2 3; pick1; step1 | 2 2 | 6 2 | 3 | shared | 3 5 9 11
reshape 2 2 3; pick1; rev1 | 2 3 | 6 -1 | 5 | shared | 5 4 3 11 10 9
reshape 2 2 3; pick1; tail1 | 2 2 | 6 1 | 4 | shared | 4 5 10 11
reshape 2 2 3; pick1; pick1 | 2 | 6 | 4 | shared | 4 10
reshape 2 2 3; pick1; diag0 | 2 | 7 | 3 | shared | 3 10
reshape 2 2 3; pick1; diag1 | 2 | 7 | 4 | shared | 4 11
reshape 2 2 3; pick1; new0 | 1 2 3 | 12 6 1 | 3 | shared | 3 4 5 9 10 11
reshape 2 2 3; pick1; copy | 2 3 | 3 1 | 0 | apart | 3 4 5 9 10 11
reshape 2 2 3; diag0; reshape 4 | 4 | 1 | 0 | apart | 0 4 6 10
reshape 2 2 3; diag0; T | 2 2 | 4 6 | 0 | shared | 0 6 4 10
reshape 2 2 3; diag0; step0 | 1 2 | 12 4 | 0 | shared | 0 4
reshape 2 2 3; diag0; rev0 | 2 2 | -6 4 | 6 | shared | 6 10 0 4
reshape 2 2 3; diag0; tail0 | 1 2 | 6 4 | 6 | shared | 6 10
reshape 2 2 3; diag0; pick0 | 2 | 4 | 6 | shared | 6 10
reshape 2 2 3; diag0; step1 | 2 1 | 6 8 | 0 | shared | 0 6
reshape 2 2 3; diag0; rev1 | 2 2 | 6 -4 | 4 | shared | 4 0 10 6
reshape 2 2 3; diag0; tail1 | 2 1 | 6 4 | 4 | shared | 4 10
reshape 2 2 3; diag0; pick1 | 2 | 6 | 4 | shared | 4 10
reshape 2 2 3; diag0; diag0 | 2 | 10 | 0 | shared | 0 10
reshape 2 2 3; diag0; diag1 | 1 | 10 | 4 | shared | 4
reshape 2 2 3; diag0; new0 | 1 2 2 | 12 6 4 | 0 | shared | 0 4 6 10
reshape 2 2 3; diag0; copy | 2 2 | 2 1 | 0 | apart | 0 4 6 10
reshape 2 2 3; diag1; reshape 4 | 4 | 1 | 0 | apart | 1 5 7 11
reshape 2 2 3; diag1; T | 2 2 | 4 6 | 1 | shared | 1 7 5 11
reshape 2 2 3; diag1; step0 | 1 2 | 12 4 | 1 | shared | 1 5
reshape 2 2 3; diag1; rev0 | 2 2 | -6 4 | 7 | shared | 7 11 1 5
reshape 2 2 3; diag1; tail0 | 1 2 | 6 4 | 7 | shared | 7 11
reshape 2 2 3; diag1; pick0 | 2 | 4 | 7 | shared | 7 11
reshape 2 2 3; diag1; step1 | 2 1 | 6 8 | 1 | shared | 1 7
reshape 2 2 3; diag1; rev1 | 2 2 | 6 -4 | 5 | shared | 5 1 11 7
reshape 2 2 3; diag1; tail1 | 2 1 | 6 4 | 5 | shared | 5 11
reshape 2 2 3; diag1; pick1 | 2 | 6 | 5 | shared | 5 11
reshape 2 2 3; diag1; diag0 | 2 | 10 | 1 | shared | 1 11
reshape 2 2 3; diag1; diag1 | 1 | 10 | 5 | shared | 5
reshape 2 2 3; diag1; new0 | 1 2 2 | 12 6 4 | 1 | shared | 1 5 7 11
reshape 2 2 3; diag1; copy | 2 2 | 2 1 | 0 | apart | 1 5 7 11
reshape 2 2 3; copy; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; copy; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; copy; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; copy; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; copy; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
reshape 2 2 3; copy; T | 3 2 2 | 1 3 6 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
reshape 2 2 3; copy; step0 | 1 2 3 | 12 3 1 | 0 | apart | 0 1 2 3 4 5
reshape 2 2 3; copy; rev0 | 2 2 3 | -6 3 1 | 6 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
reshape 2 2 3; copy; tail0 | 1 2 3 | 6 3 1 | 6 | apart | 6 7 8 9 10 11
reshape 2 2 3; copy; pick0 | 2 3 | 3 1 | 6 | apart | 6 7 8 9 10 11
reshape 2 2 3; copy; step1 | 2 1 3 | 6 6 1 | 0 | apart | 0 1 2 6 7 8
reshape 2 2 3; copy; rev1 | 2 2 3 | 6 -3 1 | 3 | apart | 3 4 5 0 1 2 9 10 11 6 7 8
reshape 2 2 3; copy; tail1 | 2 1 3 | 6 3 1 | 3 | apart | 3 4 5 9 10 11
reshape 2 2 3; copy; pick1 | 2 3 | 6 1 | 3 | apart | 3 4 5 9 10 11
reshape 2 2 3; copy; diag0 | 2 2 | 6 4 | 0 | apart | 0 4 6 10
reshape 2 2 3; copy; diag1 | 2 2 | 6 4 | 1 | apart | 1 5 7 11
reshape 2 2 3; copy; copy | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
step0; reshape 2 3; reshape 6 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
step0; reshape 2 3; reshape 3 2 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
step0; reshape 2 3; T | 3 2 | 2 6 | 0 | shared | 0 6 2 8 4 10
step0; reshape 2 3; step0 | 1 3 | 12 2 | 0 | shared | 0 2 4
step0; reshape 2 3; rev0 | 2 3 | -6 2 | 6 | shared | 6 8 10 0 2 4
step0; reshape 2 3; tail0 | 1 3 | 6 2 | 6 | shared | 6 8 10
step0; reshape 2 3; pick0 | 3 | 2 | 6 | shared | 6 8 10
step0; reshape 2 3; step1 | 2 2 | 6 4 | 0 | shared | 0 4 6 10
step0; reshape 2 3; rev1 | 2 3 | 6 -2 | 4 | shared | 4 2 0 10 8 6
step0; reshape 2 3; tail1 | 2 2 | 6 2 | 2 | shared | 2 4 8 10
step0; reshape 2 3; pick1 | 2 | 6 | 2 | shared | 2 8
step0; reshape 2 3; diag0 | 2 | 8 | 0 | shared | 0 8
step0; reshape 2 3; diag1 | 2 | 8 | 2 | shared | 2 10
step0; reshape 2 3; new0 | 1 2 3 | 12 6 2 | 0 | shared | 0 2 4 6 8 10
step0; reshape 2 3; copy | 2 3 | 3 1 | 0 | apart | 0 2 4 6 8 10
step0; reshape 3 2; reshape 6 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
step0; reshape 3 2; reshape 2 3 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
step0; reshape 3 2; T | 2 3 | 2 4 | 0 | shared | 0 4 8 2 6 10
step0; reshape 3 2; step0 | 2 2 | 8 2 | 0 | shared | 0 2 8 10
step0; reshape 3 2; rev0 | 3 2 | -4 2 | 8 | shared | 8 10 4 6 0 2
step0; reshape 3 2; tail0 | 2 2 | 4 2 | 4 | shared | 4 6 8 10
step0; reshape 3 2; pick0 | 2 | 2 | 4 | shared | 4 6
step0; reshape 3 2; step1 | 3 1 | 4 4 | 0 | shared | 0 4 8
step0; reshape 3 2; rev1 | 3 2 | 4 -2 | 2 | shared | 2 0 6 4 10 8
step0; reshape 3 2; tail1 | 3 1 | 4 2 | 2 | shared | 2 6 10
step0; reshape 3 2; pick1 | 3 | 4 | 2 | shared | 2 6 10
step0; reshape 3 2; diag0 | 2 | 6 | 0 | shared | 0 6
step0; reshape 3 2; diag1 | 1 | 6 | 2 | shared | 2
step0; reshape 3 2; new0 | 1 3 2 | 12 4 2 | 0 | shared | 0 2 4 6 8 10
step0; reshape 3 2; copy | 3 2 | 2 1 | 0 | apart | 0 2 4 6 8 10
step0; step0; step0 | 2 | 8 | 0 | shared | 0 8
step0; step0; rev0 | 3 | -4 | 8 | shared | 8 4 0
step0; step0; tail0 | 2 | 4 | 4 | shared | 4 8
step0; step0; pick0 |  |  | 4 | shared | 4
step0; step0; new0 | 1 3 | 12 4 | 0 | shared | 0 4 8
step0; step0; copy | 3 | 1 | 0 | apart | 0 4 8
step0; rev0; reshape 2 3 | 2 3 | -6 -2 | 10 | shared | 10 8 6 4 2 0
step0; rev0; reshape 3 2 | 3 2 | -4 -2 | 10 | shared | 10 8 6 4 2 0
step0; rev0; step0 | 3 | -4 | 10 | shared | 10 6 2
step0; rev0; rev0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
step0; rev0; tail0 | 5 | -2 | 8 | shared | 8 6 4 2 0
step0; rev0; pick0 |  |  | 8 | shared | 8
step0; rev0; new0 | 1 6 | -12 -2 | 10 | shared | 10 8 6 4 2 0
step0; rev0; copy | 6 | 1 | 0 | apart | 10 8 6 4 2 0
step0; tail0; step0 | 3 | 4 | 2 | shared | 2 6 10
step0; tail0; rev0 | 5 | -2 | 10 | shared | 10 8 6 4 2
step0; tail0; tail0 | 4 | 2 | 4 | shared | 4 6 8 10
step0; tail0; pick0 |  |  | 4 | shared | 4
step0; tail0; new0 | 1 5 | 10 2 | 2 | shared | 2 4 6 8 10
step0; tail0; copy | 5 | 1 | 0 | apart | 2 4 6 8 10
step0; pick0; reshape 1 | 1 | 1 | 2 | shared | 2
step0; pick0; new0 | 1 | 1 | 2 | shared | 2
step0; pick0; copy |  |  | 0 | apart | 2
step0; new0; reshape 6 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
step0; new0; reshape 2 3 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
step0; new0; reshape 3 2 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
step0; new0; T | 6 1 | 2 12 | 0 | shared | 0 2 4 6 8 10
step0; new0; step1 | 1 3 | 12 4 | 0 | shared | 0 4 8
step0; new0; rev1 | 1 6 | 12 -2 | 10 | shared | 10 8 6 4 2 0
step0; new0; tail1 | 1 5 | 12 2 | 2 | shared | 2 4 6 8 10
step0; new0; pick1 | 1 | 12 | 2 | shared | 2
step0; new0; diag0 | 1 | 14 | 0 | shared | 0
step0; new0; diag1 | 1 | 14 | 2 | shared | 2
step0; new0; new0 | 1 1 6 | 12 12 2 | 0 | shared | 0 2 4 6 8 10
step0; new0; copy | 1 6 | 6 1 | 0 | apart | 0 2 4 6 8 10
step0; copy; reshape 2 3 | 2 3 | 3 1 | 0 | apart | 0 2 4 6 8 10
step0; copy; reshape 3 2 | 3 2 | 2 1 | 0 | apart | 0 2 4 6 8 10
step0; copy; step0 | 3 | 2 | 0 | apart | 0 4 8
step0; copy; rev0 | 6 | -1 | 5 | apart | 10 8 6 4 2 0
step0; copy; tail0 | 5 | 1 | 1 | apart | 2 4 6 8 10
step0; copy; pick0 |  |  | 1 | apart | 2
step0; copy; new0 | 1 6 | 6 1 | 0 | apart | 0 2 4 6 8 10
step0; copy; copy | 6 | 1 | 0 | apart | 0 2 4 6 8 10
rev0; reshape 2 6; reshape 12 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 6; reshape 3 4 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 6; reshape 4 3 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 6; reshape 6 2 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 6; reshape 2 2 3 | 2 2 3 | -6 -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 6; T | 6 2 | -1 -6 | 11 | shared | 11 5 10 4 9 3 8 2 7 1 6 0
rev0; reshape 2 6; step0 | 1 6 | -12 -1 | 11 | shared | 11 10 9 8 7 6
rev0; reshape 2 6; rev0 | 2 6 | 6 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
rev0; reshape 2 6; tail0 | 1 6 | -6 -1 | 5 | shared | 5 4 3 2 1 0
rev0; reshape 2 6; pick0 | 6 | -1 | 5 | shared | 5 4 3 2 1 0
rev0; reshape 2 6; step1 | 2 3 | -6 -2 | 11 | shared | 11 9 7 5 3 1
rev0; reshape 2 6; rev1 | 2 6 | -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
rev0; reshape 2 6; tail1 | 2 5 | -6 -1 | 10 | shared | 10 9 8 7 6 4 3 2 1 0
rev0; reshape 2 6; pick1 | 2 | -6 | 10 | shared | 10 4
rev0; reshape 2 6; diag0 | 2 | -7 | 11 | shared | 11 4
rev0; reshape 2 6; diag1 | 2 | -7 | 10 | shared | 10 3
rev0; reshape 2 6; new0 | 1 2 6 | -12 -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 6; copy | 2 6 | 6 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 3 4; reshape 12 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 3 4; reshape 2 6 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 3 4; reshape 4 3 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 3 4; reshape 6 2 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 3 4; reshape 2 2 3 | 2 2 3 | -6 -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 3 4; T | 4 3 | -1 -4 | 11 | shared | 11 7 3 10 6 2 9 5 1 8 4 0
rev0; reshape 3 4; step0 | 2 4 | -8 -1 | 11 | shared | 11 10 9 8 3 2 1 0
rev0; reshape 3 4; rev0 | 3 4 | 4 -1 | 3 | shared | 3 2 1 0 7 6 5 4 11 10 9 8
rev0; reshape 3 4; tail0 | 2 4 | -4 -1 | 7 | shared | 7 6 5 4 3 2 1 0
rev0; reshape 3 4; pick0 | 4 | -1 | 7 | shared | 7 6 5 4
rev0; reshape 3 4; step1 | 3 2 | -4 -2 | 11 | shared | 11 9 7 5 3 1
rev0; reshape 3 4; rev1 | 3 4 | -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
rev0; reshape 3 4; tail1 | 3 3 | -4 -1 | 10 | shared | 10 9 8 6 5 4 2 1 0
rev0; reshape 3 4; pick1 | 3 | -4 | 10 | shared | 10 6 2
rev0; reshape 3 4; diag0 | 3 | -5 | 11 | shared | 11 6 1
rev0; reshape 3 4; diag1 | 3 | -5 | 10 | shared | 10 5 0
rev0; reshape 3 4; new0 | 1 3 4 | -12 -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 3 4; copy | 3 4 | 4 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3; reshape 12 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3; reshape 2 6 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3; reshape 3 4 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3; reshape 6 2 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3; reshape 2 2 3 | 2 2 3 | -6 -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3; T | 3 4 | -1 -3 | 11 | shared | 11 8 5 2 10 7 4 1 9 6 3 0
rev0; reshape 4 3; step0 | 2 3 | -6 -1 | 11 | shared | 11 10 9 5 4 3
rev0; reshape 4 3; rev0 | 4 3 | 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
rev0; reshape 4 3; tail0 | 3 3 | -3 -1 | 8 | shared | 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3; pick0 | 3 | -1 | 8 | shared | 8 7 6
rev0; reshape 4 3; step1 | 4 2 | -3 -2 | 11 | shared | 11 9 8 6 5 3 2 0
rev0; reshape 4 3; rev1 | 4 3 | -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
rev0; reshape 4 3; tail1 | 4 2 | -3 -1 | 10 | shared | 10 9 7 6 4 3 1 0
rev0; reshape 4 3; pick1 | 4 | -3 | 10 | shared | 10 7 4 1
rev0; reshape 4 3; diag0 | 3 | -4 | 11 | shared | 11 7 3
rev0; reshape 4 3; diag1 | 2 | -4 | 10 | shared | 10 6
rev0; reshape 4 3; new0 | 1 4 3 | -12 -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 4 3; copy | 4 3 | 3 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2; reshape 12 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2; reshape 2 6 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2; reshape 3 4 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2; reshape 4 3 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2; reshape 2 2 3 | 2 2 3 | -6 -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2; T | 2 6 | -1 -2 | 11 | shared | 11 9 7 5 3 1 10 8 6 4 2 0
rev0; reshape 6 2; step0 | 3 2 | -4 -1 | 11 | shared | 11 10 7 6 3 2
rev0; reshape 6 2; rev0 | 6 2 | 2 -1 | 1 | shared | 1 0 3 2 5 4 7 6 9 8 11 10
rev0; reshape 6 2; tail0 | 5 2 | -2 -1 | 9 | shared | 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2; pick0 | 2 | -1 | 9 | shared | 9 8
rev0; reshape 6 2; step1 | 6 1 | -2 -2 | 11 | shared | 11 9 7 5 3 1
rev0; reshape 6 2; rev1 | 6 2 | -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
rev0; reshape 6 2; tail1 | 6 1 | -2 -1 | 10 | shared | 10 8 6 4 2 0
rev0; reshape 6 2; pick1 | 6 | -2 | 10 | shared | 10 8 6 4 2 0
rev0; reshape 6 2; diag0 | 2 | -3 | 11 | shared | 11 8
rev0; reshape 6 2; diag1 | 1 | -3 | 10 | shared | 10
rev0; reshape 6 2; new0 | 1 6 2 | -12 -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 6 2; copy | 6 2 | 2 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 2 3; reshape 12 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 2 3; reshape 2 6 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 2 3; reshape 3 4 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 2 3; reshape 4 3 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 2 3; reshape 6 2 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; reshape 2 2 3; T | 3 2 2 | -1 -3 -6 | 11 | shared | 11 5 8 2 10 4 7 1 9 3 6 0
rev0; reshape 2 2 3; step0 | 1 2 3 | -12 -3 -1 | 11 | shared | 11 10 9 8 7 6
rev0; reshape 2 2 3; rev0 | 2 2 3 | 6 -3 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
rev0; reshape 2 2 3; tail0 | 1 2 3 | -6 -3 -1 | 5 | shared | 5 4 3 2 1 0
rev0; reshape 2 2 3; pick0 | 2 3 | -3 -1 | 5 | shared | 5 4 3 2 1 0
rev0; reshape 2 2 3; step1 | 2 1 3 | -6 -6 -1 | 11 | shared | 11 10 9 5 4 3
rev0; reshape 2 2 3; rev1 | 2 2 3 | -6 3 -1 | 8 | shared | 8 7 6 11 10 9 2 1 0 5 4 3
rev0; reshape 2 2 3; tail1 | 2 1 3 | -6 -3 -1 | 8 | shared | 8 7 6 2 1 0
rev0; reshape 2 2 3; pick1 | 2 3 | -6 -1 | 8 | shared | 8 7 6 2 1 0
rev0; reshape 2 2 3; diag0 | 2 2 | -6 -4 | 11 | shared | 11 7 5 1
rev0; reshape 2 2 3; diag1 | 2 2 | -6 -4 | 10 | shared | 10 6 4 0
rev0; reshape 2 2 3; copy | 2 2 3 | 6 3 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; step0; reshape 2 3 | 2 3 | -6 -2 | 11 | shared | 11 9 7 5 3 1
rev0; step0; reshape 3 2 | 3 2 | -4 -2 | 11 | shared | 11 9 7 5 3 1
rev0; step0; step0 | 3 | -4 | 11 | shared | 11 7 3
rev0; step0; rev0 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
rev0; step0; tail0 | 5 | -2 | 9 | shared | 9 7 5 3 1
rev0; step0; pick0 |  |  | 9 | shared | 9
rev0; step0; new0 | 1 6 | -12 -2 | 11 | shared | 11 9 7 5 3 1
rev0; step0; copy | 6 | 1 | 0 | apart | 11 9 7 5 3 1
rev0; rev0; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; rev0; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; rev0; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; rev0; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; rev0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; rev0; step0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
rev0; rev0; rev0 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; rev0; tail0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
rev0; rev0; pick0 |  |  | 1 | shared | 1
rev0; rev0; new0 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; rev0; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; tail0; step0 | 6 | -2 | 10 | shared | 10 8 6 4 2 0
rev0; tail0; rev0 | 11 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10
rev0; tail0; tail0 | 10 | -1 | 9 | shared | 9 8 7 6 5 4 3 2 1 0
rev0; tail0; pick0 |  |  | 9 | shared | 9
rev0; tail0; new0 | 1 11 | -11 -1 | 10 | shared | 10 9 8 7 6 5 4 3 2 1 0
rev0; tail0; copy | 11 | 1 | 0 | apart | 10 9 8 7 6 5 4 3 2 1 0
rev0; pick0; reshape 1 | 1 | 1 | 10 | shared | 10
rev0; pick0; new0 | 1 | 1 | 10 | shared | 10
rev0; pick0; copy |  |  | 0 | apart | 10
rev0; new0; reshape 12 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; reshape 2 6 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; reshape 3 4 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; reshape 4 3 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; reshape 6 2 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; reshape 2 2 3 | 2 2 3 | -6 -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; T | 12 1 | -1 -12 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; step1 | 1 6 | -12 -2 | 11 | shared | 11 9 7 5 3 1
rev0; new0; rev1 | 1 12 | -12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; new0; tail1 | 1 11 | -12 -1 | 10 | shared | 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; pick1 | 1 | -12 | 10 | shared | 10
rev0; new0; diag0 | 1 | -13 | 11 | shared | 11
rev0; new0; diag1 | 1 | -13 | 10 | shared | 10
rev0; new0; new0 | 1 1 12 | -12 -12 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; new0; copy | 1 12 | 12 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; copy; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; copy; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; copy; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; copy; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; copy; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; copy; step0 | 6 | 2 | 0 | apart | 11 9 7 5 3 1
rev0; copy; rev0 | 12 | -1 | 11 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
rev0; copy; tail0 | 11 | 1 | 1 | apart | 10 9 8 7 6 5 4 3 2 1 0
rev0; copy; pick0 |  |  | 1 | apart | 10
rev0; copy; new0 | 1 12 | 12 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
rev0; copy; copy | 12 | 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
tail0; step0; reshape 2 3 | 2 3 | 6 2 | 1 | shared | 1 3 5 7 9 11
tail0; step0; reshape 3 2 | 3 2 | 4 2 | 1 | shared | 1 3 5 7 9 11
tail0; step0; step0 | 3 | 4 | 1 | shared | 1 5 9
tail0; step0; rev0 | 6 | -2 | 11 | shared | 11 9 7 5 3 1
tail0; step0; tail0 | 5 | 2 | 3 | shared | 3 5 7 9 11
tail0; step0; pick0 |  |  | 3 | shared | 3
tail0; step0; new0 | 1 6 | 12 2 | 1 | shared | 1 3 5 7 9 11
tail0; step0; copy | 6 | 1 | 0 | apart | 1 3 5 7 9 11
tail0; rev0; step0 | 6 | -2 | 11 | shared | 11 9 7 5 3 1
tail0; rev0; rev0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
tail0; rev0; tail0 | 10 | -1 | 10 | shared | 10 9 8 7 6 5 4 3 2 1
tail0; rev0; pick0 |  |  | 10 | shared | 10
tail0; rev0; new0 | 1 11 | -11 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1
tail0; rev0; copy | 11 | 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1
tail0; tail0; reshape 2 5 | 2 5 | 5 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
tail0; tail0; reshape 5 2 | 5 2 | 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
tail0; tail0; step0 | 5 | 2 | 2 | shared | 2 4 6 8 10
tail0; tail0; rev0 | 10 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2
tail0; tail0; tail0 | 9 | 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
tail0; tail0; pick0 |  |  | 3 | shared | 3
tail0; tail0; new0 | 1 10 | 10 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
tail0; tail0; copy | 10 | 1 | 0 | apart | 2 3 4 5 6 7 8 9 10 11
tail0; pick0; reshape 1 | 1 | 1 | 2 | shared | 2
tail0; pick0; new0 | 1 | 1 | 2 | shared | 2
tail0; pick0; copy |  |  | 0 | apart | 2
tail0; new0; reshape 11 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
tail0; new0; T | 11 1 | 1 11 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
tail0; new0; step1 | 1 6 | 11 2 | 1 | shared | 1 3 5 7 9 11
tail0; new0; rev1 | 1 11 | 11 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1
tail0; new0; tail1 | 1 10 | 11 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
tail0; new0; pick1 | 1 | 11 | 2 | shared | 2
tail0; new0; diag0 | 1 | 12 | 1 | shared | 1
tail0; new0; diag1 | 1 | 12 | 2 | shared | 2
tail0; new0; new0 | 1 1 11 | 11 11 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
tail0; new0; copy | 1 11 | 11 1 | 0 | apart | 1 2 3 4 5 6 7 8 9 10 11
tail0; copy; step0 | 6 | 2 | 0 | apart | 1 3 5 7 9 11
tail0; copy; rev0 | 11 | -1 | 10 | apart | 11 10 9 8 7 6 5 4 3 2 1
tail0; copy; tail0 | 10 | 1 | 1 | apart | 2 3 4 5 6 7 8 9 10 11
tail0; copy; pick0 |  |  | 1 | apart | 2
tail0; copy; new0 | 1 11 | 11 1 | 0 | apart | 1 2 3 4 5 6 7 8 9 10 11
tail0; copy; copy | 11 | 1 | 0 | apart | 1 2 3 4 5 6 7 8 9 10 11
pick0; reshape 1; new0 | 1 1 | 1 1 | 1 | shared | 1
pick0; reshape 1; copy | 1 | 1 | 0 | apart | 1
pick0; new0; new0 | 1 1 | 1 1 | 1 | shared | 1
pick0; new0; copy | 1 | 1 | 0 | apart | 1
pick0; copy; reshape 1 | 1 | 1 | 0 | apart | 1
pick0; copy; new0 | 1 | 1 | 0 | apart | 1
pick0; copy; copy |  |  | 0 | apart | 1
new0; reshape 12; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 12; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 12; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 12; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 12; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 12; step0 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
new0; reshape 12; rev0 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; reshape 12; tail0 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 12; pick0 |  |  | 1 | shared | 1
new0; reshape 12; new0 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 12; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 6; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 6; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 6; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 6; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 6; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 6; T | 6 2 | 1 6 | 0 | shared | 0 6 1 7 2 8 3 9 4 10 5 11
new0; reshape 2 6; step0 | 1 6 | 12 1 | 0 | shared | 0 1 2 3 4 5
new0; reshape 2 6; rev0 | 2 6 | -6 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
new0; reshape 2 6; tail0 | 1 6 | 6 1 | 6 | shared | 6 7 8 9 10 11
new0; reshape 2 6; pick0 | 6 | 1 | 6 | shared | 6 7 8 9 10 11
new0; reshape 2 6; step1 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
new0; reshape 2 6; rev1 | 2 6 | 6 -1 | 5 | shared | 5 4 3 2 1 0 11 10 9 8 7 6
new0; reshape 2 6; tail1 | 2 5 | 6 1 | 1 | shared | 1 2 3 4 5 7 8 9 10 11
new0; reshape 2 6; pick1 | 2 | 6 | 1 | shared | 1 7
new0; reshape 2 6; diag0 | 2 | 7 | 0 | shared | 0 7
new0; reshape 2 6; diag1 | 2 | 7 | 1 | shared | 1 8
new0; reshape 2 6; new0 | 1 2 6 | 12 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 6; copy | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 3 4; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 3 4; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 3 4; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 3 4; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 3 4; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 3 4; T | 4 3 | 1 4 | 0 | shared | 0 4 8 1 5 9 2 6 10 3 7 11
new0; reshape 3 4; step0 | 2 4 | 8 1 | 0 | shared | 0 1 2 3 8 9 10 11
new0; reshape 3 4; rev0 | 3 4 | -4 1 | 8 | shared | 8 9 10 11 4 5 6 7 0 1 2 3
new0; reshape 3 4; tail0 | 2 4 | 4 1 | 4 | shared | 4 5 6 7 8 9 10 11
new0; reshape 3 4; pick0 | 4 | 1 | 4 | shared | 4 5 6 7
new0; reshape 3 4; step1 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
new0; reshape 3 4; rev1 | 3 4 | 4 -1 | 3 | shared | 3 2 1 0 7 6 5 4 11 10 9 8
new0; reshape 3 4; tail1 | 3 3 | 4 1 | 1 | shared | 1 2 3 5 6 7 9 10 11
new0; reshape 3 4; pick1 | 3 | 4 | 1 | shared | 1 5 9
new0; reshape 3 4; diag0 | 3 | 5 | 0 | shared | 0 5 10
new0; reshape 3 4; diag1 | 3 | 5 | 1 | shared | 1 6 11
new0; reshape 3 4; new0 | 1 3 4 | 12 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 3 4; copy | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 4 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 4 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 4 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 4 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 4 3; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 4 3; T | 3 4 | 1 3 | 0 | shared | 0 3 6 9 1 4 7 10 2 5 8 11
new0; reshape 4 3; step0 | 2 3 | 6 1 | 0 | shared | 0 1 2 6 7 8
new0; reshape 4 3; rev0 | 4 3 | -3 1 | 9 | shared | 9 10 11 6 7 8 3 4 5 0 1 2
new0; reshape 4 3; tail0 | 3 3 | 3 1 | 3 | shared | 3 4 5 6 7 8 9 10 11
new0; reshape 4 3; pick0 | 3 | 1 | 3 | shared | 3 4 5
new0; reshape 4 3; step1 | 4 2 | 3 2 | 0 | shared | 0 2 3 5 6 8 9 11
new0; reshape 4 3; rev1 | 4 3 | 3 -1 | 2 | shared | 2 1 0 5 4 3 8 7 6 11 10 9
new0; reshape 4 3; tail1 | 4 2 | 3 1 | 1 | shared | 1 2 4 5 7 8 10 11
new0; reshape 4 3; pick1 | 4 | 3 | 1 | shared | 1 4 7 10
new0; reshape 4 3; diag0 | 3 | 4 | 0 | shared | 0 4 8
new0; reshape 4 3; diag1 | 2 | 4 | 1 | shared | 1 5
new0; reshape 4 3; new0 | 1 4 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 4 3; copy | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2; T | 2 6 | 1 2 | 0 | shared | 0 2 4 6 8 10 1 3 5 7 9 11
new0; reshape 6 2; step0 | 3 2 | 4 1 | 0 | shared | 0 1 4 5 8 9
new0; reshape 6 2; rev0 | 6 2 | -2 1 | 10 | shared | 10 11 8 9 6 7 4 5 2 3 0 1
new0; reshape 6 2; tail0 | 5 2 | 2 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2; pick0 | 2 | 1 | 2 | shared | 2 3
new0; reshape 6 2; step1 | 6 1 | 2 2 | 0 | shared | 0 2 4 6 8 10
new0; reshape 6 2; rev1 | 6 2 | 2 -1 | 1 | shared | 1 0 3 2 5 4 7 6 9 8 11 10
new0; reshape 6 2; tail1 | 6 1 | 2 1 | 1 | shared | 1 3 5 7 9 11
new0; reshape 6 2; pick1 | 6 | 2 | 1 | shared | 1 3 5 7 9 11
new0; reshape 6 2; diag0 | 2 | 3 | 0 | shared | 0 3
new0; reshape 6 2; diag1 | 1 | 3 | 1 | shared | 1
new0; reshape 6 2; new0 | 1 6 2 | 12 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 6 2; copy | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 2 3; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 2 3; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 2 3; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 2 3; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 2 3; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; reshape 2 2 3; T | 3 2 2 | 1 3 6 | 0 | shared | 0 6 3 9 1 7 4 10 2 8 5 11
new0; reshape 2 2 3; step0 | 1 2 3 | 12 3 1 | 0 | shared | 0 1 2 3 4 5
new0; reshape 2 2 3; rev0 | 2 2 3 | -6 3 1 | 6 | shared | 6 7 8 9 10 11 0 1 2 3 4 5
new0; reshape 2 2 3; tail0 | 1 2 3 | 6 3 1 | 6 | shared | 6 7 8 9 10 11
new0; reshape 2 2 3; pick0 | 2 3 | 3 1 | 6 | shared | 6 7 8 9 10 11
new0; reshape 2 2 3; step1 | 2 1 3 | 6 6 1 | 0 | shared | 0 1 2 6 7 8
new0; reshape 2 2 3; rev1 | 2 2 3 | 6 -3 1 | 3 | shared | 3 4 5 0 1 2 9 10 11 6 7 8
new0; reshape 2 2 3; tail1 | 2 1 3 | 6 3 1 | 3 | shared | 3 4 5 9 10 11
new0; reshape 2 2 3; pick1 | 2 3 | 6 1 | 3 | shared | 3 4 5 9 10 11
new0; reshape 2 2 3; diag0 | 2 2 | 6 4 | 0 | shared | 0 4 6 10
new0; reshape 2 2 3; diag1 | 2 2 | 6 4 | 1 | shared | 1 5 7 11
new0; reshape 2 2 3; copy | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; T | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; step0 | 6 1 | 2 12 | 0 | shared | 0 2 4 6 8 10
new0; T; rev0 | 12 1 | -1 12 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; T; tail0 | 11 1 | 1 12 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
new0; T; pick0 | 1 | 12 | 1 | shared | 1
new0; T; diag0 | 1 | 13 | 0 | shared | 0
new0; T; new0 | 1 12 1 | 12 1 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; T; copy | 12 1 | 1 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; step1; reshape 6 | 6 | 2 | 0 | shared | 0 2 4 6 8 10
new0; step1; reshape 2 3 | 2 3 | 6 2 | 0 | shared | 0 2 4 6 8 10
new0; step1; reshape 3 2 | 3 2 | 4 2 | 0 | shared | 0 2 4 6 8 10
new0; step1; T | 6 1 | 2 12 | 0 | shared | 0 2 4 6 8 10
new0; step1; step1 | 1 3 | 12 4 | 0 | shared | 0 4 8
new0; step1; rev1 | 1 6 | 12 -2 | 10 | shared | 10 8 6 4 2 0
new0; step1; tail1 | 1 5 | 12 2 | 2 | shared | 2 4 6 8 10
new0; step1; pick1 | 1 | 12 | 2 | shared | 2
new0; step1; diag0 | 1 | 14 | 0 | shared | 0
new0; step1; diag1 | 1 | 14 | 2 | shared | 2
new0; step1; new0 | 1 1 6 | 12 12 2 | 0 | shared | 0 2 4 6 8 10
new0; step1; copy | 1 6 | 6 1 | 0 | apart | 0 2 4 6 8 10
new0; rev1; reshape 12 | 12 | -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; reshape 2 6 | 2 6 | -6 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; reshape 3 4 | 3 4 | -4 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; reshape 4 3 | 4 3 | -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; reshape 6 2 | 6 2 | -2 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; reshape 2 2 3 | 2 2 3 | -6 -3 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; T | 12 1 | -1 12 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; step1 | 1 6 | 12 -2 | 11 | shared | 11 9 7 5 3 1
new0; rev1; rev1 | 1 12 | 12 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; rev1; tail1 | 1 11 | 12 -1 | 10 | shared | 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; pick1 | 1 | 12 | 10 | shared | 10
new0; rev1; diag0 | 1 | 11 | 11 | shared | 11
new0; rev1; diag1 | 1 | 11 | 10 | shared | 10
new0; rev1; new0 | 1 1 12 | -12 -12 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1 0
new0; rev1; copy | 1 12 | 12 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
new0; tail1; reshape 11 | 11 | 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
new0; tail1; T | 11 1 | 1 12 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
new0; tail1; step1 | 1 6 | 12 2 | 1 | shared | 1 3 5 7 9 11
new0; tail1; rev1 | 1 11 | 12 -1 | 11 | shared | 11 10 9 8 7 6 5 4 3 2 1
new0; tail1; tail1 | 1 10 | 12 1 | 2 | shared | 2 3 4 5 6 7 8 9 10 11
new0; tail1; pick1 | 1 | 12 | 2 | shared | 2
new0; tail1; diag0 | 1 | 13 | 1 | shared | 1
new0; tail1; diag1 | 1 | 13 | 2 | shared | 2
new0; tail1; new0 | 1 1 11 | 11 11 1 | 1 | shared | 1 2 3 4 5 6 7 8 9 10 11
new0; tail1; copy | 1 11 | 11 1 | 0 | apart | 1 2 3 4 5 6 7 8 9 10 11
new0; pick1; new0 | 1 1 | 1 1 | 1 | shared | 1
new0; pick1; copy | 1 | 1 | 0 | apart | 1
new0; diag0; new0 | 1 1 | 1 1 | 0 | shared | 0
new0; diag0; copy | 1 | 1 | 0 | apart | 0
new0; diag1; new0 | 1 1 | 1 1 | 1 | shared | 1
new0; diag1; copy | 1 | 1 | 0 | apart | 1
new0; new0; reshape 12 | 12 | 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; new0; reshape 2 6 | 2 6 | 6 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; new0; reshape 3 4 | 3 4 | 4 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; new0; reshape 4 3 | 4 3 | 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; new0; reshape 6 2 | 6 2 | 2 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; new0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; new0; T | 12 1 1 | 1 12 12 | 0 | shared | 0 1 2 3 4 5 6 7 8 9 10 11
new0; new0; diag0 | 1 1 | 12 13 | 0 | shared | 0
new0; new0; diag1 | 1 1 | 12 13 | 1 | shared | 1
new0; new0; copy | 1 1 12 | 12 12 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; T | 12 1 | 1 12 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; step1 | 1 6 | 12 2 | 0 | apart | 0 2 4 6 8 10
new0; copy; rev1 | 1 12 | 12 -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
new0; copy; tail1 | 1 11 | 12 1 | 1 | apart | 1 2 3 4 5 6 7 8 9 10 11
new0; copy; pick1 | 1 | 12 | 1 | apart | 1
new0; copy; diag0 | 1 | 13 | 0 | apart | 0
new0; copy; diag1 | 1 | 13 | 1 | apart | 1
new0; copy; new0 | 1 1 12 | 12 12 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
new0; copy; copy | 1 12 | 12 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 6; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 6; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 6; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 6; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 6; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 6; T | 6 2 | 1 6 | 0 | apart | 0 6 1 7 2 8 3 9 4 10 5 11
copy; reshape 2 6; step0 | 1 6 | 12 1 | 0 | apart | 0 1 2 3 4 5
copy; reshape 2 6; rev0 | 2 6 | -6 1 | 6 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
copy; reshape 2 6; tail0 | 1 6 | 6 1 | 6 | apart | 6 7 8 9 10 11
copy; reshape 2 6; pick0 | 6 | 1 | 6 | apart | 6 7 8 9 10 11
copy; reshape 2 6; step1 | 2 3 | 6 2 | 0 | apart | 0 2 4 6 8 10
copy; reshape 2 6; rev1 | 2 6 | 6 -1 | 5 | apart | 5 4 3 2 1 0 11 10 9 8 7 6
copy; reshape 2 6; tail1 | 2 5 | 6 1 | 1 | apart | 1 2 3 4 5 7 8 9 10 11
copy; reshape 2 6; pick1 | 2 | 6 | 1 | apart | 1 7
copy; reshape 2 6; diag0 | 2 | 7 | 0 | apart | 0 7
copy; reshape 2 6; diag1 | 2 | 7 | 1 | apart | 1 8
copy; reshape 2 6; new0 | 1 2 6 | 12 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 6; copy | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 3 4; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 3 4; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 3 4; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 3 4; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 3 4; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 3 4; T | 4 3 | 1 4 | 0 | apart | 0 4 8 1 5 9 2 6 10 3 7 11
copy; reshape 3 4; step0 | 2 4 | 8 1 | 0 | apart | 0 1 2 3 8 9 10 11
copy; reshape 3 4; rev0 | 3 4 | -4 1 | 8 | apart | 8 9 10 11 4 5 6 7 0 1 2 3
copy; reshape 3 4; tail0 | 2 4 | 4 1 | 4 | apart | 4 5 6 7 8 9 10 11
copy; reshape 3 4; pick0 | 4 | 1 | 4 | apart | 4 5 6 7
copy; reshape 3 4; step1 | 3 2 | 4 2 | 0 | apart | 0 2 4 6 8 10
copy; reshape 3 4; rev1 | 3 4 | 4 -1 | 3 | apart | 3 2 1 0 7 6 5 4 11 10 9 8
copy; reshape 3 4; tail1 | 3 3 | 4 1 | 1 | apart | 1 2 3 5 6 7 9 10 11
copy; reshape 3 4; pick1 | 3 | 4 | 1 | apart | 1 5 9
copy; reshape 3 4; diag0 | 3 | 5 | 0 | apart | 0 5 10
copy; reshape 3 4; diag1 | 3 | 5 | 1 | apart | 1 6 11
copy; reshape 3 4; new0 | 1 3 4 | 12 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 3 4; copy | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 4 3; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 4 3; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 4 3; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 4 3; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 4 3; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 4 3; T | 3 4 | 1 3 | 0 | apart | 0 3 6 9 1 4 7 10 2 5 8 11
copy; reshape 4 3; step0 | 2 3 | 6 1 | 0 | apart | 0 1 2 6 7 8
copy; reshape 4 3; rev0 | 4 3 | -3 1 | 9 | apart | 9 10 11 6 7 8 3 4 5 0 1 2
copy; reshape 4 3; tail0 | 3 3 | 3 1 | 3 | apart | 3 4 5 6 7 8 9 10 11
copy; reshape 4 3; pick0 | 3 | 1 | 3 | apart | 3 4 5
copy; reshape 4 3; step1 | 4 2 | 3 2 | 0 | apart | 0 2 3 5 6 8 9 11
copy; reshape 4 3; rev1 | 4 3 | 3 -1 | 2 | apart | 2 1 0 5 4 3 8 7 6 11 10 9
copy; reshape 4 3; tail1 | 4 2 | 3 1 | 1 | apart | 1 2 4 5 7 8 10 11
copy; reshape 4 3; pick1 | 4 | 3 | 1 | apart | 1 4 7 10
copy; reshape 4 3; diag0 | 3 | 4 | 0 | apart | 0 4 8
copy; reshape 4 3; diag1 | 2 | 4 | 1 | apart | 1 5
copy; reshape 4 3; new0 | 1 4 3 | 12 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 4 3; copy | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2; T | 2 6 | 1 2 | 0 | apart | 0 2 4 6 8 10 1 3 5 7 9 11
copy; reshape 6 2; step0 | 3 2 | 4 1 | 0 | apart | 0 1 4 5 8 9
copy; reshape 6 2; rev0 | 6 2 | -2 1 | 10 | apart | 10 11 8 9 6 7 4 5 2 3 0 1
copy; reshape 6 2; tail0 | 5 2 | 2 1 | 2 | apart | 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2; pick0 | 2 | 1 | 2 | apart | 2 3
copy; reshape 6 2; step1 | 6 1 | 2 2 | 0 | apart | 0 2 4 6 8 10
copy; reshape 6 2; rev1 | 6 2 | 2 -1 | 1 | apart | 1 0 3 2 5 4 7 6 9 8 11 10
copy; reshape 6 2; tail1 | 6 1 | 2 1 | 1 | apart | 1 3 5 7 9 11
copy; reshape 6 2; pick1 | 6 | 2 | 1 | apart | 1 3 5 7 9 11
copy; reshape 6 2; diag0 | 2 | 3 | 0 | apart | 0 3
copy; reshape 6 2; diag1 | 1 | 3 | 1 | apart | 1
copy; reshape 6 2; new0 | 1 6 2 | 12 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 6 2; copy | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 2 3; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 2 3; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 2 3; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 2 3; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 2 3; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; reshape 2 2 3; T | 3 2 2 | 1 3 6 | 0 | apart | 0 6 3 9 1 7 4 10 2 8 5 11
copy; reshape 2 2 3; step0 | 1 2 3 | 12 3 1 | 0 | apart | 0 1 2 3 4 5
copy; reshape 2 2 3; rev0 | 2 2 3 | -6 3 1 | 6 | apart | 6 7 8 9 10 11 0 1 2 3 4 5
copy; reshape 2 2 3; tail0 | 1 2 3 | 6 3 1 | 6 | apart | 6 7 8 9 10 11
copy; reshape 2 2 3; pick0 | 2 3 | 3 1 | 6 | apart | 6 7 8 9 10 11
copy; reshape 2 2 3; step1 | 2 1 3 | 6 6 1 | 0 | apart | 0 1 2 6 7 8
copy; reshape 2 2 3; rev1 | 2 2 3 | 6 -3 1 | 3 | apart | 3 4 5 0 1 2 9 10 11 6 7 8
copy; reshape 2 2 3; tail1 | 2 1 3 | 6 3 1 | 3 | apart | 3 4 5 9 10 11
copy; reshape 2 2 3; pick1 | 2 3 | 6 1 | 3 | apart | 3 4 5 9 10 11
copy; reshape 2 2 3; diag0 | 2 2 | 6 4 | 0 | apart | 0 4 6 10
copy; reshape 2 2 3; diag1 | 2 2 | 6 4 | 1 | apart | 1 5 7 11
copy; reshape 2 2 3; copy | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; step0; reshape 2 3 | 2 3 | 6 2 | 0 | apart | 0 2 4 6 8 10
copy; step0; reshape 3 2 | 3 2 | 4 2 | 0 | apart | 0 2 4 6 8 10
copy; step0; step0 | 3 | 4 | 0 | apart | 0 4 8
copy; step0; rev0 | 6 | -2 | 10 | apart | 10 8 6 4 2 0
copy; step0; tail0 | 5 | 2 | 2 | apart | 2 4 6 8 10
copy; step0; pick0 |  |  | 2 | apart | 2
copy; step0; new0 | 1 6 | 12 2 | 0 | apart | 0 2 4 6 8 10
copy; step0; copy | 6 | 1 | 0 | apart | 0 2 4 6 8 10
copy; rev0; reshape 2 6 | 2 6 | -6 -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; rev0; reshape 3 4 | 3 4 | -4 -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; rev0; reshape 4 3 | 4 3 | -3 -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; rev0; reshape 6 2 | 6 2 | -2 -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; rev0; reshape 2 2 3 | 2 2 3 | -6 -3 -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; rev0; step0 | 6 | -2 | 11 | apart | 11 9 7 5 3 1
copy; rev0; rev0 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; rev0; tail0 | 11 | -1 | 10 | apart | 10 9 8 7 6 5 4 3 2 1 0
copy; rev0; pick0 |  |  | 10 | apart | 10
copy; rev0; new0 | 1 12 | -12 -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; rev0; copy | 12 | 1 | 0 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; tail0; step0 | 6 | 2 | 1 | apart | 1 3 5 7 9 11
copy; tail0; rev0 | 11 | -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1
copy; tail0; tail0 | 10 | 1 | 2 | apart | 2 3 4 5 6 7 8 9 10 11
copy; tail0; pick0 |  |  | 2 | apart | 2
copy; tail0; new0 | 1 11 | 11 1 | 1 | apart | 1 2 3 4 5 6 7 8 9 10 11
copy; tail0; copy | 11 | 1 | 0 | apart | 1 2 3 4 5 6 7 8 9 10 11
copy; pick0; reshape 1 | 1 | 1 | 1 | apart | 1
copy; pick0; new0 | 1 | 1 | 1 | apart | 1
copy; pick0; copy |  |  | 0 | apart | 1
copy; new0; reshape 12 | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; new0; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; new0; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; new0; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; new0; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; new0; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; new0; T | 12 1 | 1 12 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; new0; step1 | 1 6 | 12 2 | 0 | apart | 0 2 4 6 8 10
copy; new0; rev1 | 1 12 | 12 -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; new0; tail1 | 1 11 | 12 1 | 1 | apart | 1 2 3 4 5 6 7 8 9 10 11
copy; new0; pick1 | 1 | 12 | 1 | apart | 1
copy; new0; diag0 | 1 | 13 | 0 | apart | 0
copy; new0; diag1 | 1 | 13 | 1 | apart | 1
copy; new0; new0 | 1 1 12 | 12 12 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; new0; copy | 1 12 | 12 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; copy; reshape 2 6 | 2 6 | 6 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; copy; reshape 3 4 | 3 4 | 4 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; copy; reshape 4 3 | 4 3 | 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; copy; reshape 6 2 | 6 2 | 2 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; copy; reshape 2 2 3 | 2 2 3 | 6 3 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; copy; step0 | 6 | 2 | 0 | apart | 0 2 4 6 8 10
copy; copy; rev0 | 12 | -1 | 11 | apart | 11 10 9 8 7 6 5 4 3 2 1 0
copy; copy; tail0 | 11 | 1 | 1 | apart | 1 2 3 4 5 6 7 8 9 10 11
copy; copy; pick0 |  |  | 1 | apart | 1
copy; copy; new0 | 1 12 | 12 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
copy; copy; copy | 12 | 1 | 0 | apart | 0 1 2 3 4 5 6 7 8 9 10 11
"""
