## NumPy's values for `matrix_norm`: written by tools/reference.py, do not edit.
## The text is read by tools/referee.nim; the page The referee explains the format.
const matrixNormCases* = """
nimarray-reference 1
numpy 2.5.5
function matrix_norm
case float32/3x4/fro
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord str fro
arg keepdims bool 0
out float32 - : 40961db3
case float32/3x4/fro-keepdims
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord str fro
arg keepdims bool 1
out float32 1,1 : 40961db3
case float32/3x4/1
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord int 1
arg keepdims bool 0
out float32 - : 409ceaea
case float32/3x4/1-keepdims
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord int 1
arg keepdims bool 1
out float32 1,1 : 409ceaea
case float32/3x4/-1
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord int -1
arg keepdims bool 0
out float32 - : 4036d9a8
case float32/3x4/-1-keepdims
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord int -1
arg keepdims bool 1
out float32 1,1 : 4036d9a8
case float32/3x4/inf
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord float 7ff0000000000000
arg keepdims bool 0
out float32 - : 40d144b6
case float32/3x4/inf-keepdims
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord float 7ff0000000000000
arg keepdims bool 1
out float32 1,1 : 40d144b6
case float32/3x4/-inf
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord float fff0000000000000
arg keepdims bool 0
out float32 - : 406e0d8a
case float32/3x4/-inf-keepdims
tol 0
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord float fff0000000000000
arg keepdims bool 1
out float32 1,1 : 406e0d8a
case float32/3x4/2
tol 16
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord int 2
arg keepdims bool 0
out float32 - : 4081ffb8
case float32/3x4/2-keepdims
tol 16
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord int 2
arg keepdims bool 1
out float32 1,1 : 4081ffb8
case float32/3x4/-2
tol 16
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord int -2
arg keepdims bool 0
out float32 - : 3f872dab
case float32/3x4/-2-keepdims
tol 16
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord int -2
arg keepdims bool 1
out float32 1,1 : 3f872dab
case float32/3x4/nuc
tol 16
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord str nuc
arg keepdims bool 0
out float32 - : 40e6d2d3
case float32/3x4/nuc-keepdims
tol 16
in x float32 3,4 : be77a606 befaf430 3fbc478a bfc221bc bf7315b6 bed98768 bfb2a4a3 bfe98196 bfd9b3dd bff8946a bfaac237 bfc80858
arg ord str nuc
arg keepdims bool 1
out float32 1,1 : 40e6d2d3
case float32/4x3/fro
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord str fro
arg keepdims bool 0
out float32 - : 408563da
case float32/4x3/fro-keepdims
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord str fro
arg keepdims bool 1
out float32 1,1 : 408563da
case float32/4x3/1
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord int 1
arg keepdims bool 0
out float32 - : 409df38c
case float32/4x3/1-keepdims
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord int 1
arg keepdims bool 1
out float32 1,1 : 409df38c
case float32/4x3/-1
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord int -1
arg keepdims bool 0
out float32 - : 406025d2
case float32/4x3/-1-keepdims
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord int -1
arg keepdims bool 1
out float32 1,1 : 406025d2
case float32/4x3/inf
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord float 7ff0000000000000
arg keepdims bool 0
out float32 - : 409e458c
case float32/4x3/inf-keepdims
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord float 7ff0000000000000
arg keepdims bool 1
out float32 1,1 : 409e458c
case float32/4x3/-inf
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord float fff0000000000000
arg keepdims bool 0
out float32 - : 3fc8f94a
case float32/4x3/-inf-keepdims
tol 0
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord float fff0000000000000
arg keepdims bool 1
out float32 1,1 : 3fc8f94a
case float32/4x3/2
tol 16
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord int 2
arg keepdims bool 0
out float32 - : 405aeb45
case float32/4x3/2-keepdims
tol 16
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord int 2
arg keepdims bool 1
out float32 1,1 : 405aeb45
case float32/4x3/-2
tol 16
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord int -2
arg keepdims bool 0
out float32 - : 3f98dd4a
case float32/4x3/-2-keepdims
tol 16
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord int -2
arg keepdims bool 1
out float32 1,1 : 3f98dd4a
case float32/4x3/nuc
tol 16
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord str nuc
arg keepdims bool 0
out float32 - : 40d5a35a
case float32/4x3/nuc-keepdims
tol 16
in x float32 4,3 : bff33674 3f8e12e7 3ff7ccd2 be805ff2 beefd5df 3f59d7ad bfa32d92 3fb66d76 bf02d027 3d9cfa23 3ff7585a 3eb2a3dc
arg ord str nuc
arg keepdims bool 1
out float32 1,1 : 40d5a35a
case float32/2x3x4/fro
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord str fro
arg keepdims bool 0
out float32 2 : 408de548 408f916f
case float32/2x3x4/fro-keepdims
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord str fro
arg keepdims bool 1
out float32 2,1,1 : 408de548 408f916f
case float32/2x3x4/1
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord int 1
arg keepdims bool 0
out float32 2 : 4096d4c4 4083ad79
case float32/2x3x4/1-keepdims
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord int 1
arg keepdims bool 1
out float32 2,1,1 : 4096d4c4 4083ad79
case float32/2x3x4/-1
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord int -1
arg keepdims bool 0
out float32 2 : 401de64c 404c9d00
case float32/2x3x4/-1-keepdims
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord int -1
arg keepdims bool 1
out float32 2,1,1 : 401de64c 404c9d00
case float32/2x3x4/inf
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord float 7ff0000000000000
arg keepdims bool 0
out float32 2 : 40b39e72 40acef72
case float32/2x3x4/inf-keepdims
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord float 7ff0000000000000
arg keepdims bool 1
out float32 2,1,1 : 40b39e72 40acef72
case float32/2x3x4/-inf
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord float fff0000000000000
arg keepdims bool 0
out float32 2 : 402c646c 4089c9c1
case float32/2x3x4/-inf-keepdims
tol 0
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord float fff0000000000000
arg keepdims bool 1
out float32 2,1,1 : 402c646c 4089c9c1
case float32/2x3x4/2
tol 16
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord int 2
arg keepdims bool 0
out float32 2 : 4086771b 40718c81
case float32/2x3x4/2-keepdims
tol 16
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord int 2
arg keepdims bool 1
out float32 2,1,1 : 4086771b 40718c81
case float32/2x3x4/-2
tol 16
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord int -2
arg keepdims bool 0
out float32 2 : 3f47d0fa 3fa98e87
case float32/2x3x4/-2-keepdims
tol 16
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord int -2
arg keepdims bool 1
out float32 2,1,1 : 3f47d0fa 3fa98e87
case float32/2x3x4/nuc
tol 16
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord str nuc
arg keepdims bool 0
out float32 2 : 40c540a3 40e430c5
case float32/2x3x4/nuc-keepdims
tol 16
in x float32 2,3,4 : bfa4b1e1 bfd7064f 3fd75d5a bf5cb9db 3f33ff13 3e5eee87 bfd18f1b be0ae314 3fef2ef8 3f61a1dd bfb2669a 3fbc1349 3f384637 3fb373b0 3fd648b6 3fcdde44 bf8ccf3f 3f8bcbb8 bf2976d1 3fb9d0a4 3fb047a7 bfcf767c bfb9c97e bf529968
arg ord str nuc
arg keepdims bool 1
out float32 2,1,1 : 40c540a3 40e430c5
case float32/1x1/fro
tol 0
in x float32 1,1 : 3f8d052c
arg ord str fro
arg keepdims bool 0
out float32 - : 3f8d052c
case float32/1x1/fro-keepdims
tol 0
in x float32 1,1 : 3f8d052c
arg ord str fro
arg keepdims bool 1
out float32 1,1 : 3f8d052c
case float32/1x1/1
tol 0
in x float32 1,1 : 3f8d052c
arg ord int 1
arg keepdims bool 0
out float32 - : 3f8d052c
case float32/1x1/1-keepdims
tol 0
in x float32 1,1 : 3f8d052c
arg ord int 1
arg keepdims bool 1
out float32 1,1 : 3f8d052c
case float32/1x1/-1
tol 0
in x float32 1,1 : 3f8d052c
arg ord int -1
arg keepdims bool 0
out float32 - : 3f8d052c
case float32/1x1/-1-keepdims
tol 0
in x float32 1,1 : 3f8d052c
arg ord int -1
arg keepdims bool 1
out float32 1,1 : 3f8d052c
case float32/1x1/inf
tol 0
in x float32 1,1 : 3f8d052c
arg ord float 7ff0000000000000
arg keepdims bool 0
out float32 - : 3f8d052c
case float32/1x1/inf-keepdims
tol 0
in x float32 1,1 : 3f8d052c
arg ord float 7ff0000000000000
arg keepdims bool 1
out float32 1,1 : 3f8d052c
case float32/1x1/-inf
tol 0
in x float32 1,1 : 3f8d052c
arg ord float fff0000000000000
arg keepdims bool 0
out float32 - : 3f8d052c
case float32/1x1/-inf-keepdims
tol 0
in x float32 1,1 : 3f8d052c
arg ord float fff0000000000000
arg keepdims bool 1
out float32 1,1 : 3f8d052c
case float32/1x1/2
tol 16
in x float32 1,1 : 3f8d052c
arg ord int 2
arg keepdims bool 0
out float32 - : 3f8d052c
case float32/1x1/2-keepdims
tol 16
in x float32 1,1 : 3f8d052c
arg ord int 2
arg keepdims bool 1
out float32 1,1 : 3f8d052c
case float32/1x1/-2
tol 16
in x float32 1,1 : 3f8d052c
arg ord int -2
arg keepdims bool 0
out float32 - : 3f8d052c
case float32/1x1/-2-keepdims
tol 16
in x float32 1,1 : 3f8d052c
arg ord int -2
arg keepdims bool 1
out float32 1,1 : 3f8d052c
case float32/1x1/nuc
tol 16
in x float32 1,1 : 3f8d052c
arg ord str nuc
arg keepdims bool 0
out float32 - : 3f8d052c
case float32/1x1/nuc-keepdims
tol 16
in x float32 1,1 : 3f8d052c
arg ord str nuc
arg keepdims bool 1
out float32 1,1 : 3f8d052c
case float64/3x4/fro
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord str fro
arg keepdims bool 0
out float64 - : 4013eabefc5a249b
case float64/3x4/fro-keepdims
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 4013eabefc5a249b
case float64/3x4/1
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord int 1
arg keepdims bool 0
out float64 - : 401134c2eeeeaeb5
case float64/3x4/1-keepdims
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 401134c2eeeeaeb5
case float64/3x4/-1
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord int -1
arg keepdims bool 0
out float64 - : 400ce0765e70a991
case float64/3x4/-1-keepdims
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 400ce0765e70a991
case float64/3x4/inf
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 40165c25b93a7b72
case float64/3x4/inf-keepdims
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 40165c25b93a7b72
case float64/3x4/-inf
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 401397df1d56a230
case float64/3x4/-inf-keepdims
tol 0
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 401397df1d56a230
case float64/3x4/2
tol 16
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord int 2
arg keepdims bool 0
out float64 - : 400c74f5e7422e58
case float64/3x4/2-keepdims
tol 16
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 400c74f5e7422e58
case float64/3x4/-2
tol 16
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord int -2
arg keepdims bool 0
out float64 - : 4000bd62d12cb8ae
case float64/3x4/-2-keepdims
tol 16
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 4000bd62d12cb8ae
case float64/3x4/nuc
tol 16
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord str nuc
arg keepdims bool 0
out float64 - : 4020defb66969ff4
case float64/3x4/nuc-keepdims
tol 16
in x float64 3,4 : bffec7aadf10f29e 3fe96a0dd6cc4908 bff63975e91b7046 bff73d052986bf54 bffd3ef9a6d51ee0 3ffab9a98b7e829a 3ff2bd82a4b65764 bfcd4ab4f2847ef0 3fe198ce6ba952ac bff81db02922d2b6 3ff9abee90e86dcc bffeda90f50a03f0
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 4020defb66969ff4
case float64/4x3/fro
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord str fro
arg keepdims bool 0
out float64 - : 4011aa5b22db7af0
case float64/4x3/fro-keepdims
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 4011aa5b22db7af0
case float64/4x3/1
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord int 1
arg keepdims bool 0
out float64 - : 4012c59b0ec8423c
case float64/4x3/1-keepdims
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 4012c59b0ec8423c
case float64/4x3/-1
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord int -1
arg keepdims bool 0
out float64 - : 4006e875de7874ca
case float64/4x3/-1-keepdims
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 4006e875de7874ca
case float64/4x3/inf
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 4011be6cee439f92
case float64/4x3/inf-keepdims
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 4011be6cee439f92
case float64/4x3/-inf
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 40014dffa77ef725
case float64/4x3/-inf-keepdims
tol 0
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 40014dffa77ef725
case float64/4x3/2
tol 16
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord int 2
arg keepdims bool 0
out float64 - : 400b40abec2012f2
case float64/4x3/2-keepdims
tol 16
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 400b40abec2012f2
case float64/4x3/-2
tol 16
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord int -2
arg keepdims bool 0
out float64 - : 3ffeb5a061ae622b
case float64/4x3/-2-keepdims
tol 16
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 3ffeb5a061ae622b
case float64/4x3/nuc
tol 16
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord str nuc
arg keepdims bool 0
out float64 - : 401d843739cb43ca
case float64/4x3/nuc-keepdims
tol 16
in x float64 4,3 : 3fffbe0bf902c6ca 3fc3190704388f80 3fcc5e3658b4dea0 3ffd82dc48403bbc bffcd32e937f82f4 bfe94751ba9d7f30 bfe6ee7b46fc7864 3fe6b589849c9c80 bffcfe115b93530a 3fc2f232b2fe51b0 bfff9a4e3fa5e8f6 3fa46d571f0763c0
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 401d843739cb43ca
case float64/2x3x4/fro
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord str fro
arg keepdims bool 0
out float64 2 : 401152d2e24c2950 4010bab18a03d58f
case float64/2x3x4/fro-keepdims
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord str fro
arg keepdims bool 1
out float64 2,1,1 : 401152d2e24c2950 4010bab18a03d58f
case float64/2x3x4/1
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord int 1
arg keepdims bool 0
out float64 2 : 400e16dcb9e8445f 400facfb133a2938
case float64/2x3x4/1-keepdims
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord int 1
arg keepdims bool 1
out float64 2,1,1 : 400e16dcb9e8445f 400facfb133a2938
case float64/2x3x4/-1
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord int -1
arg keepdims bool 0
out float64 2 : 400618883aa29e4d 3ff84c75b940ef5a
case float64/2x3x4/-1-keepdims
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord int -1
arg keepdims bool 1
out float64 2,1,1 : 400618883aa29e4d 3ff84c75b940ef5a
case float64/2x3x4/inf
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 2 : 401837ab34cc3728 40188aa1bcfacccc
case float64/2x3x4/inf-keepdims
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 2,1,1 : 401837ab34cc3728 40188aa1bcfacccc
case float64/2x3x4/-inf
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord float fff0000000000000
arg keepdims bool 0
out float64 2 : 400950b2283c06e6 40065574c26a1ec2
case float64/2x3x4/-inf-keepdims
tol 0
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord float fff0000000000000
arg keepdims bool 1
out float64 2,1,1 : 400950b2283c06e6 40065574c26a1ec2
case float64/2x3x4/2
tol 16
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord int 2
arg keepdims bool 0
out float64 2 : 4009a6956c088f90 400a950bcf6df2d7
case float64/2x3x4/2-keepdims
tol 16
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord int 2
arg keepdims bool 1
out float64 2,1,1 : 4009a6956c088f90 400a950bcf6df2d7
case float64/2x3x4/-2
tol 16
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord int -2
arg keepdims bool 0
out float64 2 : 3ff067e31084cbf0 3ff45d85d9d84034
case float64/2x3x4/-2-keepdims
tol 16
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord int -2
arg keepdims bool 1
out float64 2,1,1 : 3ff067e31084cbf0 3ff45d85d9d84034
case float64/2x3x4/nuc
tol 16
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord str nuc
arg keepdims bool 0
out float64 2 : 401bd376ab4afc6e 401b2c91f6ea83d0
case float64/2x3x4/nuc-keepdims
tol 16
in x float64 2,3,4 : 3fbfd9aa2f1ff260 bfee0ad5ec3a053c bff14e97631cc220 bff04fc7544c49e8 bff2ae3405544ada bff2560382d63cbc bffbfc8d304f3d70 3fffdde81ab71798 bff78541ccfef29a 3ffad24afadd4964 3fec2ac1b2f5bc90 3fdcbccaaaef8158 bff65241fd983f48 3fea06636c2b99bc 3fec9fd09eb19918 bfedd4e1f568e6e8 bfebd4e47c7353f8 3ff0fcac698be854 bfa39727a29b20c0 3fea4e233ff3a45c bffb1d41eaa2692c bfffea5c9c7a3b50 bfe2bfa859a69390 3ffdc3143ffb44ea
arg ord str nuc
arg keepdims bool 1
out float64 2,1,1 : 401bd376ab4afc6e 401b2c91f6ea83d0
case float64/1x1/fro
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord str fro
arg keepdims bool 0
out float64 - : 3fd647ccb0b3fef8
case float64/1x1/fro-keepdims
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 3fd647ccb0b3fef8
case float64/1x1/1
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord int 1
arg keepdims bool 0
out float64 - : 3fd647ccb0b3fef8
case float64/1x1/1-keepdims
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 3fd647ccb0b3fef8
case float64/1x1/-1
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord int -1
arg keepdims bool 0
out float64 - : 3fd647ccb0b3fef8
case float64/1x1/-1-keepdims
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 3fd647ccb0b3fef8
case float64/1x1/inf
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 3fd647ccb0b3fef8
case float64/1x1/inf-keepdims
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 3fd647ccb0b3fef8
case float64/1x1/-inf
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 3fd647ccb0b3fef8
case float64/1x1/-inf-keepdims
tol 0
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 3fd647ccb0b3fef8
case float64/1x1/2
tol 16
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord int 2
arg keepdims bool 0
out float64 - : 3fd647ccb0b3fef8
case float64/1x1/2-keepdims
tol 16
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 3fd647ccb0b3fef8
case float64/1x1/-2
tol 16
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord int -2
arg keepdims bool 0
out float64 - : 3fd647ccb0b3fef8
case float64/1x1/-2-keepdims
tol 16
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 3fd647ccb0b3fef8
case float64/1x1/nuc
tol 16
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord str nuc
arg keepdims bool 0
out float64 - : 3fd647ccb0b3fef8
case float64/1x1/nuc-keepdims
tol 16
in x float64 1,1 : 3fd647ccb0b3fef8
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 3fd647ccb0b3fef8
case int8/3x4/fro
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord str fro
arg keepdims bool 0
out float64 - : 40700a54aa359d5b
case int8/3x4/fro-keepdims
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 40700a54aa359d5b
case int8/3x4/1
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord int 1
arg keepdims bool 0
out float64 - : 4071000000000000
case int8/3x4/1-keepdims
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 4071000000000000
case int8/3x4/-1
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord int -1
arg keepdims bool 0
out float64 - : 4054800000000000
case int8/3x4/-1-keepdims
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 4054800000000000
case int8/3x4/inf
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 4072f00000000000
case int8/3x4/inf-keepdims
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 4072f00000000000
case int8/3x4/-inf
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 4066c00000000000
case int8/3x4/-inf-keepdims
tol 0
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 4066c00000000000
case int8/3x4/2
tol 16
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord int 2
arg keepdims bool 0
out float64 - : 40671e8b4ed2a789
case int8/3x4/2-keepdims
tol 16
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 40671e8b4ed2a789
case int8/3x4/-2
tol 16
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord int -2
arg keepdims bool 0
out float64 - : 40413a71ce7dec0a
case int8/3x4/-2-keepdims
tol 16
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 40413a71ce7dec0a
case int8/3x4/nuc
tol 16
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord str nuc
arg keepdims bool 0
out float64 - : 40789f8e19aff8a8
case int8/3x4/nuc-keepdims
tol 16
in x int8 3,4 : 127 -128 23 -25 -80 -70 -89 -47 63 74 35 10
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 40789f8e19aff8a8
case int8/4x3/fro
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord str fro
arg keepdims bool 0
out float64 - : 40723d34637f065a
case int8/4x3/fro-keepdims
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 40723d34637f065a
case int8/4x3/1
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord int 1
arg keepdims bool 0
out float64 - : 4078300000000000
case int8/4x3/1-keepdims
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 4078300000000000
case int8/4x3/-1
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord int -1
arg keepdims bool 0
out float64 - : 406b200000000000
case int8/4x3/-1-keepdims
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 406b200000000000
case int8/4x3/inf
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 4070c00000000000
case int8/4x3/inf-keepdims
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 4070c00000000000
case int8/4x3/-inf
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 4065800000000000
case int8/4x3/-inf-keepdims
tol 0
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 4065800000000000
case int8/4x3/2
tol 16
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord int 2
arg keepdims bool 0
out float64 - : 406c95f13a4c7a98
case int8/4x3/2-keepdims
tol 16
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 406c95f13a4c7a98
case int8/4x3/-2
tol 16
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord int -2
arg keepdims bool 0
out float64 - : 40511e5e13a952f4
case int8/4x3/-2-keepdims
tol 16
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 40511e5e13a952f4
case int8/4x3/nuc
tol 16
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord str nuc
arg keepdims bool 0
out float64 - : 407d1047e9c1d75b
case int8/4x3/nuc-keepdims
tol 16
in x int8 4,3 : 127 -128 13 60 -70 -78 100 98 -70 100 -16 -56
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 407d1047e9c1d75b
case int8/2x3x4/fro
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord str fro
arg keepdims bool 0
out float64 2 : 406efb49f6f09f87 406888a5a85f804a
case int8/2x3x4/fro-keepdims
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord str fro
arg keepdims bool 1
out float64 2,1,1 : 406efb49f6f09f87 406888a5a85f804a
case int8/2x3x4/1
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord int 1
arg keepdims bool 0
out float64 2 : 406f400000000000 4068200000000000
case int8/2x3x4/1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord int 1
arg keepdims bool 1
out float64 2,1,1 : 406f400000000000 4068200000000000
case int8/2x3x4/-1
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord int -1
arg keepdims bool 0
out float64 2 : 4059800000000000 4056000000000000
case int8/2x3x4/-1-keepdims
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord int -1
arg keepdims bool 1
out float64 2,1,1 : 4059800000000000 4056000000000000
case int8/2x3x4/inf
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 2 : 4071200000000000 406c800000000000
case int8/2x3x4/inf-keepdims
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 2,1,1 : 4071200000000000 406c800000000000
case int8/2x3x4/-inf
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord float fff0000000000000
arg keepdims bool 0
out float64 2 : 4068a00000000000 4064000000000000
case int8/2x3x4/-inf-keepdims
tol 0
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord float fff0000000000000
arg keepdims bool 1
out float64 2,1,1 : 4068a00000000000 4064000000000000
case int8/2x3x4/2
tol 16
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord int 2
arg keepdims bool 0
out float64 2 : 40699a9ad0f71449 40652595129d8391
case int8/2x3x4/2-keepdims
tol 16
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord int 2
arg keepdims bool 1
out float64 2,1,1 : 40699a9ad0f71449 40652595129d8391
case int8/2x3x4/-2
tol 16
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord int -2
arg keepdims bool 0
out float64 2 : 40533e6a528354c0 4036265d7b52ea5b
case int8/2x3x4/-2-keepdims
tol 16
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord int -2
arg keepdims bool 1
out float64 2,1,1 : 40533e6a528354c0 4036265d7b52ea5b
case int8/2x3x4/nuc
tol 16
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord str nuc
arg keepdims bool 0
out float64 2 : 4078e35f1da96ea8 40720562d5a19254
case int8/2x3x4/nuc-keepdims
tol 16
in x int8 2,3,4 : 127 -128 5 14 -49 35 -91 -53 74 30 6 87 -15 60 59 26 -100 -61 -16 51 78 22 -13 -85
arg ord str nuc
arg keepdims bool 1
out float64 2,1,1 : 4078e35f1da96ea8 40720562d5a19254
case int8/1x1/fro
tol 0
in x int8 1,1 : 127
arg ord str fro
arg keepdims bool 0
out float64 - : 405fc00000000000
case int8/1x1/fro-keepdims
tol 0
in x int8 1,1 : 127
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 405fc00000000000
case int8/1x1/1
tol 0
in x int8 1,1 : 127
arg ord int 1
arg keepdims bool 0
out float64 - : 405fc00000000000
case int8/1x1/1-keepdims
tol 0
in x int8 1,1 : 127
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 405fc00000000000
case int8/1x1/-1
tol 0
in x int8 1,1 : 127
arg ord int -1
arg keepdims bool 0
out float64 - : 405fc00000000000
case int8/1x1/-1-keepdims
tol 0
in x int8 1,1 : 127
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 405fc00000000000
case int8/1x1/inf
tol 0
in x int8 1,1 : 127
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 405fc00000000000
case int8/1x1/inf-keepdims
tol 0
in x int8 1,1 : 127
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 405fc00000000000
case int8/1x1/-inf
tol 0
in x int8 1,1 : 127
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 405fc00000000000
case int8/1x1/-inf-keepdims
tol 0
in x int8 1,1 : 127
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 405fc00000000000
case int8/1x1/2
tol 16
in x int8 1,1 : 127
arg ord int 2
arg keepdims bool 0
out float64 - : 405fc00000000000
case int8/1x1/2-keepdims
tol 16
in x int8 1,1 : 127
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 405fc00000000000
case int8/1x1/-2
tol 16
in x int8 1,1 : 127
arg ord int -2
arg keepdims bool 0
out float64 - : 405fc00000000000
case int8/1x1/-2-keepdims
tol 16
in x int8 1,1 : 127
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 405fc00000000000
case int8/1x1/nuc
tol 16
in x int8 1,1 : 127
arg ord str nuc
arg keepdims bool 0
out float64 - : 405fc00000000000
case int8/1x1/nuc-keepdims
tol 16
in x int8 1,1 : 127
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 405fc00000000000
case uint8/3x4/fro
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord str fro
arg keepdims bool 0
out float64 - : 40714fdb0829dbd6
case uint8/3x4/fro-keepdims
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 40714fdb0829dbd6
case uint8/3x4/1
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord int 1
arg keepdims bool 0
out float64 - : 4072e00000000000
case uint8/3x4/1-keepdims
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 4072e00000000000
case uint8/3x4/-1
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord int -1
arg keepdims bool 0
out float64 - : 403f000000000000
case uint8/3x4/-1-keepdims
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 403f000000000000
case uint8/3x4/inf
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 4072d00000000000
case uint8/3x4/inf-keepdims
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 4072d00000000000
case uint8/3x4/-inf
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 4059c00000000000
case uint8/3x4/-inf-keepdims
tol 0
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 4059c00000000000
case uint8/3x4/2
tol 16
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord int 2
arg keepdims bool 0
out float64 - : 407067ac056041e2
case uint8/3x4/2-keepdims
tol 16
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 407067ac056041e2
case uint8/3x4/-2
tol 16
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord int -2
arg keepdims bool 0
out float64 - : 404105dddb81b78c
case uint8/3x4/-2-keepdims
tol 16
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 404105dddb81b78c
case uint8/3x4/nuc
tol 16
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord str nuc
arg keepdims bool 0
out float64 - : 4077a3112c64d130
case uint8/3x4/nuc-keepdims
tol 16
in x uint8 3,4 : 255 0 15 31 42 23 25 48 5 8 69 21
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 4077a3112c64d130
case uint8/4x3/fro
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord str fro
arg keepdims bool 0
out float64 - : 4073f22197675f82
case uint8/4x3/fro-keepdims
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 4073f22197675f82
case uint8/4x3/1
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord int 1
arg keepdims bool 0
out float64 - : 407cc00000000000
case uint8/4x3/1-keepdims
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 407cc00000000000
case uint8/4x3/-1
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord int -1
arg keepdims bool 0
out float64 - : 405e400000000000
case uint8/4x3/-1-keepdims
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 405e400000000000
case uint8/4x3/inf
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 4070800000000000
case uint8/4x3/inf-keepdims
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 4070800000000000
case uint8/4x3/-inf
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 4064e00000000000
case uint8/4x3/-inf-keepdims
tol 0
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 4064e00000000000
case uint8/4x3/2
tol 16
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord int 2
arg keepdims bool 0
out float64 - : 4072415166c9d7d3
case uint8/4x3/2-keepdims
tol 16
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 4072415166c9d7d3
case uint8/4x3/-2
tol 16
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord int -2
arg keepdims bool 0
out float64 - : 403452af64519ee3
case uint8/4x3/-2-keepdims
tol 16
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 403452af64519ee3
case uint8/4x3/nuc
tol 16
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord str nuc
arg keepdims bool 0
out float64 - : 407b75f92255a8e3
case uint8/4x3/nuc-keepdims
tol 16
in x uint8 4,3 : 255 0 9 67 36 94 99 31 38 39 54 74
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 407b75f92255a8e3
case uint8/2x3x4/fro
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord str fro
arg keepdims bool 0
out float64 2 : 4073b4dfb39423e2 4068c19daf4340d4
case uint8/2x3x4/fro-keepdims
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord str fro
arg keepdims bool 1
out float64 2,1,1 : 4073b4dfb39423e2 4068c19daf4340d4
case uint8/2x3x4/1
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord int 1
arg keepdims bool 0
out float64 2 : 4077600000000000 406ec00000000000
case uint8/2x3x4/1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord int 1
arg keepdims bool 1
out float64 2,1,1 : 4077600000000000 406ec00000000000
case uint8/2x3x4/-1
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord int -1
arg keepdims bool 0
out float64 2 : 405d400000000000 4055c00000000000
case uint8/2x3x4/-1-keepdims
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord int -1
arg keepdims bool 1
out float64 2,1,1 : 405d400000000000 4055c00000000000
case uint8/2x3x4/inf
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 2 : 4076f00000000000 406f000000000000
case uint8/2x3x4/inf-keepdims
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 2,1,1 : 4076f00000000000 406f000000000000
case uint8/2x3x4/-inf
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord float fff0000000000000
arg keepdims bool 0
out float64 2 : 4068400000000000 4064e00000000000
case uint8/2x3x4/-inf-keepdims
tol 0
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord float fff0000000000000
arg keepdims bool 1
out float64 2,1,1 : 4068400000000000 4064e00000000000
case uint8/2x3x4/2
tol 16
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord int 2
arg keepdims bool 0
out float64 2 : 407244e8c21b7a29 40679454fa916a08
case uint8/2x3x4/2-keepdims
tol 16
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord int 2
arg keepdims bool 1
out float64 2,1,1 : 407244e8c21b7a29 40679454fa916a08
case uint8/2x3x4/-2
tol 16
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord int -2
arg keepdims bool 0
out float64 2 : 4042d38125cde3bf 403cde367cec8b17
case uint8/2x3x4/-2-keepdims
tol 16
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord int -2
arg keepdims bool 1
out float64 2,1,1 : 4042d38125cde3bf 403cde367cec8b17
case uint8/2x3x4/nuc
tol 16
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord str nuc
arg keepdims bool 0
out float64 2 : 407ba0349b54ea1c 4070e7cd7c2bfa26
case uint8/2x3x4/nuc-keepdims
tol 16
in x uint8 2,3,4 : 255 0 48 64 30 99 59 26 89 18 20 67 82 11 17 57 89 37 49 12 75 39 46 88
arg ord str nuc
arg keepdims bool 1
out float64 2,1,1 : 407ba0349b54ea1c 4070e7cd7c2bfa26
case uint8/1x1/fro
tol 0
in x uint8 1,1 : 255
arg ord str fro
arg keepdims bool 0
out float64 - : 406fe00000000000
case uint8/1x1/fro-keepdims
tol 0
in x uint8 1,1 : 255
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 406fe00000000000
case uint8/1x1/1
tol 0
in x uint8 1,1 : 255
arg ord int 1
arg keepdims bool 0
out float64 - : 406fe00000000000
case uint8/1x1/1-keepdims
tol 0
in x uint8 1,1 : 255
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 406fe00000000000
case uint8/1x1/-1
tol 0
in x uint8 1,1 : 255
arg ord int -1
arg keepdims bool 0
out float64 - : 406fe00000000000
case uint8/1x1/-1-keepdims
tol 0
in x uint8 1,1 : 255
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 406fe00000000000
case uint8/1x1/inf
tol 0
in x uint8 1,1 : 255
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 406fe00000000000
case uint8/1x1/inf-keepdims
tol 0
in x uint8 1,1 : 255
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 406fe00000000000
case uint8/1x1/-inf
tol 0
in x uint8 1,1 : 255
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 406fe00000000000
case uint8/1x1/-inf-keepdims
tol 0
in x uint8 1,1 : 255
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 406fe00000000000
case uint8/1x1/2
tol 16
in x uint8 1,1 : 255
arg ord int 2
arg keepdims bool 0
out float64 - : 406fe00000000000
case uint8/1x1/2-keepdims
tol 16
in x uint8 1,1 : 255
arg ord int 2
arg keepdims bool 1
out float64 1,1 : 406fe00000000000
case uint8/1x1/-2
tol 16
in x uint8 1,1 : 255
arg ord int -2
arg keepdims bool 0
out float64 - : 406fe00000000000
case uint8/1x1/-2-keepdims
tol 16
in x uint8 1,1 : 255
arg ord int -2
arg keepdims bool 1
out float64 1,1 : 406fe00000000000
case uint8/1x1/nuc
tol 16
in x uint8 1,1 : 255
arg ord str nuc
arg keepdims bool 0
out float64 - : 406fe00000000000
case uint8/1x1/nuc-keepdims
tol 16
in x uint8 1,1 : 255
arg ord str nuc
arg keepdims bool 1
out float64 1,1 : 406fe00000000000
case bool/3x4/fro
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord str fro
arg keepdims bool 0
out float64 - : 4001e3779b97f4a8
case bool/3x4/fro-keepdims
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 4001e3779b97f4a8
case bool/3x4/1
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord int 1
arg keepdims bool 0
out float64 - : 4008000000000000
case bool/3x4/1-keepdims
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 4008000000000000
case bool/3x4/-1
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord int -1
arg keepdims bool 0
out float64 - : 0000000000000000
case bool/3x4/-1-keepdims
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 0000000000000000
case bool/3x4/inf
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 4000000000000000
case bool/3x4/inf-keepdims
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 4000000000000000
case bool/3x4/-inf
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 3ff0000000000000
case bool/3x4/-inf-keepdims
tol 0
in x bool 3,4 : 0 0 0 1 0 1 0 1 1 0 0 1
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 3ff0000000000000
case bool/4x3/fro
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord str fro
arg keepdims bool 0
out float64 - : 4003988e1409212e
case bool/4x3/fro-keepdims
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 4003988e1409212e
case bool/4x3/1
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord int 1
arg keepdims bool 0
out float64 - : 4008000000000000
case bool/4x3/1-keepdims
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 4008000000000000
case bool/4x3/-1
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord int -1
arg keepdims bool 0
out float64 - : 3ff0000000000000
case bool/4x3/-1-keepdims
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 3ff0000000000000
case bool/4x3/inf
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 4008000000000000
case bool/4x3/inf-keepdims
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 4008000000000000
case bool/4x3/-inf
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 3ff0000000000000
case bool/4x3/-inf-keepdims
tol 0
in x bool 4,3 : 1 1 1 0 1 0 1 0 0 1 0 0
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 3ff0000000000000
case bool/2x3x4/fro
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord str fro
arg keepdims bool 0
out float64 2 : 4000000000000000 4001e3779b97f4a8
case bool/2x3x4/fro-keepdims
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord str fro
arg keepdims bool 1
out float64 2,1,1 : 4000000000000000 4001e3779b97f4a8
case bool/2x3x4/1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord int 1
arg keepdims bool 0
out float64 2 : 4000000000000000 4000000000000000
case bool/2x3x4/1-keepdims
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord int 1
arg keepdims bool 1
out float64 2,1,1 : 4000000000000000 4000000000000000
case bool/2x3x4/-1
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord int -1
arg keepdims bool 0
out float64 2 : 0000000000000000 0000000000000000
case bool/2x3x4/-1-keepdims
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord int -1
arg keepdims bool 1
out float64 2,1,1 : 0000000000000000 0000000000000000
case bool/2x3x4/inf
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 2 : 4008000000000000 4008000000000000
case bool/2x3x4/inf-keepdims
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 2,1,1 : 4008000000000000 4008000000000000
case bool/2x3x4/-inf
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord float fff0000000000000
arg keepdims bool 0
out float64 2 : 0000000000000000 3ff0000000000000
case bool/2x3x4/-inf-keepdims
tol 0
in x bool 2,3,4 : 0 0 0 0 0 0 0 1 1 0 1 1 1 1 1 0 0 1 0 0 1 0 0 0
arg ord float fff0000000000000
arg keepdims bool 1
out float64 2,1,1 : 0000000000000000 3ff0000000000000
case bool/1x1/fro
tol 0
in x bool 1,1 : 1
arg ord str fro
arg keepdims bool 0
out float64 - : 3ff0000000000000
case bool/1x1/fro-keepdims
tol 0
in x bool 1,1 : 1
arg ord str fro
arg keepdims bool 1
out float64 1,1 : 3ff0000000000000
case bool/1x1/1
tol 0
in x bool 1,1 : 1
arg ord int 1
arg keepdims bool 0
out float64 - : 3ff0000000000000
case bool/1x1/1-keepdims
tol 0
in x bool 1,1 : 1
arg ord int 1
arg keepdims bool 1
out float64 1,1 : 3ff0000000000000
case bool/1x1/-1
tol 0
in x bool 1,1 : 1
arg ord int -1
arg keepdims bool 0
out float64 - : 3ff0000000000000
case bool/1x1/-1-keepdims
tol 0
in x bool 1,1 : 1
arg ord int -1
arg keepdims bool 1
out float64 1,1 : 3ff0000000000000
case bool/1x1/inf
tol 0
in x bool 1,1 : 1
arg ord float 7ff0000000000000
arg keepdims bool 0
out float64 - : 3ff0000000000000
case bool/1x1/inf-keepdims
tol 0
in x bool 1,1 : 1
arg ord float 7ff0000000000000
arg keepdims bool 1
out float64 1,1 : 3ff0000000000000
case bool/1x1/-inf
tol 0
in x bool 1,1 : 1
arg ord float fff0000000000000
arg keepdims bool 0
out float64 - : 3ff0000000000000
case bool/1x1/-inf-keepdims
tol 0
in x bool 1,1 : 1
arg ord float fff0000000000000
arg keepdims bool 1
out float64 1,1 : 3ff0000000000000
case float64/12x15-whole/fro
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str whole
arg ord str fro
out float64 - : 40307f69eebad404
case float64/12x15-whole/1
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str whole
arg ord int 1
out float64 - : 40310b9dad924cac
case float64/12x15-whole/inf
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str whole
arg ord float 7ff0000000000000
out float64 - : 4031522e79984a23
case float64/12x15-reversed/fro
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str reversed
arg ord str fro
out float64 - : 40307f69eebad404
case float64/12x15-reversed/1
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str reversed
arg ord int 1
out float64 - : 40310b9dad924cac
case float64/12x15-reversed/inf
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str reversed
arg ord float 7ff0000000000000
out float64 - : 4031522e79984a23
case float64/12x15-every-second/fro
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str every-second
arg ord str fro
out float64 - : 40279e3caaf18c01
case float64/12x15-every-second/1
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str every-second
arg ord int 1
out float64 - : 402101606a75c46b
case float64/12x15-every-second/inf
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str every-second
arg ord float 7ff0000000000000
out float64 - : 4031522e79984a23
case float64/12x15-transposed/fro
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str transposed
arg ord str fro
out float64 - : 40307f69eebad404
case float64/12x15-transposed/1
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str transposed
arg ord int 1
out float64 - : 4031522e79984a23
case float64/12x15-transposed/inf
tol 0
in x float64 12,15 : bfff0b99e3a94508 bfff8ebbf3d510a0 3fc2bf36da5246b0 3fb4284aa05d7540 bffce1572d988176 3fed96aa6cef1320 bffa633ad307ed76 3fff7468c37adca4 bff53c7a7df8d800 3fe24742d2afa5ec 3f7476c71db83200 3fef6b71783628d8 3fed505b4d69e030 3ff5af9a77136c74 3ffae7c2b9d18326 bff706cb23eaf98c bff0875914be83b6 bfd2fdab0a17fa28 bfef7c3e9e28c550 3ffeb019534e1fc6 bffea5f11b8317c0 3fc577b839a0ce70 3fdc51293eab6750 bfe30e1481017638 3ff0dc6a0d6ac3bc 3ff614880d4b48ae 3fd51826ec95cb20 bfefd9575f37eecc bffb541bc87f7966 bffa82c68847c404 3fed03b2169ca168 bff2fb9f2efd5d4e bffb294b329456e2 3fd76c53f78e8168 3fff836d929c9e7a 3ff6dcee2010fcce bffded6811569924 bfd8cbcfbc51ccb8 3fcb5547a49ddb30 3ff5878a9c423606 3fe6d62d5d5f3654 3fdb91964eff9258 3ffc1ee7365b7e1e bffad03ac3ca3f44 bfe1b6365520609c 3fc42b8470cacf40 bff70d9446ccda28 bff88bd50906ded2 bfffa25eeecb3b32 3fffd6b4a45908d8 3ff0e077dbcc9a9c bff1bdbe5048f3a6 3fe5f2bbdb024628 3fda34015e36f1d0 bfc6ac5a65949220 bfeb342d2c2c4778 bfddb507e3c4df08 3fed1819ac111fbc 3fe7ea50553c0eb8 bff2eb3ce0e6c11c 3fe72d4c0f1276fc bfeb6a7cef4c4e58 3ff303aac13511ea bfe2df2ba718a370 bff8c1a5b83fe05e 3ff3ebcf9d3cb7d0 bffbd50cd04a3928 3fe241daad3b96b4 3fb0afb669d6ce40 bffa163d151f79bc 3fca639d9da3f390 3ff2e2c2127a016a 3ff6c7c3b53974ea bffc0b9f55bbba5c bffea4e8e5f8d200 3fd26f984ac151b8 bffaf42eca9dd5e0 3fd9b5ee6c0108e0 bfd35a72b47717c8 3ffb820685aac762 3fb477e39376e7a0 bfffadf3144debb4 3ff77f06f5298cbc 3ffabf1d7d27fe40 3fa8f021f33fcf00 3fe9cad6b3dd298c 3ff1e80e30510a3c 3ffb776909057620 3ffbc10444e5148c bff60c7ba029d096 3ff50b4317296b5e 3ff0a10c5925ad76 bff8f51471da6f58 bfcd5f3f958a8130 bff0ba3dab6af69c bfe2423adbf1481c bfc5a2b8ebcb44d0 bff83867729816ce bff563d6cb669f64 bffc14e97d9eb2ba bfeb4e4c819e3a70 3fe5f86510770b8c bff4bec6befb7e48 3fe232328fdc10c4 3ff2941057b1ab38 bff682cb6c78f0c0 bff640a161bf1658 bfecb4ed678cf4f4 bfeec564beffbcb0 3fd0755eba3797e8 3ff6ad93a165e132 bff45c1b403f1cda 3f96f4f2f09a6180 3ffddf4c6cb4f40e 3fda0927e15ae2c0 3fff2e86ff361dd0 bffa918a01d96266 3feed0a1fb3fb580 3fe8e1145b528334 3ffd9badf81c7cb2 3ff0395d7dd8064a bfe1aa3868f1497c 3fe45ef975dd3b78 bfec88f2f91cbe4c 3fff35b0acbaead2 bff9b70e6ab13808 3ff31ac601f86e30 3ff6bd131890c00e 3ff9bd5290dd787a bffe765e6534e6f2 bff13dfa1c9246b6 3feb259ee8968ff4 bfee6e683c9d7784 bf964e7041611600 bfe5de83c2dbaf4c bfef4ea5801062fc bffef12be8f4ead2 bfd84bdd7b2c06e8 3fbeda60dc0832c0 3fe89f9181252058 bffd43def9a23882 3fc5b2a82e9804b0 bff70c61a6de8152 3fd1d0e9f749e908 3fe63fde0eab7820 bff7461050bcc9fc bfe14c36b16c7130 3fe7a99d298ccb44 3ffb7cba8592dea2 bfef76c420788170 3ff3a739fcfb872c 3fcb24fb4ecab000 3ffddc8e7304b654 bfff636dd80e9e5e 3fc7a554189a0cc0 3ff4a7f32082586a 3fedc5ba709d5318 3ff48711b0ac7e48 bfe449a8e8f77de8 3fd4be3fbd7cbca8 3ff82e432931542a bffa2f9dfd5db36a 3ffd2dd571e50f32 3fc37d27245ca110 3ffe341efff3bafe 3fb586b1740a3960 bff72ce3ec8774e8 3fda058c9f0bf2f0 bfec208235c30180 3ffe38e299044146 bff29243c0b88aee bfed0fe3a4c3c894 3ff91851ab06594c bff6357bed05ed66 bff068c4364d169e bfe0e6c0b3544e40 3fcb53ed65c86cf0 bffb9c44edc579f4 3ffbf79b7714ba94 3ffe4fae06704106
arg view str transposed
arg ord float 7ff0000000000000
out float64 - : 40310b9dad924cac
case float64/nan/fro
tol 0
in x float64 2,2 : 3ff0000000000000 7ff8000000000000 4000000000000000 4008000000000000
arg ord str fro
out float64 - : 7ff8000000000000
case float64/0x3/fro
tol 0
in x float64 0,3 :
arg ord str fro
out float64 - : 0000000000000000
case float64/3x0/fro
tol 0
in x float64 3,0 :
arg ord str fro
out float64 - : 0000000000000000
case float64/2x0x0/fro
tol 0
in x float64 2,0,0 :
arg ord str fro
out float64 2 : 0000000000000000 0000000000000000
case float64/nan/1
tol 0
in x float64 2,2 : 3ff0000000000000 7ff8000000000000 4000000000000000 4008000000000000
arg ord int 1
out float64 - : 7ff8000000000000
case float64/0x3/1
tol 0
in x float64 0,3 :
arg ord int 1
out float64 - : 0000000000000000
case float64/3x0/1
tol 0
in x float64 3,0 :
arg ord int 1
out float64 - : 0000000000000000
case float64/2x0x0/1
tol 0
in x float64 2,0,0 :
arg ord int 1
out float64 2 : 0000000000000000 0000000000000000
case float64/nan/-1
tol 0
in x float64 2,2 : 3ff0000000000000 7ff8000000000000 4000000000000000 4008000000000000
arg ord int -1
out float64 - : 7ff8000000000000
case float64/nan/inf
tol 0
in x float64 2,2 : 3ff0000000000000 7ff8000000000000 4000000000000000 4008000000000000
arg ord float 7ff0000000000000
out float64 - : 7ff8000000000000
case float64/0x3/inf
tol 0
in x float64 0,3 :
arg ord float 7ff0000000000000
out float64 - : 0000000000000000
case float64/3x0/inf
tol 0
in x float64 3,0 :
arg ord float 7ff0000000000000
out float64 - : 0000000000000000
case float64/2x0x0/inf
tol 0
in x float64 2,0,0 :
arg ord float 7ff0000000000000
out float64 2 : 0000000000000000 0000000000000000
case float64/nan/-inf
tol 0
in x float64 2,2 : 3ff0000000000000 7ff8000000000000 4000000000000000 4008000000000000
arg ord float fff0000000000000
out float64 - : 7ff8000000000000
case float32/12x15-whole/fro
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str whole
arg ord str fro
out float32 - : 416eaa51
case float32/12x15-whole/1
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str whole
arg ord int 1
out float32 - : 41749c68
case float32/12x15-whole/inf
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str whole
arg ord float 7ff0000000000000
out float32 - : 418a3cb0
case float32/12x15-reversed/fro
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str reversed
arg ord str fro
out float32 - : 416eaa51
case float32/12x15-reversed/1
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str reversed
arg ord int 1
out float32 - : 41749c69
case float32/12x15-reversed/inf
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str reversed
arg ord float 7ff0000000000000
out float32 - : 418a3cb0
case float32/12x15-every-second/fro
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str every-second
arg ord str fro
out float32 - : 41230185
case float32/12x15-every-second/1
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str every-second
arg ord int 1
out float32 - : 4106f805
case float32/12x15-every-second/inf
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str every-second
arg ord float 7ff0000000000000
out float32 - : 41892138
case float32/12x15-transposed/fro
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str transposed
arg ord str fro
out float32 - : 416eaa51
case float32/12x15-transposed/1
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str transposed
arg ord int 1
out float32 - : 418a3cb0
case float32/12x15-transposed/inf
tol 0
in x float32 12,15 : bcc154c0 bf2ece8f 3e8244e9 3f9dd99b 3ff18624 3e4def74 3fc06eb5 bf409d81 3faa94fe 3ee9175a 3ecaa768 3ec2fdc1 3f0129db 3e61e716 3f0afcbc 3fbf21d5 bec2118e 3fd1025c 3e4b700c bfa5d3de 3f2c6bdb bff6dc39 bda60ddf bdcd5c53 bf01adde bf792eb0 3f81c16a 3de650a7 bf8fb88e 3c1493e4 3faf15e9 3fc335b3 3d7e3319 3eb85dce bfff13e7 3fe0f000 3fedb28d 3f023706 bf42cdd8 bfd6c252 3f9020e2 bed2a884 3f2b88b3 bd03c5f8 bf066541 bec10fad 3f5876ed 3f1386e7 3fc9cf66 3f1bb094 3e5afeb7 3f035265 3e441fdb bfd90ab1 bf7e0ac5 bfe35eca 3fdb9941 3f4c9135 3fd17759 bf4aef75 3f9422bb 3fd87ee4 bf63bea7 3fb968f5 3c8a3251 bf4de70e 3f19149e befe7d56 3fab5c36 bf8a2c73 be6acd1f bf48fcf5 3f7a61ad 3f2c4bd8 beabdf1d 3fce25d4 3e722a52 3ff3122f 3fc90cfc be9370c5 be368ad4 3e1ee527 3f6a4eea bf56627f bf6bbe43 bf1afbee 3f02bb11 bf57e885 3fbc3528 3f235fdf 3f478884 3fee3d78 3eb1cb54 3efe76ca bf1ec2b4 3fb4da88 bfd7d469 3fc33dd5 bfcb8a72 be67278d bfbf8369 3effb3fd 3fbf1778 bff3bb47 bf9a009f bfe1e58d 3f9c84b8 3eb9a941 3e09cbe0 3f427088 3f1a69c7 3fed54a7 bcaa3b65 bfa62014 3ec734f4 3fcd9cb3 bf990747 3ffc644d 3f88ffaf 3fdcdce1 bde0ae87 3eced3eb bfb87be2 bea7cddb bf257699 bfd9f88b 3fa09dd2 3f7f095b bfebe0a3 3fa2ce89 bdc4b8bb bf800ea7 3ff16476 beff8be0 bfe241b1 3fe66634 bfb8b5bf 3ed3de51 bf50ebc8 bf28f52b bf0045b9 bfd99310 bfe9048c bb77155e bfee5262 3f6b3a9a 3f2b1c41 3fbba905 bfd74205 bfc32819 3f0c77b0 3f3ee32f bf4ea431 bed522e7 3eb1d516 3dc97515 bf2842ef 3e05fa3f bfc8fcf5 bfbb0a7f 3fc3b311 bfd940e5 3e63d05c bda97a9e 3f44c436 3f85b561 3f900445 bffcf323 3f80042c becbe9c3 3fde6796 3fca5a33 3f5a5d47 3fbe17e6 3fefd264 3f17ecf4 be615b49 bf9ea837 be9604e7 3f91dab0
arg view str transposed
arg ord float 7ff0000000000000
out float32 - : 41749c68
case float32/nan/fro
tol 0
in x float32 2,2 : 3f800000 7fc00000 40000000 40400000
arg ord str fro
out float32 - : 7fc00000
case float32/0x3/fro
tol 0
in x float32 0,3 :
arg ord str fro
out float32 - : 00000000
case float32/3x0/fro
tol 0
in x float32 3,0 :
arg ord str fro
out float32 - : 00000000
case float32/2x0x0/fro
tol 0
in x float32 2,0,0 :
arg ord str fro
out float32 2 : 00000000 00000000
case float32/nan/1
tol 0
in x float32 2,2 : 3f800000 7fc00000 40000000 40400000
arg ord int 1
out float32 - : 7fc00000
case float32/0x3/1
tol 0
in x float32 0,3 :
arg ord int 1
out float32 - : 00000000
case float32/3x0/1
tol 0
in x float32 3,0 :
arg ord int 1
out float32 - : 00000000
case float32/2x0x0/1
tol 0
in x float32 2,0,0 :
arg ord int 1
out float32 2 : 00000000 00000000
case float32/nan/-1
tol 0
in x float32 2,2 : 3f800000 7fc00000 40000000 40400000
arg ord int -1
out float32 - : 7fc00000
case float32/nan/inf
tol 0
in x float32 2,2 : 3f800000 7fc00000 40000000 40400000
arg ord float 7ff0000000000000
out float32 - : 7fc00000
case float32/0x3/inf
tol 0
in x float32 0,3 :
arg ord float 7ff0000000000000
out float32 - : 00000000
case float32/3x0/inf
tol 0
in x float32 3,0 :
arg ord float 7ff0000000000000
out float32 - : 00000000
case float32/2x0x0/inf
tol 0
in x float32 2,0,0 :
arg ord float 7ff0000000000000
out float32 2 : 00000000 00000000
case float32/nan/-inf
tol 0
in x float32 2,2 : 3f800000 7fc00000 40000000 40400000
arg ord float fff0000000000000
out float32 - : 7fc00000
case complex128/2x3x4/fro
tol 0
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg ord str fro
out float64 2 : 4015cad2a65b7e7a 40198773871be5f7
case complex128/2x3x4/1
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg ord int 1
out float64 2 : 4014df85929aa6f8 40171998a3b73a8c
case complex128/2x3x4/-1
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg ord int -1
out float64 2 : 400d1203601cf0a4 401365428ab75286
case complex128/2x3x4/inf
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg ord float 7ff0000000000000
out float64 2 : 401ef882ad0e4a0b 40230b363cdce60e
case complex128/2x3x4/-inf
tol 2
in x complex128 2,3,4 : bfeabf4e056c4bc8 bffa421e151a7bda 3fcb5dc7eac56870 bfe96f08d6f8b12c bfd4c610b34ff970 3fedd2d2958c6698 bffe7149a1c7b6b4 bfe12880ef6dc1b0 bff29867a6cd41b4 bffd29c254208b98 3ff97f325fbb9746 3ff92c204d567c2a bffc6b9ed34ac0e2 3fc81776e3f82a90 3fb6b7aa920f0560 bff8d8b1974764e4 bfeabf756bc331b0 bfec35d7062b815c bffacde0287fdcb8 bfc0c038272c5f60 bfeb51ddb1333504 3fbbedca1a07c120 bfe1ecd72ff0a718 3fd1fab9d7b68050 3ffc50ffc609f846 bff491a4fb8dbe86 bfff89e1b2d465c8 bffd69f627ae82a2 3fe410ca424fb5e4 3ffe4b6627f452d4 3ffe87994ab54b04 3ffd4c1f6bbbd682 bfe1c61d033c7cd0 3ff67e9d82eed34e bffffe9396344812 3fa73a6f34c84640 3ff470f135439544 bff6243508ba60ba bfef51d5db11a67c 3fca497ec66ca5f0 3fe443c88d66402c 3feeb60179a989cc bff0e257c7c6a3f0 3fcd15e650dde350 3ff10beb829d58a8 3fee5965367535b0 3ff421352c856e30 bfec269597d92658
arg ord float fff0000000000000
out float64 2 : 401187bcf1073481 4014c366dcfa106e
case complex64/2x3x4/fro
tol 0
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg ord str fro
out float32 2 : 40a4cb42 40ccafbe
case complex64/2x3x4/1
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg ord int 1
out float32 2 : 40b6115b 40c8cf58
case complex64/2x3x4/-1
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg ord int -1
out float32 2 : 401539f0 407a1d5e
case complex64/2x3x4/inf
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg ord float 7ff0000000000000
out float32 2 : 40d71b64 40f92ec6
case complex64/2x3x4/-inf
tol 2
in x complex64 2,3,4 : 3fb9559a 3f8b29e2 3f83f687 bf561ccf bffdcae6 3f9ccace bf035477 3f925c33 bf68c47b bfa5dc12 3ea0e1bc 3d966e09 3f389166 3ebe28b7 3f052293 be7c5339 bfaa2f2c bfef98a4 3f199310 bea57703 3ffc44f8 3df52379 3f4eeb73 3f44bd10 bfe806d2 3f656da3 3f94cd22 3e1025bb 3eb3fa0a 3fe75c26 bfe536c6 3f798b7c bffc3fce bdfaa0ae bf81cbe5 bfa5dddb 3fd25874 3f8a9c6a bfd139d1 3fbc4874 bff9594c bf975091 bf83252d 3ec0d734 3f761dae bf8c8e1c 3fd019f4 bf995122
arg ord float fff0000000000000
out float32 2 : 4052b291 40db2c10
"""
