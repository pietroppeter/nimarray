## The timings of the post: one call of nimarray's transforms, the fastest of many rounds, in nanoseconds for each number
## of the signals. measure.sh runs it on Nim (gcc and clang), on Nimony and on JavaScript, and speed.py asks NumPy the same.
import nimarray
when defined(nimony): import std/syncio
when defined(js):
  proc now(): float {.importjs: "performance.now()@".}      # milliseconds
elif defined(nimony):
  import std/monotimes
  proc now(): float = float(getMonoTime().ticks) / 1e6
else:
  import std/monotimes
  proc now(): float = float(getMonoTime().ticks) / 1e6

proc main() {.raises: ArrayError.} =
  var kept = 0.0
  template time(name: string; numbers: int; call: untyped) =
    ## `kept` is a variable of `main`: what is computed is used, so no compiler leaves it out.
    block:
      let one = call                       # once before the clock starts
      kept = kept + float(size(one))
      var best = 1e300
      var rounds = 0
      let begun = now()
      while rounds < 5 or now() - begun < 150.0:
        var calls = 1
        if numbers < 20000: calls = 20000 div numbers
        let start = now()
        var k = 0
        while k < calls:
          let y = call
          kept = kept + float(size(y))
          k = k + 1
        let took = (now() - start) * 1e6 / float(calls) / float(numbers)
        if took < best: best = took
        rounds = rounds + 1
      echo name, " ", best
  let r = randomState(1)
  template table(rows, cols: int): Array = r.uniform(-1.0, 1.0, [rows, cols])
  template waves(rows, cols: int): Array = complex(table(rows, cols), table(rows, cols))
  # one signal, of every kind of length
  for n in [8, 64, 100, 1000, 1009, 1024, 1536, 16384, 100000, 1048576]:
    let x = r.uniform(-1.0, 1.0, [n])
    let z = complex(x, r.uniform(-1.0, 1.0, [n]))
    time("one-fft-" & $n, n, fft(z))
    time("one-rfft-" & $n, n, rfft(x))
  # many signals in one call
  let sound = table(125, 512)
  time("many-rfft-125x512", 64000, rfft(sound))
  let z = waves(125, 512)
  time("many-fft-125x512", 64000, fft(z))
  time("many-ifft-125x512", 64000, ifft(z))
  time("many-fft-125x512-axis0", 64000, fft(z, axis = 0))
  let half = rfft(sound)
  time("many-irfft-125x512", 64000, irfft(half))
  let w = waves(100, 499)
  time("many-fft-100x499", 49900, fft(w))
  # a picture
  let picture = table(512, 512)
  time("picture-rfftn-512x512", 262144, rfftn(picture))
  let flat = waves(512, 512)
  time("picture-fftn-512x512", 262144, fftn(flat))
  if kept < 0.0: echo kept

try: main()
except ArrayError as e: echo e.msg
