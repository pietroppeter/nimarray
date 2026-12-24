## A float as text on the three targets: the program whose output is floats.txt.
when defined(nimony):
  import std/syncio
echo 1e-7, " ", 0.00001, " ", 0.0001, " ", 0.1 + 0.2, " ", 1e15, " ", 1e16, " ", 1e20
