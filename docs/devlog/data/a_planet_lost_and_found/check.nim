## Checks orbit.nim: the best orbit is the one SciPy finds with other formulas, Gauss's own ellipse gives the places Gauss printed, the
## slopes are zero at the best orbit, the least sizes go through six of the numbers, and a backend that records gives the same misses.
## Prints one line. targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import nimarray
import orbit, sightings, study, expected

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc apart(a, b: Array): float {.raises: ArrayError.} = toFloat(max(abs(a - b)))

proc checkOrbit*(): string {.raises: ArrayError.} =
  let sky = piazzi()
  let best = bestOrbit(sky, guess(sky))
  let m = missesOf(best, sky)
  let e = elements(best)
  sure apart(asarray([e.size, e.stretch, e.lean, e.knot, e.far]), asarray(theirElements)) < 1e-6, "SciPy's elements"
  sure apart(m, asarray(theirMisses)) < 1e-3, "SciPy's misses"
  let there = zach()
  let s = sightOf(best, there)
  sure apart(asarray([toFloat(s.long[0] % 360.0), toFloat(s.lat[0])]), asarray(theirDecember)) < 1e-6, "SciPy's December"
  sure apart(asarray([toFloat(there.long[0] % 360.0), toFloat(there.lat[0])]), asarray(foundThere)) < 1e-9, "where Zach saw it"
  # at the bottom of the valley the ground is level: one second of arc more in every number is no use
  sure toFloat(max(abs(slopes(best, sky).T ∙ m))) < 1.0, "level ground"
  # Gauss's fourth ellipse, and the seven places he printed for midnight in Palermo, in minutes of arc
  let gauss = gaussFourth()
  let nights = skyOf(asarray([329.5, 335.5, 341.5, 347.5, 353.5, 359.5, 365.5]))
  let his = sightOf(gauss, nights)
  sure apart((his.long % 360.0) * 60.0, asarray([10216.0, 10335.0, 10447.0, 10551.0, 10647.0, 10733.0, 10810.0])) < 1.5, "Gauss's longitudes"
  sure apart(his.lat * 60.0, asarray([565.0, 588.0, 612.0, 637.0, 664.0, 692.0, 721.0])) < 1.0, "Gauss's latitudes"
  # the least sizes: as many sightings met as the orbit has numbers, and it makes no difference how wild a wild one is
  let plain = bestOrbit(sky, best, sizes)
  let (wild, wilder) = (bestOrbit(withWild(sky, 60.0), best, sizes), bestOrbit(withWild(sky, 600.0), best, sizes))
  sure toInt(sum(asarray(abs(missesOf(plain, sky)) < 0.05, dtInt64))) >= 6, "six sightings met"
  sure abs(offBy(wild).along - offBy(wilder).along) < 0.001, "a wild sighting"
  # the backend that records
  proc taped(x: Array): Array {.raises: ArrayError.} = asarray(values(x), bkTape)
  let recorded = Sky(day: taped(sky.day), long: taped(sky.long), lat: taped(sky.lat), earth: taped(sky.earth), speed: taped(sky.speed))
  sure apart(asarray(values(missesOf(taped(best), recorded))), m) == 0.0, "the tape"
  result = "orbit: ok (SciPy's orbit, misses and December; Gauss's seven places; six sightings met; the tape)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkOrbit()
  try: main()
  except ArrayError as e: echo e.msg
