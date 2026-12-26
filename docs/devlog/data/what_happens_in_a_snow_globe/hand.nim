## The hand that holds the globe: four things to do with it, and how the page turns them into what the glass feels.
import std/math
import narry except round
import water

type
  Gesture* = enum
    push = "Push it", shake = "Shake it", twist = "Twist it", over = "Turn it over"
  Hand* = object
    held*: Array             ## the table that turns a place in the glass into a place in the room
  Felt* = object
    pull*, turning*: Array   ## in the glass: where things fall, and how fast it turns

const lasts*: array[Gesture, float] = [1.5, 1.5, 0.6, 1.1]   ## seconds

proc upright*(): Hand {.raises: ArrayError.} = Hand(held: eye(3))

proc hump(t: float): float =
  ## From rest to rest: 0 at 0 and at 1, and 1 added up.
  if t <= 0.0 or t >= 1.0: 0.0 else: 1.0 - cos(2.0 * PI * t)

proc moving*(what: Gesture; t: float): tuple[pushed, turning: Array] {.raises: ArrayError.} =
  ## What the hand does at a time: how hard it pushes, beside the pull of the Earth, and how fast it turns, in the room.
  let part = t / lasts[what]
  let wave = 2.0 * PI * 4.0 * t
  let soft = min(1.0, max(0.0, 6.0 * min(part, 1.0 - part)))
  case what
  of push: (asarray([2.5 * soft * sin(wave), 0.0, 0.0]), zeros(3))
  of shake: (asarray([2.0 * soft * sin(wave), 0.6 * soft * sin(wave / 2.0), 0.0]),
             asarray([3.0 * soft * sin(wave + 1.0), 0.0, 8.0 * soft * cos(wave)]))
  of twist: (zeros(3), asarray([0.0, PI / lasts[twist] * hump(part), 0.0]))
  of over: (zeros(3), asarray([0.0, 0.0, PI / lasts[over] * hump(part)]))

proc feels*(hand: var Hand; pushed, turning: Array; seconds: float): Felt {.raises: ArrayError.} =
  ## Turns the globe for a moment. Things in it fall where the Earth pulls, and away from where the glass is pushed.
  result.pull = (asarray([0.0, -1.0, 0.0]) - pushed) ∙ hand.held
  result.turning = turning ∙ hand.held
  let angle = toFloat(vectorNorm(turning)) * seconds
  if angle > 0.0:
    let about = crossed(turning * (seconds / angle))
    hand.held = (eye(3) + math.sin(angle) * about + (1.0 - math.cos(angle)) * (about ∙ about)) ∙ hand.held
