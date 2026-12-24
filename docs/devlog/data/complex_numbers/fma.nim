## One product, compiled three ways with gcc on an x86 processor. Printed, in order (fma.txt):
##   nim c -r -d:release fma.nim                                             0.0
##   nim c -r -d:release --passC:-mfma fma.nim                               1.1102230246251563e-16
##   nim c -r -d:release --passC:-mfma --passC:-ffp-contract=off fma.nim     0.0
## With `-mfma` gcc may use the instruction that multiplies and adds with one rounding, and
## does so on its own unless told not to. On processors where that instruction is part of the
## base (64-bit ARM), no flag asks for it.
proc product(a, b, c, d: float): float {.noinline.} = a * c - b * d
echo product(1.0 + 2.220446049250313e-16, 1.0, 1.0 - 1.1102230246251565e-16, 1.0)
