## NumPy's values for `random_exponential`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const randomExponentialCases* = """
nimarray-reference 1
numpy 2.5.5
function random_exponential
case 0/1.0/6
tol 2
in seed uint32 - : 0
arg scale float 3ff0000000000000
arg size ints 6
out float64 6 : 3fe977cdd108fb06 3ff4184adb0fa85a 3fed8b0b4444705b 3fe930c07892702b 3fe1a23071f87d79 3ff09c4cebbd23b8
case 0/0.25/6
tol 2
in seed uint32 - : 0
arg scale float 3fd0000000000000
arg size ints 6
out float64 6 : 3fc977cdd108fb06 3fd4184adb0fa85a 3fcd8b0b4444705b 3fc930c07892702b 3fc1a23071f87d79 3fd09c4cebbd23b8
case 0/30.0/6
tol 2
in seed uint32 - : 0
arg scale float 403e000000000000
arg size ints 6
out float64 6 : 4037e050f3f86b56 4042d6c62d5eadd4 403bb25a90002955 40379db471094928 4030880d6ad8f5a1 403f25103a02a2f9
case 0/one
tol 2
in seed uint32 - : 0
arg scale float 3ff0000000000000
arg size none
out float64 - : 3fe977cdd108fb06
case 42/1.0/6
tol 2
in seed uint32 - : 42
arg scale float 3ff0000000000000
arg size ints 6
out float64 6 : 3fde087d06e0729c 400814ba8b763c5e 3ff51163eeaed31f 3fed36d34d7305a8 3fc5b6448b9cac7b 3fc5b554cfa5e68e
case 42/0.25/6
tol 2
in seed uint32 - : 42
arg scale float 3fd0000000000000
arg size ints 6
out float64 6 : 3fbe087d06e0729c 3fe814ba8b763c5e 3fd51163eeaed31f 3fcd36d34d7305a8 3fa5b6448b9cac7b 3fa5b554cfa5e68e
case 42/30.0/6
tol 2
in seed uint32 - : 42
arg scale float 403e000000000000
arg size ints 6
out float64 6 : 402c27f536726b72 4056936ee2bed898 4043c04dafc3e5ed 403b6366189bd54e 40145ae042e2e1b3 401459ff82ab8825
case 42/one
tol 2
in seed uint32 - : 42
arg scale float 3ff0000000000000
arg size none
out float64 - : 3fde087d06e0729c
case array3/1.0/6
tol 2
in seed int64 3 : 1 2 3
arg scale float 3ff0000000000000
arg size ints 6
out float64 6 : 3fee1ebe6206c9fa 40016be8be3fab04 3fe4b3751d166f1e 40023c4a225dbf80 3f9ea06965f3e28f 40038cf98fead4be
case array3/0.25/6
tol 2
in seed int64 3 : 1 2 3
arg scale float 3fd0000000000000
arg size ints 6
out float64 6 : 3fce1ebe6206c9fa 3fe16be8be3fab04 3fc4b3751d166f1e 3fe23c4a225dbf80 3f7ea06965f3e28f 3fe38cf98fead4be
case array3/30.0/6
tol 2
in seed int64 3 : 1 2 3
arg scale float 403e000000000000
arg size ints 6
out float64 6 : 403c3cd27be65d5a 4050552a325bb054 4033683dcb45082c 405118858037e388 3fecb662cf94a466 40525429f6ec2772
case array3/one
tol 2
in seed int64 3 : 1 2 3
arg scale float 3ff0000000000000
arg size none
out float64 - : 3fee1ebe6206c9fa
"""
