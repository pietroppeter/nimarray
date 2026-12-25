## Checks sound.nim: the three Fourier transforms against each other, against the loops of
## plain.nim and against NumPy; the spectrogram against SciPy; the way back; the notes; the
## tape. Prints one line. targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs
## it when the page is built.
when defined(nimony): import std/syncio
import nimarray
import sound, tune, plain, numpy_cases

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc apart(a, b: Array): float {.raises: ArrayError.} =
  ## The largest distance between two arrays of the same shape.
  if a.shape != b.shape: fail("check failed: the shapes differ")
  toFloat(max(abs(a - b)))

proc spectrogramAs(size: int; shape: seq[int]; overPitches, overTime: seq[float]; step: int) {.raises: ArrayError.} =
  let s = spectrogram(theTune(), size, 128)
  sure s.shape == shape, "the shape of SciPy's spectrogram"
  sure apart(max(s, axis = 1)[0 .. _|8], asarray(overPitches)) < 1e-12, "SciPy's strongest pitch"
  sure apart(sum(s, axis = 0)[0 .. _|step], asarray(overTime)) < 1e-11, "SciPy's sum over time"

proc checkSound*(): string {.raises: ArrayError.} =
  ## Runs every check and says what was checked.
  var random = randomState(42)
  var n = 1
  while n <= 256:
    let x = random.uniform(-1.0, 1.0, @[3, n])
    let z = fourier(x)
    sure apart(z, fourierByDefinition(x)) < 1e-11, "the definition, n = " & $n
    sure apart(z, fourierInHalves(x)) < 1e-13, "the halves, n = " & $n
    sure apart(fourierBack(z), x) < 1e-14, "the way back, n = " & $n
    var re = toFloats(x)
    var im = toFloats(zerosLike(x))
    let factors = turnsFor(n)
    for s in 0 ..< 3: plainFourier(re, im, s * n, n, factors)
    sure apart(z, reshape(complex(asarray(re), asarray(im)), @[3, n])) < 1e-12, "the loops, n = " & $n
    n = 2 * n
  sure apart(fourier(asarray(@[signal]))[0, _], complex(asarray(fftRe), asarray(fftIm))) < 1e-13, "NumPy's transform"
  spectrogramAs(128, shape128, overPitches128, overTime128, 4)
  spectrogramAs(512, shape512, overPitches512, overTime512, 16)
  spectrogramAs(2048, shape2048, overPitches2048, overTime2048, 64)
  # the strongest pitch above the long notes, in the middle of each short note
  let s = spectrogram(theTune(), 512, 250)
  for i in 0 ..< melody.len:
    let middle = (i * 2000 + 1000 - 256) div 250
    let k = toInt(argmax(s[middle, 29 .. _])) + 29
    let off = abs(float(k) * 8000 / 512 - float(melody[i]))
    sure off <= 8000 / 512, "short note " & $i
  # nothing taken away: the same sound, up to the last whole half piece
  let t = theTune()
  let all = keepPitches(t, 0.0, 1e9, rate)
  sure apart(all, t[0 ..< all.shape[0]]) < 1e-14, "a sound taken apart and put together"
  sure apart(keepPitches(t, 0.0, 450.0, rate) + keepPitches(t, 450.0, 1e9, rate), all) < 1e-14, "the two parts add up"
  # the tape, on a short signal
  let few = asarray(@[@[1.0, 2.0, 3.0, 4.0]], backend = bkTape)
  sure apart(asarray(fourier(few), backend = bkCpu), fourier(asarray(@[@[1.0, 2.0, 3.0, 4.0]]))) == 0.0, "the tape"
  result = "sound: ok (three transforms, the loops and NumPy; SciPy's spectrogram, three windows; the way back; 8 notes; the tape)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkSound()
  try: main()
  except ArrayError as e: echo e.msg
