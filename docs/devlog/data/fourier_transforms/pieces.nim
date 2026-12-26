## Where the time of one call goes: 125 complex signals of 512 numbers, along the rows. The whole call, then its three parts: the numbers
## out of the backend, the transforms, the answer back in. Nanoseconds for each number of the signals; measure.sh writes them to speed.json.
import nimarray, nimarray/[waves, values, backend]
import std/monotimes

let r = randomState(1)
let z = complex(r.uniform(-1.0, 1.0, [125, 512]), r.uniform(-1.0, 1.0, [125, 512]))
let v = values(z)
var kept = 0.0

template time(name: string; call: untyped) =
  var best = 1e300
  for k in 0 ..< 300:
    let start = getMonoTime().ticks
    call
    best = min(best, float(getMonoTime().ticks - start) / 64000.0)
  echo name, " ", best

time("whole"): kept += float(size(fft(z)))
time("out"): kept += values(z).f[5]
time("transforms"): kept += transformed(v.f, 125, 512, 1, 512, wForward, 1.0)[5]
time("in"): kept += float(size(asarray(v)))
if kept == 0.5: echo kept
