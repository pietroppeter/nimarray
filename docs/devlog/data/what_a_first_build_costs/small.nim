## The program whose build is timed: small, so that nearly all of the time is narry's.
when defined(nimony):
  import std/syncio
import narry

let x = asarray(@[@[1.0, 2.0], @[3.0, 4.0]])
echo x ∙ x
echo sum(x)
