## Internal: one product, one rounding, also on C. A compatibility module (decision 0006).
##
## A processor may have an instruction that computes `a * b + c` with one rounding instead of two,
## and gcc uses it by itself where the processor always has it (every ARM of 64 bits; an Intel
## one only when asked with `-march`). The answer is then another number on another machine: for
## a complex product the real part can lose every digit it has. JavaScript never does it, so the
## two would part. The option tells gcc and clang to compute what is written; it is for the whole
## program, because the kernels are compiled inside it.
when not defined(js) and not defined(vcc):
  {.passC: "-ffp-contract=off".}
