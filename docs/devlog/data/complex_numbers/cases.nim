## The hard cases of the post *Complex numbers, for two compilers and a browser*, asked of the
## `std/complex` that comes with the compiler: Nim 2's on C and on JavaScript, Nimony's. Prints
## one line per case, `name|real|imaginary`; cases.py asks the same of NumPy, Python and C and
## puts them together. Run by cases.sh.
import std/[complex, math]
when defined(nimony): import std/syncio

type C = Complex[float64]

proc c(re, im: float64): C = C(re: re, im: im)

proc say(name: string; z: C) = echo name & "|" & $z.re & "|" & $z.im

proc run() =
  let big = 1.0e300 * 1.0e10   # infinity, made while the program runs
  let none = big - big         # not a number
  let zero = 0.0
  let minus = -1.0 * zero      # minus zero
  say "mul cancel", c(1.0 + 2.220446049250313e-16, 1.0) * c(1.0 - 1.1102230246251565e-16, 1.0)
  say "mul inf", c(big, 0.0) * c(1.0, 0.0)
  say "mul inf inf", c(big, big) * c(1.0, 1.0)
  say "mul inf nan", c(big, none) * c(1.0, 1.0)
  say "div big", c(1.0, 0.0) / c(1.0e200, 1.0e200)
  say "div small", c(1.0e-200, 1.0e-200) / c(1.0e-200, 1.0e-200)
  say "div huge", c(1.0e308, 1.0e308) / c(1.0e308, 1.0e308)
  say "div zero", c(1.0, 1.0) / c(zero, zero)
  say "div inf", c(1.0, 1.0) / c(big, big)
  say "abs big", c(abs(c(3.0e200, 4.0e200)), 0.0)
  say "abs inf nan", c(abs(c(big, none)), 0.0)
  say "sqrt above", sqrt(c(-4.0, zero))
  say "sqrt below", sqrt(c(-4.0, minus))
  say "sqrt big", sqrt(c(1.0e308, 1.0e308))
  say "sqrt thin", sqrt(c(-1.0, 1.0e-10))
  say "log above", ln(c(-1.0, zero))
  say "log below", ln(c(-1.0, minus))
  say "log zero", ln(c(zero, zero))
  say "exp big", exp(c(710.0, 1.5))
  say "exp inf", exp(c(-1.0 * big, big))
  say "pow square", pow(c(1.0, 2.0), c(2.0, 0.0))
  say "pow zero", pow(c(0.0, 0.0), c(-1.0, 0.0))
  when not defined(nimony):   # Nimony's module has no functions for these
    say "tanh big", tanh(c(800.0, 1.0))
    say "asin above", arcsin(c(2.0, zero))
    say "asin below", arcsin(c(2.0, minus))
    say "atan small", arctan(c(1.0e-10, 0.0))

run()
