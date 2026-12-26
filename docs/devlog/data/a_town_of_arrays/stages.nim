## The second figure: the same town, one trade at a time. What a trade has not brought yet has size 0, so it is there and cannot be seen.
import narry
import town, view

type Stage* = object
  title*, who*: string
  hour*, snowing*: float

const trades* = [
  Stage(title: "The surveyor", who: "Hills are waves, large ones tall and small ones low. The lowest tenth of the land is a lake.", hour: 13.0, snowing: 0.0),
  Stage(title: "The council", who: "Red is where people would like to live: flat, dry, near the middle. Chance picks from it, and every family that comes makes its neighbourhood less free.", hour: 13.0, snowing: 0.0),
  Stage(title: "The builder", who: "Five patterns of a house, each turned and placed as often as needed by one matrix product.", hour: 13.0, snowing: 0.0),
  Stage(title: "The walkers", who: "The walk to church takes equally long from everywhere on a red line. Everyone goes the cheapest way, and where many pass there is a path.", hour: 13.0, snowing: 0.0),
  Stage(title: "The forester", who: "A second set of waves says where firs like to stand together.", hour: 13.0, snowing: 0.0),
  Stage(title: "The lamplighter", who: "A lamp on the busiest place, then on the next one far enough from it. Every tile adds up the light of all lamps.", hour: 19.0, snowing: 0.0),
  Stage(title: "The weather", who: "Snow stays on what looks up: roofs and meadows, not walls.", hour: 19.0, snowing: 1.0)]

proc gone(t: Things): Things {.raises: ArrayError.} = Things(at: t.at, size: 0.0 * t.size, angle: t.angle)

proc upTo*(whole: Town; stage: int): Town {.raises: ArrayError.} =
  result = whole
  if stage < 2:
    result.nave = gone(whole.nave)
    result.houses = gone(whole.houses)
  if stage < 3: result.trodden = 0.0 * whole.trodden
  if stage < 4: result.trees = gone(whole.trees)
  if stage < 5: result.lamps = gone(whole.lamps)
  result.things = furnish(result.kinds, result.nave, result.houses, result.trees, result.lamps)

proc bands*(time: Array): Array {.raises: ArrayError.} =
  ## The same time on the way, like the lines of height on a map: lines around the church, far apart where walking is easy.
  clip(1.6 - abs(remainder(time, 0.4) - 0.2) * 12.0, 0.0, 1.0) * 0.8

proc shown*(t: Town; s: Scene; p: Palette; stage: int): Array {.raises: ArrayError.} =
  ## The colours of a stage, with what the trade was thinking of painted on the land.
  result = lit(t, s, p, trades[stage].hour, trades[stage].snowing)
  if stage == 1: result = marked(result, sqrt(t.wish / max(t.wish)), p)
  if stage == 3: result = marked(result, where((t.walks.time < 1.5) and not t.land.water, bands(t.walks.time), 0.0) * (1.0 - t.trodden), p)

proc inWords*(): string =
  ## What the second figure says before its script runs, or without it.
  result = "<ol>"
  for s in trades: result.add "<li><b>" & s.title & ".</b> " & s.who & "</li>"
  result.add "</ol>"
