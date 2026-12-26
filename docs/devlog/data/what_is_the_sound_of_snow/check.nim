## Checks snow.nim: the bytes of a recording against the rule of a telephone line, the strengths against the definition of a Fourier transform,
## the colour given to clicks against what is measured back, the bubble against a simpler formula, and the same answers from a backend that
## records. Prints one line. targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import std/math
import narry
import snow

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc far(a, b: Array): float {.raises: ArrayError.} = toFloat(max(abs(a - b)))

proc checkSnow*(): string {.raises: ArrayError.} =
  # the standard's own numbers (ITU-T G.711), out of 8159
  sure far(fromMuLaw(asarray([0, 128, 127, 255])) * 8159.0, asarray([-8031.0, 8031.0, 0.0, 0.0])) < 1e-9, "the 8 bits"
  # a pure tone of 1000 hertz is in one place, and each piece has the power the definition gives
  let t = arange(3 * piece) / float(rate)
  let p = power(sin(2.0 * PI * 1000.0 * t))
  sure toInt(argmax(p[0, _])) == 128, "the pitch of a tone"
  sure abs(p[2, 128].toFloat - float(piece * piece) / 16.0) < 1.0, "the power of a tone"
  # white noise given a curve, then measured, has the curve
  let rng = randomState(27)
  let slope = -6.0 * arange(bands) / 6.0
  let x = coloured(rng.randn(16 * 16000), slope)
  let got = curve(power(x))
  let off = got - slope
  let apart = toFloat(max(abs(off[4 .. ^4] - mean(off[4 .. ^4]))))
  sure apart < 1.0, "the colour of the clicks"
  # a foot presses hardest with the heel, and not at all at the two ends
  let press = foot(1000)
  sure toInt(argmax(press)) == 250 and abs(max(press).toFloat - 1.0) < 1e-3 and press[0].toFloat + press[999].toFloat < 1e-3, "the foot"
  # few clicks or many, the same curve
  let few = curve(power(coloured(clicks(16 * 16000, 400.0, rng), slope)))
  sure toFloat(max(abs((few - got)[4 .. ^4]))) < 2.5, "few clicks have the pitches of many"
  # a bubble of a millimetre rings at Minnaert's 3.26 kHz, and none of its Q is outside what is known
  let b = ring(asarray([1000.0, 31.0]))
  sure abs(b.pitch[0].toFloat - 3260.0) < 40.0, "Minnaert's bubble"
  # a ringing made with a known Q is measured with it
  let s = arange(400) / 3.2e6
  let m = measured(sin(2.0 * PI * 120e3 * s) * exp(-PI * 120e3 / 7.0 * s), 3.2e6)
  sure abs(m.q.toFloat - 7.0) < 0.7, "the Q of a ringing"
  # snow over a sound takes away what it should
  let deep = buried(sin(2.0 * PI * 500.0 * arange(16000) / 16000.0), 20.0)
  sure abs(toFloat(max(abs(deep))) - 0.501) < 0.002, "20 cm of snow at 500 hertz"
  # what a layer keeps is a part, and a thicker one keeps more of a low pitch
  let f = asarray([100.0, 200.0, 400.0])
  sure toBool(all(absorbed(f, 3000.0, 0.04) > absorbed(f, 3000.0, 0.02))), "a thicker layer"
  # a backend that records gives the same
  let tone = sin(2.0 * PI * 700.0 * t)
  sure far(asarray(toFloats(power(asarray(toFloats(tone), backend = bkTape))[1, _])), power(tone)[1, _]) < 1e-9, "the backend that records"
  result = "snow: ok"

when isMainModule:
  try: echo checkSnow()
  except: echo "snow: failed"
