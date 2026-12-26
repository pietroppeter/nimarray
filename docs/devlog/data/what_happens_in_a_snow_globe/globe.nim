## A snow globe: the water of water.nim, the flakes in it, and the glass that is tilted, turned and shaken around them.
## Lengths are in radii of the globe, times in seconds.
import std/math
import narry except round
import water, heap

type
  Glass* = object
    ## What is known of a globe, in metres, kilograms and seconds.
    radius*: float           ## of the globe
    flake*, thick*: float    ## the radius and the thickness of a flake
    heavier*: float          ## how much heavier plastic is than the water, for each cubic metre
    dense*, sticky*: float   ## the water's density, and its viscosity
    many*: int               ## flakes
  Globe* = object
    glass*: Glass
    water*: Water
    much*: Array             ## how much of each swirl there is
    x*, faces*: Array        ## (axis, flake): where each flake is, and the way its flat side looks
    heap*: Heap
    falls*: float            ## the speed of a flake that falls flat in still water
    rate*: float             ## the viscosity, for a globe of radius 1
    load*: float             ## what all the snow weighs in the water, beside the water's own mass, for each radius cubed
    turning*: Array          ## how fast the glass turns about x, y and z
    small*: float            ## how large the eddies are that the swirls cannot hold; 0 leaves them out
    shear*: float            ## how fast neighbouring water parts, at a flake, in the mean
    uneven: Array            ## (axis, flake): how a flake lies on a heap, which is never quite flat
    pull, here, u, slopes: Array   ## of the step under way
    eddies, smooth: Array    ## (axis, flake): the push of the eddies too small for the swirls, about 1 in size
    chance: RandomState

const
  step* = 1.0 / 30.0         ## every step is as long, however fast the screen is: what is drawn lies between two
  gravity* = 9.80665
  unseen* = 0.17 * 0.28      ## Smagorinsky's constant times half a wave of the smallest swirls: what is smaller is only guessed
  lasting = 0.15             ## seconds a small eddy pushes the same way

proc usual*(): Glass =
  ## A globe the size of the picture on a phone, half water and half glycerine.
  Glass(radius: 0.035, flake: 0.0007, thick: 0.0001, heavier: 250.0, dense: 1130.0, sticky: 0.006, many: 1600)

proc fallingFlat*(g: Glass): float =
  ## Metres a second of a thin disc that falls flat: its weight against 16 · viscosity · radius · speed.
  let weight = PI * g.flake * g.flake * g.thick * g.heavier * gravity
  weight / (16.0 * g.sticky * g.flake)

proc scattered*(n: int; most: float; rng: RandomState): Array {.raises: ArrayError.} =
  ## Points all over a ball.
  let way = rng.randn(3, n)
  way / vectorNorm(way, axis = 0) * most * rng.randomSample([n]) ^ (1.0 / 3.0)

proc newGlobe*(glass: Glass; seed = 30): Globe {.raises: ArrayError.} =
  let rng = randomState(seed)
  let (n, wide) = (glass.many, glass.flake / glass.radius)
  let water = newWater()
  let x = scattered(n, 1.0 - wide, rng)
  let way = rng.randn(3, n)
  let still = zeros([3, n])
  Globe(glass: glass, water: water, much: zeros(size(water.fades)), x: x, faces: way / vectorNorm(way, axis = 0),
        heap: newHeap(toFloats(x), wide, 0.45), falls: fallingFlat(glass) / glass.radius,
        rate: glass.sticky / glass.dense / (glass.radius * glass.radius),
        load: PI * wide * wide * (glass.thick / glass.radius) * float(n) * glass.heavier / glass.dense, turning: zeros(3), small: unseen, shear: 0.0,
        uneven: rng.normal(0.0, 0.3, [3, n]), pull: zeros(3), here: still, u: still, slopes: still, eddies: still, smooth: still,
        chance: rng)

proc turn*(g: var Globe; turning: Array) {.raises: ArrayError.} =
  ## The glass turns at another speed; the water does not know yet, and seen from the glass it turns the other way.
  g.much = g.much - g.water.turned ∙ (turning - g.turning)
  g.turning = turning

proc swapped(slopes: Array): Array {.raises: ArrayError.} = permuteDims(slopes, [1, 0, 2])

proc start*(g: var Globe; pull: Array) {.raises: ArrayError.} =
  ## The first half of a step: where each flake would go. `pull` is where things fall in the glass, and how hard: 1 is the pull of the
  ## Earth. A page does the two halves in two frames.
  let here = g.water.powers.at(g.x)
  let (u, slopes) = g.water.flow(g.much, here)
  let down = pull[_, newaxis]
  # a thin disc falls one and a half times as fast on its edge as flat, and a tilted one glides sideways
  let sinks = (1.5 * down - 0.5 * (pull ∙ g.faces) * g.faces) * g.falls
  # the faster neighbouring water parts, the more it breaks into eddies too small for the swirls: each flake gets a push of its own,
  # which changes little from one step to the next
  let shears = sqrt(sum(slopes * slopes, axis = 0))
  g.shear = toFloat(mean(shears))
  let keeps = math.exp(-step / lasting)
  g.eddies = keeps * g.eddies + math.sqrt(1.0 - keeps * keeps) * g.chance.normal(0.0, 1.0, shape(g.x))
  g.smooth = keeps * g.smooth + (1.0 - keeps) * g.eddies
  let goes = u + sinks + g.small * shears * g.smooth
  # a flake that is carried around does not leave its circle: half a step on, the water pulls another way
  let bends = sum(swapped(reshape(slopes, [3, 3, -1])) * goes, axis = 1)
  g.heap.go(toFloats(g.x + (goes + bends * (step / 2.0)) * step))
  (g.pull, g.here, g.u, g.slopes) = (pull, here, u, slopes)

proc finish*(g: var Globe) {.raises: ArrayError.} =
  ## The second half: the flakes make room for each other, and the water feels them.
  let before = g.x
  g.heap.settle(turns = 4, least = 0.1 * g.falls * step)
  g.x = reshape(asarray(g.heap.x), shape(before))
  # what the water feels: the drag of the flakes that move through it, and nothing from one that lies on the glass
  let through = (g.x - before) / step - g.u
  let drag = (2.0 * through + sum(through * g.faces, axis = 0) * g.faces) / (3.0 * g.falls)
  let each = g.load / float(g.glass.many) * gravity / g.glass.radius
  g.much = g.water.after(g.much, g.turning, step, g.rate + g.small * g.small * g.shear) + g.water.pushed(g.here, drag * (each * step))
  # the water turns the flat sides (Jeffery, 1922, for a disc with no thickness), and one that lies down looks along the pull
  let bent = sum(reshape(g.slopes, [3, 3, -1]) * g.faces, axis = 1)
  let turned = g.faces - (bent + crossed(g.turning) ∙ g.faces) * step
  let side = where(g.pull ∙ turned < 0.0, -1.0, 1.0)
  let leaned = turned + asarray(g.heap.touches) * 0.06 * (g.pull[_, newaxis] * side + g.uneven - turned)
  g.faces = leaned / vectorNorm(leaned, axis = 0)

proc move*(g: var Globe; pull: Array) {.raises: ArrayError.} =
  ## A whole step.
  g.start(pull)
  g.finish()

proc speed*(g: Globe): float {.raises: ArrayError.} =
  ## The mean speed of the water, in radii a second.
  sqrt(toFloat(vecdot(g.much, g.much)) / (4.0 * PI / 3.0))
