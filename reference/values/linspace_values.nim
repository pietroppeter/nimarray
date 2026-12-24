## NumPy's values for `linspace`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const linspaceCases* = """
nimarray-reference 1
numpy 2.5.5
function linspace
case float64/0.0:1.0/n0
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 0
arg endpoint bool 1
out float64 0 :
case float32/0.0:1.0/n0
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 0
arg endpoint bool 1
arg dtype str float32
out float32 0 :
case float64/0.0:1.0/n0-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 0
arg endpoint bool 0
out float64 0 :
case float32/0.0:1.0/n0-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 0
arg endpoint bool 0
arg dtype str float32
out float32 0 :
case float64/0.0:1.0/n1
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 1
arg endpoint bool 1
out float64 1 : 0000000000000000
case float32/0.0:1.0/n1
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 1
arg endpoint bool 1
arg dtype str float32
out float32 1 : 00000000
case float64/0.0:1.0/n1-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 1
arg endpoint bool 0
out float64 1 : 0000000000000000
case float32/0.0:1.0/n1-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 1
arg endpoint bool 0
arg dtype str float32
out float32 1 : 00000000
case float64/0.0:1.0/n2
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 2
arg endpoint bool 1
out float64 2 : 0000000000000000 3ff0000000000000
case float32/0.0:1.0/n2
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 2
arg endpoint bool 1
arg dtype str float32
out float32 2 : 00000000 3f800000
case float64/0.0:1.0/n2-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 2
arg endpoint bool 0
out float64 2 : 0000000000000000 3fe0000000000000
case float32/0.0:1.0/n2-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 2
arg endpoint bool 0
arg dtype str float32
out float32 2 : 00000000 3f000000
case float64/0.0:1.0/n3
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 3
arg endpoint bool 1
out float64 3 : 0000000000000000 3fe0000000000000 3ff0000000000000
case float32/0.0:1.0/n3
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 3
arg endpoint bool 1
arg dtype str float32
out float32 3 : 00000000 3f000000 3f800000
case float64/0.0:1.0/n3-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 3
arg endpoint bool 0
out float64 3 : 0000000000000000 3fd5555555555555 3fe5555555555555
case float32/0.0:1.0/n3-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 3
arg endpoint bool 0
arg dtype str float32
out float32 3 : 00000000 3eaaaaab 3f2aaaab
case float64/0.0:1.0/n5
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 5
arg endpoint bool 1
out float64 5 : 0000000000000000 3fd0000000000000 3fe0000000000000 3fe8000000000000 3ff0000000000000
case float32/0.0:1.0/n5
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 5
arg endpoint bool 1
arg dtype str float32
out float32 5 : 00000000 3e800000 3f000000 3f400000 3f800000
case float64/0.0:1.0/n5-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 5
arg endpoint bool 0
out float64 5 : 0000000000000000 3fc999999999999a 3fd999999999999a 3fe3333333333334 3fe999999999999a
case float32/0.0:1.0/n5-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 5
arg endpoint bool 0
arg dtype str float32
out float32 5 : 00000000 3e4ccccd 3ecccccd 3f19999a 3f4ccccd
case float64/0.0:1.0/n10
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 10
arg endpoint bool 1
out float64 10 : 0000000000000000 3fbc71c71c71c71c 3fcc71c71c71c71c 3fd5555555555555 3fdc71c71c71c71c 3fe1c71c71c71c72 3fe5555555555555 3fe8e38e38e38e38 3fec71c71c71c71c 3ff0000000000000
case float32/0.0:1.0/n10
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 10
arg endpoint bool 1
arg dtype str float32
out float32 10 : 00000000 3de38e39 3e638e39 3eaaaaab 3ee38e39 3f0e38e4 3f2aaaab 3f471c72 3f638e39 3f800000
case float64/0.0:1.0/n10-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 10
arg endpoint bool 0
out float64 10 : 0000000000000000 3fb999999999999a 3fc999999999999a 3fd3333333333334 3fd999999999999a 3fe0000000000000 3fe3333333333334 3fe6666666666667 3fe999999999999a 3feccccccccccccd
case float32/0.0:1.0/n10-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 10
arg endpoint bool 0
arg dtype str float32
out float32 10 : 00000000 3dcccccd 3e4ccccd 3e99999a 3ecccccd 3f000000 3f19999a 3f333333 3f4ccccd 3f666666
case float64/0.0:1.0/n11
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 11
arg endpoint bool 1
out float64 11 : 0000000000000000 3fb999999999999a 3fc999999999999a 3fd3333333333334 3fd999999999999a 3fe0000000000000 3fe3333333333334 3fe6666666666667 3fe999999999999a 3feccccccccccccd 3ff0000000000000
case float32/0.0:1.0/n11
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 11
arg endpoint bool 1
arg dtype str float32
out float32 11 : 00000000 3dcccccd 3e4ccccd 3e99999a 3ecccccd 3f000000 3f19999a 3f333333 3f4ccccd 3f666666 3f800000
case float64/0.0:1.0/n11-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 11
arg endpoint bool 0
out float64 11 : 0000000000000000 3fb745d1745d1746 3fc745d1745d1746 3fd1745d1745d174 3fd745d1745d1746 3fdd1745d1745d18 3fe1745d1745d174 3fe45d1745d1745d 3fe745d1745d1746 3fea2e8ba2e8ba2f 3fed1745d1745d18
case float32/0.0:1.0/n11-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 11
arg endpoint bool 0
arg dtype str float32
out float32 11 : 00000000 3dba2e8c 3e3a2e8c 3e8ba2e9 3eba2e8c 3ee8ba2f 3f0ba2e9 3f22e8ba 3f3a2e8c 3f51745d 3f68ba2f
case float64/0.0:1.0/n50
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 50
arg endpoint bool 1
out float64 50 : 0000000000000000 3f94e5e0a72f0539 3fa4e5e0a72f0539 3faf58d0fac687d6 3fb4e5e0a72f0539 3fba1f58d0fac687 3fbf58d0fac687d6 3fc2492492492492 3fc4e5e0a72f0539 3fc7829cbc14e5e0 3fca1f58d0fac687 3fccbc14e5e0a72e 3fcf58d0fac687d6 3fd0fac687d6343e 3fd2492492492492 3fd397829cbc14e5 3fd4e5e0a72f0539 3fd6343eb1a1f58d 3fd7829cbc14e5e0 3fd8d0fac687d634 3fda1f58d0fac687 3fdb6db6db6db6db 3fdcbc14e5e0a72e 3fde0a72f0539782 3fdf58d0fac687d6 3fe05397829cbc15 3fe0fac687d6343e 3fe1a1f58d0fac68 3fe2492492492492 3fe2f05397829cbc 3fe397829cbc14e5 3fe43eb1a1f58d0f 3fe4e5e0a72f0539 3fe58d0fac687d63 3fe6343eb1a1f58d 3fe6db6db6db6db6 3fe7829cbc14e5e0 3fe829cbc14e5e0a 3fe8d0fac687d634 3fe97829cbc14e5d 3fea1f58d0fac687 3feac687d6343eb1 3feb6db6db6db6db 3fec14e5e0a72f05 3fecbc14e5e0a72e 3fed6343eb1a1f58 3fee0a72f0539782 3feeb1a1f58d0fac 3fef58d0fac687d6 3ff0000000000000
case float32/0.0:1.0/n50
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 50
arg endpoint bool 1
arg dtype str float32
out float32 50 : 00000000 3ca72f05 3d272f05 3d7ac688 3da72f05 3dd0fac7 3dfac688 3e124925 3e272f05 3e3c14e6 3e50fac7 3e65e0a7 3e7ac688 3e87d634 3e924925 3e9cbc15 3ea72f05 3eb1a1f6 3ebc14e6 3ec687d6 3ed0fac7 3edb6db7 3ee5e0a7 3ef05398 3efac688 3f029cbc 3f07d634 3f0d0fac 3f124925 3f17829d 3f1cbc15 3f21f58d 3f272f05 3f2c687d 3f31a1f6 3f36db6e 3f3c14e6 3f414e5e 3f4687d6 3f4bc14e 3f50fac7 3f56343f 3f5b6db7 3f60a72f 3f65e0a7 3f6b1a1f 3f705398 3f758d10 3f7ac688 3f800000
case float64/0.0:1.0/n50-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 50
arg endpoint bool 0
out float64 50 : 0000000000000000 3f947ae147ae147b 3fa47ae147ae147b 3faeb851eb851eb8 3fb47ae147ae147b 3fb999999999999a 3fbeb851eb851eb8 3fc1eb851eb851ec 3fc47ae147ae147b 3fc70a3d70a3d70a 3fc999999999999a 3fcc28f5c28f5c29 3fceb851eb851eb8 3fd0a3d70a3d70a4 3fd1eb851eb851ec 3fd3333333333333 3fd47ae147ae147b 3fd5c28f5c28f5c3 3fd70a3d70a3d70a 3fd851eb851eb852 3fd999999999999a 3fdae147ae147ae1 3fdc28f5c28f5c29 3fdd70a3d70a3d71 3fdeb851eb851eb8 3fe0000000000000 3fe0a3d70a3d70a4 3fe147ae147ae148 3fe1eb851eb851ec 3fe28f5c28f5c28f 3fe3333333333333 3fe3d70a3d70a3d7 3fe47ae147ae147b 3fe51eb851eb851f 3fe5c28f5c28f5c3 3fe6666666666667 3fe70a3d70a3d70a 3fe7ae147ae147ae 3fe851eb851eb852 3fe8f5c28f5c28f6 3fe999999999999a 3fea3d70a3d70a3e 3feae147ae147ae1 3feb851eb851eb85 3fec28f5c28f5c29 3feccccccccccccd 3fed70a3d70a3d71 3fee147ae147ae15 3feeb851eb851eb8 3fef5c28f5c28f5c
case float32/0.0:1.0/n50-open
tol 0
arg start float 0000000000000000
arg stop float 3ff0000000000000
arg num int 50
arg endpoint bool 0
arg dtype str float32
out float32 50 : 00000000 3ca3d70a 3d23d70a 3d75c28f 3da3d70a 3dcccccd 3df5c28f 3e0f5c29 3e23d70a 3e3851ec 3e4ccccd 3e6147ae 3e75c28f 3e851eb8 3e8f5c29 3e99999a 3ea3d70a 3eae147b 3eb851ec 3ec28f5c 3ecccccd 3ed70a3d 3ee147ae 3eeb851f 3ef5c28f 3f000000 3f051eb8 3f0a3d71 3f0f5c29 3f147ae1 3f19999a 3f1eb852 3f23d70a 3f28f5c3 3f2e147b 3f333333 3f3851ec 3f3d70a4 3f428f5c 3f47ae14 3f4ccccd 3f51eb85 3f570a3d 3f5c28f6 3f6147ae 3f666666 3f6b851f 3f70a3d7 3f75c28f 3f7ae148
case float64/1.0:0.0/n0
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 0
arg endpoint bool 1
out float64 0 :
case float32/1.0:0.0/n0
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 0
arg endpoint bool 1
arg dtype str float32
out float32 0 :
case float64/1.0:0.0/n0-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 0
arg endpoint bool 0
out float64 0 :
case float32/1.0:0.0/n0-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 0
arg endpoint bool 0
arg dtype str float32
out float32 0 :
case float64/1.0:0.0/n1
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 1
arg endpoint bool 1
out float64 1 : 3ff0000000000000
case float32/1.0:0.0/n1
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 1
arg endpoint bool 1
arg dtype str float32
out float32 1 : 3f800000
case float64/1.0:0.0/n1-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 1
arg endpoint bool 0
out float64 1 : 3ff0000000000000
case float32/1.0:0.0/n1-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 1
arg endpoint bool 0
arg dtype str float32
out float32 1 : 3f800000
case float64/1.0:0.0/n2
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 2
arg endpoint bool 1
out float64 2 : 3ff0000000000000 0000000000000000
case float32/1.0:0.0/n2
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 2
arg endpoint bool 1
arg dtype str float32
out float32 2 : 3f800000 00000000
case float64/1.0:0.0/n2-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 2
arg endpoint bool 0
out float64 2 : 3ff0000000000000 3fe0000000000000
case float32/1.0:0.0/n2-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 2
arg endpoint bool 0
arg dtype str float32
out float32 2 : 3f800000 3f000000
case float64/1.0:0.0/n3
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 3
arg endpoint bool 1
out float64 3 : 3ff0000000000000 3fe0000000000000 0000000000000000
case float32/1.0:0.0/n3
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 3
arg endpoint bool 1
arg dtype str float32
out float32 3 : 3f800000 3f000000 00000000
case float64/1.0:0.0/n3-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 3
arg endpoint bool 0
out float64 3 : 3ff0000000000000 3fe5555555555556 3fd5555555555556
case float32/1.0:0.0/n3-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 3
arg endpoint bool 0
arg dtype str float32
out float32 3 : 3f800000 3f2aaaab 3eaaaaab
case float64/1.0:0.0/n5
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 5
arg endpoint bool 1
out float64 5 : 3ff0000000000000 3fe8000000000000 3fe0000000000000 3fd0000000000000 0000000000000000
case float32/1.0:0.0/n5
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 5
arg endpoint bool 1
arg dtype str float32
out float32 5 : 3f800000 3f400000 3f000000 3e800000 00000000
case float64/1.0:0.0/n5-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 5
arg endpoint bool 0
out float64 5 : 3ff0000000000000 3fe999999999999a 3fe3333333333333 3fd9999999999998 3fc9999999999998
case float32/1.0:0.0/n5-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 5
arg endpoint bool 0
arg dtype str float32
out float32 5 : 3f800000 3f4ccccd 3f19999a 3ecccccd 3e4ccccd
case float64/1.0:0.0/n10
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 10
arg endpoint bool 1
out float64 10 : 3ff0000000000000 3fec71c71c71c71c 3fe8e38e38e38e39 3fe5555555555556 3fe1c71c71c71c72 3fdc71c71c71c71c 3fd5555555555556 3fcc71c71c71c720 3fbc71c71c71c720 0000000000000000
case float32/1.0:0.0/n10
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 10
arg endpoint bool 1
arg dtype str float32
out float32 10 : 3f800000 3f638e39 3f471c72 3f2aaaab 3f0e38e4 3ee38e39 3eaaaaab 3e638e39 3de38e39 00000000
case float64/1.0:0.0/n10-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 10
arg endpoint bool 0
out float64 10 : 3ff0000000000000 3feccccccccccccd 3fe999999999999a 3fe6666666666666 3fe3333333333333 3fe0000000000000 3fd9999999999998 3fd3333333333332 3fc9999999999998 3fb9999999999998
case float32/1.0:0.0/n10-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 10
arg endpoint bool 0
arg dtype str float32
out float32 10 : 3f800000 3f666666 3f4ccccd 3f333333 3f19999a 3f000000 3ecccccd 3e99999a 3e4ccccd 3dcccccd
case float64/1.0:0.0/n11
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 11
arg endpoint bool 1
out float64 11 : 3ff0000000000000 3feccccccccccccd 3fe999999999999a 3fe6666666666666 3fe3333333333333 3fe0000000000000 3fd9999999999998 3fd3333333333332 3fc9999999999998 3fb9999999999998 0000000000000000
case float32/1.0:0.0/n11
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 11
arg endpoint bool 1
arg dtype str float32
out float32 11 : 3f800000 3f666666 3f4ccccd 3f333333 3f19999a 3f000000 3ecccccd 3e99999a 3e4ccccd 3dcccccd 00000000
case float64/1.0:0.0/n11-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 11
arg endpoint bool 0
out float64 11 : 3ff0000000000000 3fed1745d1745d17 3fea2e8ba2e8ba2e 3fe745d1745d1746 3fe45d1745d1745d 3fe1745d1745d174 3fdd1745d1745d18 3fd745d1745d1746 3fd1745d1745d174 3fc745d1745d1744 3fb745d1745d1740
case float32/1.0:0.0/n11-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 11
arg endpoint bool 0
arg dtype str float32
out float32 11 : 3f800000 3f68ba2f 3f51745d 3f3a2e8c 3f22e8ba 3f0ba2e9 3ee8ba2f 3eba2e8c 3e8ba2e9 3e3a2e8c 3dba2e8c
case float64/1.0:0.0/n50
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 50
arg endpoint bool 1
out float64 50 : 3ff0000000000000 3fef58d0fac687d6 3feeb1a1f58d0fac 3fee0a72f0539783 3fed6343eb1a1f59 3fecbc14e5e0a72f 3fec14e5e0a72f05 3feb6db6db6db6dc 3feac687d6343eb2 3fea1f58d0fac688 3fe97829cbc14e5e 3fe8d0fac687d634 3fe829cbc14e5e0a 3fe7829cbc14e5e1 3fe6db6db6db6db7 3fe6343eb1a1f58e 3fe58d0fac687d64 3fe4e5e0a72f053a 3fe43eb1a1f58d10 3fe397829cbc14e6 3fe2f05397829cbc 3fe2492492492492 3fe1a1f58d0fac69 3fe0fac687d6343f 3fe05397829cbc15 3fdf58d0fac687d6 3fde0a72f0539784 3fdcbc14e5e0a730 3fdb6db6db6db6dc 3fda1f58d0fac688 3fd8d0fac687d636 3fd7829cbc14e5e2 3fd6343eb1a1f58e 3fd4e5e0a72f053a 3fd397829cbc14e6 3fd2492492492494 3fd0fac687d63440 3fcf58d0fac687d8 3fccbc14e5e0a730 3fca1f58d0fac68c 3fc7829cbc14e5e4 3fc4e5e0a72f053c 3fc2492492492494 3fbf58d0fac687d8 3fba1f58d0fac690 3fb4e5e0a72f0540 3faf58d0fac687e0 3fa4e5e0a72f0540 3f94e5e0a72f0540 0000000000000000
case float32/1.0:0.0/n50
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 50
arg endpoint bool 1
arg dtype str float32
out float32 50 : 3f800000 3f7ac688 3f758d10 3f705398 3f6b1a1f 3f65e0a7 3f60a72f 3f5b6db7 3f56343f 3f50fac7 3f4bc14e 3f4687d6 3f414e5e 3f3c14e6 3f36db6e 3f31a1f6 3f2c687d 3f272f05 3f21f58d 3f1cbc15 3f17829d 3f124925 3f0d0fac 3f07d634 3f029cbc 3efac688 3ef05398 3ee5e0a7 3edb6db7 3ed0fac7 3ec687d6 3ebc14e6 3eb1a1f6 3ea72f05 3e9cbc15 3e924925 3e87d634 3e7ac688 3e65e0a7 3e50fac7 3e3c14e6 3e272f05 3e124925 3dfac688 3dd0fac7 3da72f05 3d7ac688 3d272f05 3ca72f05 00000000
case float64/1.0:0.0/n50-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 50
arg endpoint bool 0
out float64 50 : 3ff0000000000000 3fef5c28f5c28f5c 3feeb851eb851eb8 3fee147ae147ae14 3fed70a3d70a3d71 3feccccccccccccd 3fec28f5c28f5c29 3feb851eb851eb85 3feae147ae147ae1 3fea3d70a3d70a3e 3fe999999999999a 3fe8f5c28f5c28f6 3fe851eb851eb852 3fe7ae147ae147ae 3fe70a3d70a3d70a 3fe6666666666666 3fe5c28f5c28f5c2 3fe51eb851eb851e 3fe47ae147ae147b 3fe3d70a3d70a3d7 3fe3333333333333 3fe28f5c28f5c290 3fe1eb851eb851ec 3fe147ae147ae148 3fe0a3d70a3d70a4 3fe0000000000000 3fdeb851eb851eb8 3fdd70a3d70a3d70 3fdc28f5c28f5c28 3fdae147ae147ae2 3fd999999999999a 3fd851eb851eb852 3fd70a3d70a3d70a 3fd5c28f5c28f5c2 3fd47ae147ae147a 3fd3333333333332 3fd1eb851eb851ec 3fd0a3d70a3d70a4 3fceb851eb851eb8 3fcc28f5c28f5c28 3fc9999999999998 3fc70a3d70a3d708 3fc47ae147ae147c 3fc1eb851eb851ec 3fbeb851eb851eb8 3fb9999999999998 3fb47ae147ae1478 3faeb851eb851eb0 3fa47ae147ae1480 3f947ae147ae1480
case float32/1.0:0.0/n50-open
tol 0
arg start float 3ff0000000000000
arg stop float 0000000000000000
arg num int 50
arg endpoint bool 0
arg dtype str float32
out float32 50 : 3f800000 3f7ae148 3f75c28f 3f70a3d7 3f6b851f 3f666666 3f6147ae 3f5c28f6 3f570a3d 3f51eb85 3f4ccccd 3f47ae14 3f428f5c 3f3d70a4 3f3851ec 3f333333 3f2e147b 3f28f5c3 3f23d70a 3f1eb852 3f19999a 3f147ae1 3f0f5c29 3f0a3d71 3f051eb8 3f000000 3ef5c28f 3eeb851f 3ee147ae 3ed70a3d 3ecccccd 3ec28f5c 3eb851ec 3eae147b 3ea3d70a 3e99999a 3e8f5c29 3e851eb8 3e75c28f 3e6147ae 3e4ccccd 3e3851ec 3e23d70a 3e0f5c29 3df5c28f 3dcccccd 3da3d70a 3d75c28f 3d23d70a 3ca3d70a
case float64/-2.5:7.25/n0
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 0
arg endpoint bool 1
out float64 0 :
case float32/-2.5:7.25/n0
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 0
arg endpoint bool 1
arg dtype str float32
out float32 0 :
case float64/-2.5:7.25/n0-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 0
arg endpoint bool 0
out float64 0 :
case float32/-2.5:7.25/n0-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 0
arg endpoint bool 0
arg dtype str float32
out float32 0 :
case float64/-2.5:7.25/n1
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 1
arg endpoint bool 1
out float64 1 : c004000000000000
case float32/-2.5:7.25/n1
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 1
arg endpoint bool 1
arg dtype str float32
out float32 1 : c0200000
case float64/-2.5:7.25/n1-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 1
arg endpoint bool 0
out float64 1 : c004000000000000
case float32/-2.5:7.25/n1-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 1
arg endpoint bool 0
arg dtype str float32
out float32 1 : c0200000
case float64/-2.5:7.25/n2
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 2
arg endpoint bool 1
out float64 2 : c004000000000000 401d000000000000
case float32/-2.5:7.25/n2
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 2
arg endpoint bool 1
arg dtype str float32
out float32 2 : c0200000 40e80000
case float64/-2.5:7.25/n2-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 2
arg endpoint bool 0
out float64 2 : c004000000000000 4003000000000000
case float32/-2.5:7.25/n2-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 2
arg endpoint bool 0
arg dtype str float32
out float32 2 : c0200000 40180000
case float64/-2.5:7.25/n3
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 3
arg endpoint bool 1
out float64 3 : c004000000000000 4003000000000000 401d000000000000
case float32/-2.5:7.25/n3
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 3
arg endpoint bool 1
arg dtype str float32
out float32 3 : c0200000 40180000 40e80000
case float64/-2.5:7.25/n3-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 3
arg endpoint bool 0
out float64 3 : c004000000000000 3fe8000000000000 4010000000000000
case float32/-2.5:7.25/n3-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 3
arg endpoint bool 0
arg dtype str float32
out float32 3 : c0200000 3f400000 40800000
case float64/-2.5:7.25/n5
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 5
arg endpoint bool 1
out float64 5 : c004000000000000 bfb0000000000000 4003000000000000 4013400000000000 401d000000000000
case float32/-2.5:7.25/n5
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 5
arg endpoint bool 1
arg dtype str float32
out float32 5 : c0200000 bd800000 40180000 409a0000 40e80000
case float64/-2.5:7.25/n5-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 5
arg endpoint bool 0
out float64 5 : c004000000000000 bfe199999999999a 3ff6666666666666 400acccccccccccc 4015333333333333
case float32/-2.5:7.25/n5-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 5
arg endpoint bool 0
arg dtype str float32
out float32 5 : c0200000 bf0ccccd 3fb33333 40566666 40a9999a
case float64/-2.5:7.25/n10
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 10
arg endpoint bool 1
out float64 10 : c004000000000000 bff6aaaaaaaaaaab bfd5555555555558 3fe8000000000000 3ffd555555555554 4007555555555554 4010000000000000 4014555555555555 4018aaaaaaaaaaaa 401d000000000000
case float32/-2.5:7.25/n10
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 10
arg endpoint bool 1
arg dtype str float32
out float32 10 : c0200000 bfb55555 beaaaaab 3f400000 3feaaaab 403aaaab 40800000 40a2aaab 40c55555 40e80000
case float64/-2.5:7.25/n10-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 10
arg endpoint bool 0
out float64 10 : c004000000000000 bff8666666666666 bfe199999999999a 3fdb333333333330 3ff6666666666666 4003000000000000 400acccccccccccc 40114ccccccccccd 4015333333333333 401919999999999a
case float32/-2.5:7.25/n10-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 10
arg endpoint bool 0
arg dtype str float32
out float32 10 : c0200000 bfc33333 bf0ccccd 3ed9999a 3fb33333 40180000 40566666 408a6666 40a9999a 40c8cccd
case float64/-2.5:7.25/n11
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 11
arg endpoint bool 1
out float64 11 : c004000000000000 bff8666666666666 bfe199999999999a 3fdb333333333330 3ff6666666666666 4003000000000000 400acccccccccccc 40114ccccccccccd 4015333333333333 401919999999999a 401d000000000000
case float32/-2.5:7.25/n11
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 11
arg endpoint bool 1
arg dtype str float32
out float32 11 : c0200000 bfc33333 bf0ccccd 3ed9999a 3fb33333 40180000 40566666 408a6666 40a9999a 40c8cccd 40e80000
case float64/-2.5:7.25/n11-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 11
arg endpoint bool 0
out float64 11 : c004000000000000 bff9d1745d1745d2 bfe745d1745d1746 3fc45d1745d17460 3ff0ba2e8ba2e8ba 3ffee8ba2e8ba2e8 40068ba2e8ba2e8c 400da2e8ba2e8ba2 40125d1745d1745d 4015e8ba2e8ba2e9 4019745d1745d174
case float32/-2.5:7.25/n11-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 11
arg endpoint bool 0
arg dtype str float32
out float32 11 : c0200000 bfce8ba3 bf3a2e8c 3e22e8ba 3f85d174 3ff745d1 40345d17 406d1746 4092e8ba 40af45d1 40cba2e9
case float64/-2.5:7.25/n50
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 50
arg endpoint bool 1
out float64 50 : c004000000000000 c002687d6343eb1a c000d0fac687d634 bffe72f05397829d bffb43eb1a1f58d1 bff814e5e0a72f05 bff4e5e0a72f053a bff1b6db6db6db6e bfed0fac687d6344 bfe6b1a1f58d0fac bfe05397829cbc14 bfd3eb1a1f58d0f8 bfbcbc14e5e0a740 3fb6343eb1a1f580 3fd2492492492490 3fdf05397829cbc0 3fe5e0a72f053978 3fec3eb1a1f58d10 3ff14e5e0a72f054 3ff47d6343eb1a20 3ff7ac687d6343ec 3ffadb6db6db6db8 3ffe0a72f0539784 40009cbc14e5e0a8 4002343eb1a1f58c 4003cbc14e5e0a72 40056343eb1a1f58 4006fac687d6343e 4008924924924924 400a29cbc14e5e0a 400bc14e5e0a72f0 400d58d0fac687d6 400ef05397829cbc 401043eb1a1f58d1 40110fac687d6344 4011db6db6db6db7 4012a72f0539782a 401372f05397829d 40143eb1a1f58d10 40150a72f0539783 4015d6343eb1a1f6 4016a1f58d0fac68 40176db6db6db6dc 4018397829cbc14e 401905397829cbc2 4019d0fac687d634 401a9cbc14e5e0a8 401b687d6343eb1a 401c343eb1a1f58c 401d000000000000
case float32/-2.5:7.25/n50
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 50
arg endpoint bool 1
arg dtype str float32
out float32 50 : c0200000 c01343eb c00687d6 bff39783 bfda1f59 bfc0a72f bfa72f05 bf8db6db bf687d63 bf358d10 bf029cbc be9f58d1 bde5e0a7 3db1a1f6 3e924925 3ef829cc 3f2f0539 3f61f58d 3f8a72f0 3fa3eb1a 3fbd6344 3fd6db6e 3ff05398 4004e5e1 4011a1f6 401e5e0a 402b1a1f 4037d634 40449249 40514e5e 405e0a73 406ac688 4077829d 40821f59 40887d63 408edb6e 40953978 409b9783 40a1f58d 40a85398 40aeb1a2 40b50fac 40bb6db7 40c1cbc1 40c829cc 40ce87d6 40d4e5e1 40db43eb 40e1a1f6 40e80000
case float64/-2.5:7.25/n50-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 50
arg endpoint bool 0
out float64 50 : c004000000000000 c00270a3d70a3d71 c000e147ae147ae1 bffea3d70a3d70a4 bffb851eb851eb85 bff8666666666666 bff547ae147ae148 bff228f5c28f5c29 bfee147ae147ae14 bfe7d70a3d70a3d6 bfe1999999999998 bfd6b851eb851eb8 bfc47ae147ae1480 3fa1eb851eb85200 3fcd70a3d70a3d70 3fdb333333333338 3fe3d70a3d70a3d8 3fea147ae147ae14 3ff028f5c28f5c2a 3ff347ae147ae148 3ff6666666666668 3ff9851eb851eb84 3ffca3d70a3d70a4 3fffc28f5c28f5c4 400170a3d70a3d70 4003000000000000 40048f5c28f5c290 40061eb851eb8520 4007ae147ae147ae 40093d70a3d70a3e 400accccccccccce 400c5c28f5c28f5c 400deb851eb851ec 400f7ae147ae147c 4010851eb851eb85 40114ccccccccccd 4012147ae147ae15 4012dc28f5c28f5c 4013a3d70a3d70a4 40146b851eb851ec 4015333333333334 4015fae147ae147b 4016c28f5c28f5c2 40178a3d70a3d70a 401851eb851eb852 401919999999999a 4019e147ae147ae2 401aa8f5c28f5c2a 401b70a3d70a3d70 401c3851eb851eb8
case float32/-2.5:7.25/n50-open
tol 0
arg start float c004000000000000
arg stop float 401d000000000000
arg num int 50
arg endpoint bool 0
arg dtype str float32
out float32 50 : c0200000 c013851f c0070a3d bff51eb8 bfdc28f6 bfc33333 bfaa3d71 bf9147ae bf70a3d7 bf3eb852 bf0ccccd beb5c28f be23d70a 3d0f5c29 3e6b851f 3ed9999a 3f1eb852 3f50a3d7 3f8147ae 3f9a3d71 3fb33333 3fcc28f6 3fe51eb8 3ffe147b 400b851f 40180000 40247ae1 4030f5c3 403d70a4 4049eb85 40566666 4062e148 406f5c29 407bd70a 408428f6 408a6666 4090a3d7 4096e148 409d1eb8 40a35c29 40a9999a 40afd70a 40b6147b 40bc51ec 40c28f5c 40c8cccd 40cf0a3d 40d547ae 40db851f 40e1c28f
case float64/0.1:0.7/n0
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 0
arg endpoint bool 1
out float64 0 :
case float32/0.1:0.7/n0
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 0
arg endpoint bool 1
arg dtype str float32
out float32 0 :
case float64/0.1:0.7/n0-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 0
arg endpoint bool 0
out float64 0 :
case float32/0.1:0.7/n0-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 0
arg endpoint bool 0
arg dtype str float32
out float32 0 :
case float64/0.1:0.7/n1
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 1
arg endpoint bool 1
out float64 1 : 3fb999999999999a
case float32/0.1:0.7/n1
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 1
arg endpoint bool 1
arg dtype str float32
out float32 1 : 3dcccccd
case float64/0.1:0.7/n1-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 1
arg endpoint bool 0
out float64 1 : 3fb999999999999a
case float32/0.1:0.7/n1-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 1
arg endpoint bool 0
arg dtype str float32
out float32 1 : 3dcccccd
case float64/0.1:0.7/n2
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 2
arg endpoint bool 1
out float64 2 : 3fb999999999999a 3fe6666666666666
case float32/0.1:0.7/n2
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 2
arg endpoint bool 1
arg dtype str float32
out float32 2 : 3dcccccd 3f333333
case float64/0.1:0.7/n2-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 2
arg endpoint bool 0
out float64 2 : 3fb999999999999a 3fd999999999999a
case float32/0.1:0.7/n2-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 2
arg endpoint bool 0
arg dtype str float32
out float32 2 : 3dcccccd 3ecccccd
case float64/0.1:0.7/n3
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 3
arg endpoint bool 1
out float64 3 : 3fb999999999999a 3fd999999999999a 3fe6666666666666
case float32/0.1:0.7/n3
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 3
arg endpoint bool 1
arg dtype str float32
out float32 3 : 3dcccccd 3ecccccd 3f333333
case float64/0.1:0.7/n3-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 3
arg endpoint bool 0
out float64 3 : 3fb999999999999a 3fd3333333333333 3fe0000000000000
case float32/0.1:0.7/n3-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 3
arg endpoint bool 0
arg dtype str float32
out float32 3 : 3dcccccd 3e99999a 3f000000
case float64/0.1:0.7/n5
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 5
arg endpoint bool 1
out float64 5 : 3fb999999999999a 3fd0000000000000 3fd999999999999a 3fe1999999999999 3fe6666666666666
case float32/0.1:0.7/n5
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 5
arg endpoint bool 1
arg dtype str float32
out float32 5 : 3dcccccd 3e800000 3ecccccd 3f0ccccd 3f333333
case float64/0.1:0.7/n5-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 5
arg endpoint bool 0
out float64 5 : 3fb999999999999a 3fcc28f5c28f5c29 3fd5c28f5c28f5c2 3fdd70a3d70a3d70 3fe28f5c28f5c28f
case float32/0.1:0.7/n5-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 5
arg endpoint bool 0
arg dtype str float32
out float32 5 : 3dcccccd 3e6147ae 3eae147b 3eeb851f 3f147ae1
case float64/0.1:0.7/n10
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 10
arg endpoint bool 1
out float64 10 : 3fb999999999999a 3fc5555555555556 3fcdddddddddddde 3fd3333333333334 3fd7777777777778 3fdbbbbbbbbbbbbc 3fe0000000000000 3fe2222222222222 3fe4444444444444 3fe6666666666666
case float32/0.1:0.7/n10
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 10
arg endpoint bool 1
arg dtype str float32
out float32 10 : 3dcccccd 3e2aaaab 3e6eeeef 3e99999a 3ebbbbbc 3eddddde 3f000000 3f111111 3f222222 3f333333
case float64/0.1:0.7/n10-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 10
arg endpoint bool 0
out float64 10 : 3fb999999999999a 3fc47ae147ae147b 3fcc28f5c28f5c29 3fd1eb851eb851ec 3fd5c28f5c28f5c2 3fd999999999999a 3fdd70a3d70a3d70 3fe0a3d70a3d70a4 3fe28f5c28f5c28f 3fe47ae147ae147b
case float32/0.1:0.7/n10-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 10
arg endpoint bool 0
arg dtype str float32
out float32 10 : 3dcccccd 3e23d70a 3e6147ae 3e8f5c29 3eae147b 3ecccccd 3eeb851f 3f051eb8 3f147ae1 3f23d70a
case float64/0.1:0.7/n11
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 11
arg endpoint bool 1
out float64 11 : 3fb999999999999a 3fc47ae147ae147b 3fcc28f5c28f5c29 3fd1eb851eb851ec 3fd5c28f5c28f5c2 3fd999999999999a 3fdd70a3d70a3d70 3fe0a3d70a3d70a4 3fe28f5c28f5c28f 3fe47ae147ae147b 3fe6666666666666
case float32/0.1:0.7/n11
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 11
arg endpoint bool 1
arg dtype str float32
out float32 11 : 3dcccccd 3e23d70a 3e6147ae 3e8f5c29 3eae147b 3ecccccd 3eeb851f 3f051eb8 3f147ae1 3f23d70a 3f333333
case float64/0.1:0.7/n11-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 11
arg endpoint bool 0
out float64 11 : 3fb999999999999a 3fc3c8253c8253c8 3fcac37dac37dac4 3fd0df6b0df6b0e0 3fd45d1745d1745d 3fd7dac37dac37da 3fdb586fb586fb58 3fded61bed61bed6 3fe129e4129e412a 3fe2e8ba2e8ba2e9 3fe4a7904a7904a7
case float32/0.1:0.7/n11-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 11
arg endpoint bool 0
arg dtype str float32
out float32 11 : 3dcccccd 3e1e412a 3e561bed 3e86fb58 3ea2e8ba 3ebed61c 3edac37e 3ef6b0df 3f094f21 3f1745d1 3f253c82
case float64/0.1:0.7/n50
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 50
arg endpoint bool 1
out float64 50 : 3fb999999999999a 3fbcbc14e5e0a72f 3fbfde903227b4c5 3fc18085bf37612d 3fc311c3655ae7f8 3fc4a3010b7e6ec2 3fc6343eb1a1f58d 3fc7c57c57c57c58 3fc956b9fde90322 3fcae7f7a40c89ed 3fcc79354a3010b8 3fce0a72f0539783 3fcf9bb096771e4d 3fd096771e4d528c 3fd15f15f15f15f2 3fd227b4c470d956 3fd2f05397829cbc 3fd3b8f26a946022 3fd481913da62386 3fd54a3010b7e6ec 3fd612cee3c9aa52 3fd6db6db6db6db6 3fd7a40c89ed311c 3fd86cab5cfef482 3fd9354a3010b7e6 3fd9fde903227b4c 3fdac687d6343eb2 3fdb8f26a9460216 3fdc57c57c57c57c 3fdd20644f6988e2 3fdde903227b4c46 3fdeb1a1f58d0fac 3fdf7a40c89ed312 3fe0216fcdd84b3b 3fe085bf37612cee 3fe0ea0ea0ea0ea1 3fe14e5e0a72f053 3fe1b2ad73fbd206 3fe216fcdd84b3b9 3fe27b4c470d956b 3fe2df9bb096771e 3fe343eb1a1f58d1 3fe3a83a83a83a83 3fe40c89ed311c36 3fe470d956b9fde9 3fe4d528c042df9b 3fe5397829cbc14e 3fe59dc79354a301 3fe60216fcdd84b3 3fe6666666666666
case float32/0.1:0.7/n50
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 50
arg endpoint bool 1
arg dtype str float32
out float32 50 : 3dcccccd 3de5e0a7 3dfef482 3e0c042e 3e188e1b 3e251808 3e31a1f6 3e3e2be3 3e4ab5d0 3e573fbd 3e63c9aa 3e705398 3e7cdd85 3e84b3b9 3e8af8b0 3e913da6 3e97829d 3e9dc793 3ea40c8a 3eaa5181 3eb09677 3eb6db6e 3ebd2064 3ec3655b 3ec9aa52 3ecfef48 3ed6343f 3edc7935 3ee2be2c 3ee90322 3eef4819 3ef58d10 3efbd206 3f010b7e 3f042dfa 3f075075 3f0a72f0 3f0d956c 3f10b7e7 3f13da62 3f16fcde 3f1a1f59 3f1d41d4 3f20644f 3f2386cb 3f26a946 3f29cbc1 3f2cee3d 3f3010b8 3f333333
case float64/0.1:0.7/n50-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 50
arg endpoint bool 0
out float64 50 : 3fb999999999999a 3fbcac083126e979 3fbfbe76c8b43958 3fc16872b020c49c 3fc2f1a9fbe76c8c 3fc47ae147ae147b 3fc604189374bc6b 3fc78d4fdf3b645a 3fc916872b020c4a 3fca9fbe76c8b43a 3fcc28f5c28f5c29 3fcdb22d0e560419 3fcf3b645a1cac09 3fd0624dd2f1a9fc 3fd126e978d4fdf4 3fd1eb851eb851ec 3fd2b020c49ba5e4 3fd374bc6a7ef9dc 3fd4395810624dd3 3fd4fdf3b645a1cb 3fd5c28f5c28f5c2 3fd6872b020c49ba 3fd74bc6a7ef9db2 3fd810624dd2f1aa 3fd8d4fdf3b645a2 3fd999999999999a 3fda5e353f7ced92 3fdb22d0e560418a 3fdbe76c8b439582 3fdcac083126e97a 3fdd70a3d70a3d70 3fde353f7ced9168 3fdef9db22d0e560 3fdfbe76c8b43958 3fe04189374bc6a8 3fe0a3d70a3d70a4 3fe10624dd2f1aa0 3fe16872b020c49c 3fe1cac083126e98 3fe22d0e56041894 3fe28f5c28f5c28f 3fe2f1a9fbe76c8b 3fe353f7ced91687 3fe3b645a1cac083 3fe4189374bc6a7f 3fe47ae147ae147b 3fe4dd2f1a9fbe77 3fe53f7ced916873 3fe5a1cac083126f 3fe604189374bc6a
case float32/0.1:0.7/n50-open
tol 0
arg start float 3fb999999999999a
arg stop float 3fe6666666666666
arg num int 50
arg endpoint bool 0
arg dtype str float32
out float32 50 : 3dcccccd 3de56042 3dfdf3b6 3e0b4396 3e178d50 3e23d70a 3e3020c5 3e3c6a7f 3e48b439 3e54fdf4 3e6147ae 3e6d9168 3e79db23 3e83126f 3e89374c 3e8f5c29 3e958106 3e9ba5e3 3ea1cac1 3ea7ef9e 3eae147b 3eb43958 3eba5e35 3ec08312 3ec6a7f0 3ecccccd 3ed2f1aa 3ed91687 3edf3b64 3ee56042 3eeb851f 3ef1a9fc 3ef7ced9 3efdf3b6 3f020c4a 3f051eb8 3f083127 3f0b4396 3f0e5604 3f116873 3f147ae1 3f178d50 3f1a9fbe 3f1db22d 3f20c49c 3f23d70a 3f26e979 3f29fbe7 3f2d0e56 3f3020c5
case float64/0.001:1000.0/n0
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 0
arg endpoint bool 1
out float64 0 :
case float32/0.001:1000.0/n0
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 0
arg endpoint bool 1
arg dtype str float32
out float32 0 :
case float64/0.001:1000.0/n0-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 0
arg endpoint bool 0
out float64 0 :
case float32/0.001:1000.0/n0-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 0
arg endpoint bool 0
arg dtype str float32
out float32 0 :
case float64/0.001:1000.0/n1
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 1
arg endpoint bool 1
out float64 1 : 3f50624dd2f1a9fc
case float32/0.001:1000.0/n1
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 1
arg endpoint bool 1
arg dtype str float32
out float32 1 : 3a83126f
case float64/0.001:1000.0/n1-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 1
arg endpoint bool 0
out float64 1 : 3f50624dd2f1a9fc
case float32/0.001:1000.0/n1-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 1
arg endpoint bool 0
arg dtype str float32
out float32 1 : 3a83126f
case float64/0.001:1000.0/n2
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 2
arg endpoint bool 1
out float64 2 : 3f50624dd2f1a9fc 408f400000000000
case float32/0.001:1000.0/n2
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 2
arg endpoint bool 1
arg dtype str float32
out float32 2 : 3a83126f 447a0000
case float64/0.001:1000.0/n2-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 2
arg endpoint bool 0
out float64 2 : 3f50624dd2f1a9fc 407f40020c49ba5e
case float32/0.001:1000.0/n2-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 2
arg endpoint bool 0
arg dtype str float32
out float32 2 : 3a83126f 43fa0010
case float64/0.001:1000.0/n3
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 3
arg endpoint bool 1
out float64 3 : 3f50624dd2f1a9fc 407f40020c49ba5e 408f400000000000
case float32/0.001:1000.0/n3
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 3
arg endpoint bool 1
arg dtype str float32
out float32 3 : 3a83126f 43fa0010 447a0000
case float64/0.001:1000.0/n3-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 3
arg endpoint bool 0
out float64 3 : 3f50624dd2f1a9fc 4074d55810624dd3 4084d55604189375
case float32/0.001:1000.0/n3-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 3
arg endpoint bool 0
arg dtype str float32
out float32 3 : 3a83126f 43a6aac1 4426aab0
case float64/0.001:1000.0/n5
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 5
arg endpoint bool 1
out float64 5 : 3f50624dd2f1a9fc 406f400624dd2f1b 407f40020c49ba5e 4087700083126e98 408f400000000000
case float32/0.001:1000.0/n5
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 5
arg endpoint bool 1
arg dtype str float32
out float32 5 : 3a83126f 437a0031 43fa0010 443b8004 447a0000
case float64/0.001:1000.0/n5-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 5
arg endpoint bool 0
out float64 5 : 3f50624dd2f1a9fc 406900068db8bac7 407900027525460a 4082c000d1b71758 4089000068db8bac
case float32/0.001:1000.0/n5-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 5
arg endpoint bool 0
arg dtype str float32
out float32 5 : 3a83126f 43480034 43c80014 44160007 44480003
case float64/0.001:1000.0/n10
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 10
arg endpoint bool 1
out float64 10 : 3f50624dd2f1a9fc 405bc72b020c49bb 406bc722d0e56042 4074d55810624dd3 407bc71eb851eb85 40815c72b020c49c 4084d55604189375 40884e395810624e 408bc71cac083127 408f400000000000
case float32/0.001:1000.0/n10
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 10
arg endpoint bool 1
arg dtype str float32
out float32 10 : 3a83126f 42de3958 435e3917 43a6aac1 43de38f6 440ae396 4426aab0 444271cb 445e38e5 447a0000
case float64/0.001:1000.0/n10-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 10
arg endpoint bool 0
out float64 10 : 3f50624dd2f1a9fc 4059000ebedfa440 406900068db8bac7 4072c002de00d1b6 407900027525460a 407f40020c49ba5e 4082c000d1b71758 4085e0009d495182 4089000068db8bac 408c2000346dc5d6
case float32/0.001:1000.0/n10-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 10
arg endpoint bool 0
arg dtype str float32
out float32 10 : 3a83126f 42c80076 43480034 43960017 43c80014 43fa0010 44160007 442f0005 44480003 44610002
case float64/0.001:1000.0/n11
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 11
arg endpoint bool 1
out float64 11 : 3f50624dd2f1a9fc 4059000ebedfa440 406900068db8bac7 4072c002de00d1b6 407900027525460a 407f40020c49ba5e 4082c000d1b71758 4085e0009d495182 4089000068db8bac 408c2000346dc5d6 408f400000000000
case float32/0.001:1000.0/n11
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 11
arg endpoint bool 1
arg dtype str float32
out float32 11 : 3a83126f 42c80076 43480034 43960017 43c80014 43fa0010 44160007 442f0005 44480003 44610002 447a0000
case float64/0.001:1000.0/n11-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 11
arg endpoint bool 0
out float64 11 : 3f50624dd2f1a9fc 4056ba3d70a3d70b 4066ba353f7ced92 40710ba5e353f7cf 4076ba3126e978d5 407c68bc6a7ef9db 40810ba3d70a3d71 4083e2e978d4fdf4 4086ba2f1a9fbe77 40899174bc6a7efa 408c68ba5e353f7d
case float32/0.001:1000.0/n11-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 11
arg endpoint bool 0
arg dtype str float32
out float32 11 : 3a83126f 42b5d1ec 4335d1aa 43885d2f 43b5d189 43e345e3 44085d1f 441f174c 4435d179 444c8ba6 446345d3
case float64/0.001:1000.0/n50
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 50
arg endpoint bool 1
out float64 50 : 3f50624dd2f1a9fc 403468bd9616d211 4044689cd17b2c2d 404e9cdad7eaef52 4054688c6f2d593c 405982ab72653ace 405e9cca759d1c61 4061db74bc6a7efa 406468843e066fc3 4066f593bfa2608c 406982a3413e5155 406c0fb2c2da421f 406e9cc2447632e8 407094e8e30911d8 4071db70a3d70a3d 407321f864a502a1 407468802572fb06 4075af07e640f36b 4076f58fa70eebcf 40783c1767dce434 4079829f28aadc98 407ac926e978d4fd 407c0faeaa46cd62 407d56366b14c5c6 407e9cbe2be2be2b 407fe345ecb0b690 408094e6d6bf577a 4081382ab72653ac 4081db6e978d4fdf 40827eb277f44c11 408321f6585b4843 4083c53a38c24476 4084687e192940a8 40850bc1f9903cda 4085af05d9f7390d 40865249ba5e353f 4086f58d9ac53171 408798d17b2c2da4 40883c155b9329d6 4088df593bfa2608 4089829d1c61223a 408a25e0fcc81e6d 408ac924dd2f1a9f 408b6c68bd9616d1 408c0fac9dfd1304 408cb2f07e640f36 408d56345ecb0b68 408df9783f32079b 408e9cbc1f9903cd 408f400000000000
case float32/0.001:1000.0/n50
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 50
arg endpoint bool 1
arg dtype str float32
out float32 50 : 3a83126f 41a345ed 422344e7 4274e6d7 42a34463 42cc155c 42f4e654 430edba6 43234422 4337ac9e 434c151a 43607d96 4374e612 4384a747 438edb85 43990fc3 43a34401 43ad783f 43b7ac7d 43c1e0bb 43cc14f9 43d64937 43e07d75 43eab1b3 43f4e5f1 43ff1a2f 4404a737 4409c156 440edb75 4413f594 44190fb3 441e29d2 442343f1 44285e10 442d782f 4432924e 4437ac6d 443cc68c 4441e0ab 4446faca 444c14e9 44512f08 44564927 445b6346 44607d65 44659784 446ab1a3 446fcbc2 4474e5e1 447a0000
case float64/0.001:1000.0/n50-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 50
arg endpoint bool 0
out float64 50 : 3f50624dd2f1a9fc 4034004039abf339 4044001f75104d55 404e001ecd4aa10e 4054000f12c27a64 4059000ebedfa440 405e000e6afcce1d 406180070b8cfbfd 40640006e19b90eb 40668006b7aa25d9 406900068db8bac7 406b800663c74fb6 406e000639d5e4a4 4070400307f23cc9 40718002f2f98740 4072c002de00d1b7 40740002c9081c2e 40754002b40f66a5 407680029f16b11c 4077c0028a1dfb93 407900027525460a 407a4002602c9082 407b80024b33daf9 407cc002363b2570 407e000221426fe7 407f40020c49ba5e 40804000fba8826b 4080e000f12c27a6 40818000e6afcce2 40822000dc33721d 4082c000d1b71759 40836000c73abc94 40840000bcbe61d0 4084a000b242070c 40854000a7c5ac47 4085e0009d495183 4086800092ccf6be 4087200088509bfa 4087c0007dd44135 408860007357e671 4089000068db8bac 4089a0005e5f30e8 408a400053e2d624 408ae00049667b5f 408b80003eea209b 408c2000346dc5d6 408cc00029f16b12 408d60001f75104d 408e000014f8b589 408ea0000a7c5ac5
case float32/0.001:1000.0/n50-open
tol 0
arg start float 3f50624dd2f1a9fc
arg stop float 408f400000000000
arg num int 50
arg endpoint bool 0
arg dtype str float32
out float32 50 : 3a83126f 41a00202 422000fc 427000f6 42a00079 42c80076 42f00073 430c0038 43200037 43340036 43480034 435c0033 43700032 43820018 438c0018 43960017 43a00016 43aa0016 43b40015 43be0014 43c80014 43d20013 43dc0012 43e60012 43f00011 43fa0010 44020008 44070008 440c0007 44110007 44160007 441b0006 44200006 44250006 442a0005 442f0005 44340005 44390004 443e0004 44430004 44480003 444d0003 44520003 44570002 445c0002 44610002 44660001 446b0001 44700001 44750000
case float64/5.0:5.0/n0
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 0
arg endpoint bool 1
out float64 0 :
case float32/5.0:5.0/n0
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 0
arg endpoint bool 1
arg dtype str float32
out float32 0 :
case float64/5.0:5.0/n0-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 0
arg endpoint bool 0
out float64 0 :
case float32/5.0:5.0/n0-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 0
arg endpoint bool 0
arg dtype str float32
out float32 0 :
case float64/5.0:5.0/n1
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 1
arg endpoint bool 1
out float64 1 : 4014000000000000
case float32/5.0:5.0/n1
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 1
arg endpoint bool 1
arg dtype str float32
out float32 1 : 40a00000
case float64/5.0:5.0/n1-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 1
arg endpoint bool 0
out float64 1 : 4014000000000000
case float32/5.0:5.0/n1-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 1
arg endpoint bool 0
arg dtype str float32
out float32 1 : 40a00000
case float64/5.0:5.0/n2
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 2
arg endpoint bool 1
out float64 2 : 4014000000000000 4014000000000000
case float32/5.0:5.0/n2
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 2
arg endpoint bool 1
arg dtype str float32
out float32 2 : 40a00000 40a00000
case float64/5.0:5.0/n2-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 2
arg endpoint bool 0
out float64 2 : 4014000000000000 4014000000000000
case float32/5.0:5.0/n2-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 2
arg endpoint bool 0
arg dtype str float32
out float32 2 : 40a00000 40a00000
case float64/5.0:5.0/n3
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 3
arg endpoint bool 1
out float64 3 : 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n3
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 3
arg endpoint bool 1
arg dtype str float32
out float32 3 : 40a00000 40a00000 40a00000
case float64/5.0:5.0/n3-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 3
arg endpoint bool 0
out float64 3 : 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n3-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 3
arg endpoint bool 0
arg dtype str float32
out float32 3 : 40a00000 40a00000 40a00000
case float64/5.0:5.0/n5
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 5
arg endpoint bool 1
out float64 5 : 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n5
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 5
arg endpoint bool 1
arg dtype str float32
out float32 5 : 40a00000 40a00000 40a00000 40a00000 40a00000
case float64/5.0:5.0/n5-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 5
arg endpoint bool 0
out float64 5 : 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n5-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 5
arg endpoint bool 0
arg dtype str float32
out float32 5 : 40a00000 40a00000 40a00000 40a00000 40a00000
case float64/5.0:5.0/n10
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 10
arg endpoint bool 1
out float64 10 : 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n10
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 10
arg endpoint bool 1
arg dtype str float32
out float32 10 : 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000
case float64/5.0:5.0/n10-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 10
arg endpoint bool 0
out float64 10 : 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n10-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 10
arg endpoint bool 0
arg dtype str float32
out float32 10 : 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000
case float64/5.0:5.0/n11
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 11
arg endpoint bool 1
out float64 11 : 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n11
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 11
arg endpoint bool 1
arg dtype str float32
out float32 11 : 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000
case float64/5.0:5.0/n11-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 11
arg endpoint bool 0
out float64 11 : 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n11-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 11
arg endpoint bool 0
arg dtype str float32
out float32 11 : 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000
case float64/5.0:5.0/n50
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 50
arg endpoint bool 1
out float64 50 : 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n50
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 50
arg endpoint bool 1
arg dtype str float32
out float32 50 : 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000
case float64/5.0:5.0/n50-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 50
arg endpoint bool 0
out float64 50 : 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000 4014000000000000
case float32/5.0:5.0/n50-open
tol 0
arg start float 4014000000000000
arg stop float 4014000000000000
arg num int 50
arg endpoint bool 0
arg dtype str float32
out float32 50 : 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000 40a00000
case float64/0.0:0.3333333333333333/n0
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 0
arg endpoint bool 1
out float64 0 :
case float32/0.0:0.3333333333333333/n0
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 0
arg endpoint bool 1
arg dtype str float32
out float32 0 :
case float64/0.0:0.3333333333333333/n0-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 0
arg endpoint bool 0
out float64 0 :
case float32/0.0:0.3333333333333333/n0-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 0
arg endpoint bool 0
arg dtype str float32
out float32 0 :
case float64/0.0:0.3333333333333333/n1
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 1
arg endpoint bool 1
out float64 1 : 0000000000000000
case float32/0.0:0.3333333333333333/n1
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 1
arg endpoint bool 1
arg dtype str float32
out float32 1 : 00000000
case float64/0.0:0.3333333333333333/n1-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 1
arg endpoint bool 0
out float64 1 : 0000000000000000
case float32/0.0:0.3333333333333333/n1-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 1
arg endpoint bool 0
arg dtype str float32
out float32 1 : 00000000
case float64/0.0:0.3333333333333333/n2
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 2
arg endpoint bool 1
out float64 2 : 0000000000000000 3fd5555555555555
case float32/0.0:0.3333333333333333/n2
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 2
arg endpoint bool 1
arg dtype str float32
out float32 2 : 00000000 3eaaaaab
case float64/0.0:0.3333333333333333/n2-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 2
arg endpoint bool 0
out float64 2 : 0000000000000000 3fc5555555555555
case float32/0.0:0.3333333333333333/n2-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 2
arg endpoint bool 0
arg dtype str float32
out float32 2 : 00000000 3e2aaaab
case float64/0.0:0.3333333333333333/n3
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 3
arg endpoint bool 1
out float64 3 : 0000000000000000 3fc5555555555555 3fd5555555555555
case float32/0.0:0.3333333333333333/n3
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 3
arg endpoint bool 1
arg dtype str float32
out float32 3 : 00000000 3e2aaaab 3eaaaaab
case float64/0.0:0.3333333333333333/n3-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 3
arg endpoint bool 0
out float64 3 : 0000000000000000 3fbc71c71c71c71c 3fcc71c71c71c71c
case float32/0.0:0.3333333333333333/n3-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 3
arg endpoint bool 0
arg dtype str float32
out float32 3 : 00000000 3de38e39 3e638e39
case float64/0.0:0.3333333333333333/n5
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 5
arg endpoint bool 1
out float64 5 : 0000000000000000 3fb5555555555555 3fc5555555555555 3fd0000000000000 3fd5555555555555
case float32/0.0:0.3333333333333333/n5
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 5
arg endpoint bool 1
arg dtype str float32
out float32 5 : 00000000 3daaaaab 3e2aaaab 3e800000 3eaaaaab
case float64/0.0:0.3333333333333333/n5-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 5
arg endpoint bool 0
out float64 5 : 0000000000000000 3fb1111111111111 3fc1111111111111 3fc999999999999a 3fd1111111111111
case float32/0.0:0.3333333333333333/n5-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 5
arg endpoint bool 0
arg dtype str float32
out float32 5 : 00000000 3d888889 3e088889 3e4ccccd 3e888889
case float64/0.0:0.3333333333333333/n10
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 10
arg endpoint bool 1
out float64 10 : 0000000000000000 3fa2f684bda12f68 3fb2f684bda12f68 3fbc71c71c71c71c 3fc2f684bda12f68 3fc7b425ed097b42 3fcc71c71c71c71c 3fd097b425ed097b 3fd2f684bda12f68 3fd5555555555555
case float32/0.0:0.3333333333333333/n10
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 10
arg endpoint bool 1
arg dtype str float32
out float32 10 : 00000000 3d17b426 3d97b426 3de38e39 3e17b426 3e3da12f 3e638e39 3e84bda1 3e97b426 3eaaaaab
case float64/0.0:0.3333333333333333/n10-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 10
arg endpoint bool 0
out float64 10 : 0000000000000000 3fa1111111111111 3fb1111111111111 3fb999999999999a 3fc1111111111111 3fc5555555555555 3fc999999999999a 3fcdddddddddddde 3fd1111111111111 3fd3333333333333
case float32/0.0:0.3333333333333333/n10-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 10
arg endpoint bool 0
arg dtype str float32
out float32 10 : 00000000 3d088889 3d888889 3dcccccd 3e088889 3e2aaaab 3e4ccccd 3e6eeeef 3e888889 3e99999a
case float64/0.0:0.3333333333333333/n11
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 11
arg endpoint bool 1
out float64 11 : 0000000000000000 3fa1111111111111 3fb1111111111111 3fb999999999999a 3fc1111111111111 3fc5555555555555 3fc999999999999a 3fcdddddddddddde 3fd1111111111111 3fd3333333333333 3fd5555555555555
case float32/0.0:0.3333333333333333/n11
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 11
arg endpoint bool 1
arg dtype str float32
out float32 11 : 00000000 3d088889 3d888889 3dcccccd 3e088889 3e2aaaab 3e4ccccd 3e6eeeef 3e888889 3e99999a 3eaaaaab
case float64/0.0:0.3333333333333333/n11-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 11
arg endpoint bool 0
out float64 11 : 0000000000000000 3f9f07c1f07c1f07 3faf07c1f07c1f07 3fb745d1745d1745 3fbf07c1f07c1f07 3fc364d9364d9364 3fc745d1745d1745 3fcb26c9b26c9b26 3fcf07c1f07c1f07 3fd1745d1745d174 3fd364d9364d9364
case float32/0.0:0.3333333333333333/n11-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 11
arg endpoint bool 0
arg dtype str float32
out float32 11 : 00000000 3cf83e10 3d783e10 3dba2e8c 3df83e10 3e1b26ca 3e3a2e8c 3e59364e 3e783e10 3e8ba2e9 3e9b26ca
case float64/0.0:0.3333333333333333/n50
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 50
arg endpoint bool 1
out float64 50 : 0000000000000000 3f7bdd2b899406f7 3f8bdd2b899406f7 3f94e5e0a72f0539 3f9bdd2b899406f7 3fa16a3b35fc845a 3fa4e5e0a72f0539 3fa8618618618618 3fabdd2b899406f7 3faf58d0fac687d6 3fb16a3b35fc845a 3fb3280dee95c4ca 3fb4e5e0a72f0539 3fb6a3b35fc845a9 3fb8618618618618 3fba1f58d0fac688 3fbbdd2b899406f7 3fbd9afe422d4766 3fbf58d0fac687d6 3fc08b51d9afe423 3fc16a3b35fc845a 3fc2492492492492 3fc3280dee95c4ca 3fc406f74ae26502 3fc4e5e0a72f0539 3fc5c4ca037ba571 3fc6a3b35fc845a9 3fc7829cbc14e5e0 3fc8618618618618 3fc9406f74ae2650 3fca1f58d0fac688 3fcafe422d4766bf 3fcbdd2b899406f7 3fccbc14e5e0a72f 3fcd9afe422d4766 3fce79e79e79e79e 3fcf58d0fac687d6 3fd01bdd2b899407 3fd08b51d9afe423 3fd0fac687d6343f 3fd16a3b35fc845a 3fd1d9afe422d476 3fd2492492492492 3fd2b899406f74ae 3fd3280dee95c4ca 3fd397829cbc14e6 3fd406f74ae26502 3fd4766bf908b51d 3fd4e5e0a72f0539 3fd5555555555555
case float32/0.0:0.3333333333333333/n50
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 50
arg endpoint bool 1
arg dtype str float32
out float32 50 : 00000000 3bdee95c 3c5ee95c 3ca72f05 3cdee95c 3d0b51da 3d272f05 3d430c31 3d5ee95c 3d7ac688 3d8b51da 3d99406f 3da72f05 3db51d9b 3dc30c31 3dd0fac7 3ddee95c 3decd7f2 3dfac688 3e045a8f 3e0b51da 3e124925 3e19406f 3e2037ba 3e272f05 3e2e2650 3e351d9b 3e3c14e6 3e430c31 3e4a037c 3e50fac7 3e57f211 3e5ee95c 3e65e0a7 3e6cd7f2 3e73cf3d 3e7ac688 3e80dee9 3e845a8f 3e87d634 3e8b51da 3e8ecd7f 3e924925 3e95c4ca 3e99406f 3e9cbc15 3ea037ba 3ea3b360 3ea72f05 3eaaaaab
case float64/0.0:0.3333333333333333/n50-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 50
arg endpoint bool 0
out float64 50 : 0000000000000000 3f7b4e81b4e81b4e 3f8b4e81b4e81b4e 3f947ae147ae147a 3f9b4e81b4e81b4e 3fa1111111111111 3fa47ae147ae147a 3fa7e4b17e4b17e4 3fab4e81b4e81b4e 3faeb851eb851eb8 3fb1111111111111 3fb2c5f92c5f92c6 3fb47ae147ae147a 3fb62fc962fc962f 3fb7e4b17e4b17e4 3fb9999999999999 3fbb4e81b4e81b4e 3fbd0369d0369d03 3fbeb851eb851eb8 3fc0369d0369d036 3fc1111111111111 3fc1eb851eb851eb 3fc2c5f92c5f92c6 3fc3a06d3a06d3a0 3fc47ae147ae147a 3fc5555555555555 3fc62fc962fc962f 3fc70a3d70a3d70a 3fc7e4b17e4b17e4 3fc8bf258bf258bf 3fc9999999999999 3fca740da740da74 3fcb4e81b4e81b4e 3fcc28f5c28f5c28 3fcd0369d0369d03 3fcddddddddddddd 3fceb851eb851eb8 3fcf92c5f92c5f92 3fd0369d0369d036 3fd0a3d70a3d70a4 3fd1111111111111 3fd17e4b17e4b17e 3fd1eb851eb851eb 3fd258bf258bf258 3fd2c5f92c5f92c6 3fd3333333333333 3fd3a06d3a06d3a0 3fd40da740da740d 3fd47ae147ae147a 3fd4e81b4e81b4e8
case float32/0.0:0.3333333333333333/n50-open
tol 0
arg start float 0000000000000000
arg stop float 3fd5555555555555
arg num int 50
arg endpoint bool 0
arg dtype str float32
out float32 50 : 00000000 3bda740e 3c5a740e 3ca3d70a 3cda740e 3d088889 3d23d70a 3d3f258c 3d5a740e 3d75c28f 3d888889 3d962fc9 3da3d70a 3db17e4b 3dbf258c 3dcccccd 3dda740e 3de81b4f 3df5c28f 3e01b4e8 3e088889 3e0f5c29 3e162fc9 3e1d036a 3e23d70a 3e2aaaab 3e317e4b 3e3851ec 3e3f258c 3e45f92c 3e4ccccd 3e53a06d 3e5a740e 3e6147ae 3e681b4f 3e6eeeef 3e75c28f 3e7c9630 3e81b4e8 3e851eb8 3e888889 3e8bf259 3e8f5c29 3e92c5f9 3e962fc9 3e99999a 3e9d036a 3ea06d3a 3ea3d70a 3ea740da
case ints/0:10/n5
tol 0
arg start int 0
arg stop int 10
arg num int 5
out float64 5 : 0000000000000000 4004000000000000 4014000000000000 401e000000000000 4024000000000000
case int64/0:10/n5
tol 0
arg start int 0
arg stop int 10
arg num int 5
arg dtype str int64
out int64 5 : 0 2 5 7 10
case ints/0:10/n11
tol 0
arg start int 0
arg stop int 10
arg num int 11
out float64 11 : 0000000000000000 3ff0000000000000 4000000000000000 4008000000000000 4010000000000000 4014000000000000 4018000000000000 401c000000000000 4020000000000000 4022000000000000 4024000000000000
case int64/0:10/n11
tol 0
arg start int 0
arg stop int 10
arg num int 11
arg dtype str int64
out int64 11 : 0 1 2 3 4 5 6 7 8 9 10
case ints/-5:5/n4
tol 0
arg start int -5
arg stop int 5
arg num int 4
out float64 4 : c014000000000000 bffaaaaaaaaaaaaa 3ffaaaaaaaaaaaac 4014000000000000
case int64/-5:5/n4
tol 0
arg start int -5
arg stop int 5
arg num int 4
arg dtype str int64
out int64 4 : -5 -2 1 5
case ints/0:1/n3
tol 0
arg start int 0
arg stop int 1
arg num int 3
out float64 3 : 0000000000000000 3fe0000000000000 3ff0000000000000
case int64/0:1/n3
tol 0
arg start int 0
arg stop int 1
arg num int 3
arg dtype str int64
out int64 3 : 0 0 1
case ints/10:0/n7
tol 0
arg start int 10
arg stop int 0
arg num int 7
out float64 7 : 4024000000000000 4020aaaaaaaaaaab 401aaaaaaaaaaaaa 4014000000000000 400aaaaaaaaaaaaa 3ffaaaaaaaaaaaa8 0000000000000000
case int64/10:0/n7
tol 0
arg start int 10
arg stop int 0
arg num int 7
arg dtype str int64
out int64 7 : 10 8 6 5 3 1 0
"""
