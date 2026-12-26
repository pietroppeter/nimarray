## Checks the globe and the bell, and times them: `nim r -d:release check.nim`, `nim js -d:nodejs -d:release -r check.nim`.
import std/[monotimes, times]
import narry
import air, bell, ../narry_0_1/flake

proc main() {.raises: ArrayError.} =
  template timed(what: string; n: int; body: untyped) =
    let t0 = getMonoTime()
    for i in 0 ..< n: body
    echo what, ": ", float(inMicroseconds(getMonoTime() - t0)) / 1000.0 / float(n), " ms"
  var a = stillAir()
  var snow = fresh(700, 0.008, 0.07, 0.13, 3)
  for i in 0 ..< 20:
    a.push(0.3, 0.8, 0.1, -0.35, 0.1)
    a.blow(0.033)
    snow.carry(a, 0.033, -4.0)
  echo "speed ", a.speed, " piles up ", a.pilesUp, " highest flake ", toFloat(min(snow.y)), " mean ", toFloat(mean(snow.y))
  timed("a step of the air", 60): a.blow(0.033)
  timed("a step of 700 flakes", 60): snow.carry(a, 0.033, 1.0)
  for i in 0 ..< 300:
    a.blow(0.033)
    snow.carry(a, 0.033, 1.0)
  echo "after 10 s more: speed ", a.speed, " lying ", toInt(sum(astype(snow.rest - snow.y < 0.005, dtInt64)))
  for name in ["narry", "Nim", "Ada", "Merry Christmas!"]:
    let f = grown(name)
    var b: Bell
    timed("tuning " & name, 1): b = bellOf(f)
    echo size(b.row), " tiles ", b.pitch[0 .. 11]
    timed("a sound", 1): discard b.hit(0)
main()
