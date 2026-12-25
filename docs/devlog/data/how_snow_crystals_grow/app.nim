## The two figures to press of the post How snow crystals grow, compiled with `nim js` when the page is built: packard.nim
## and gravner_griffeath.nim on real arrays, in the reader's browser. `rule` is Packard's snowflake with the six numbers
## to choose; `grow` is Gravner and Griffeath's model with the recipes of their paper and the vapour to change.
import std/[dom, math, strutils]
import nimarray
import hexgrid, packard, gravner_griffeath, recipes

type
  Context {.importjs: "CanvasRenderingContext2D".} = ref object
    fillStyle: cstring
    globalAlpha: float

proc getContext(canvas: Element): Context {.importjs: "#.getContext('2d')".}
proc fillRect(c: Context; x, y, w, h: float) {.importjs: "#.fillRect(#, #, #, #)".}
proc now(): float {.importjs: "performance.now()".}
proc token(name: cstring): cstring {.importjs: "getComputedStyle(document.documentElement).getPropertyValue(#).trim()".}
proc ratio(): float {.importjs: "(window.devicePixelRatio || 1)".}

const view = 340.0      ## the side of a drawing, as the page counts it

proc canvasOf(root: Element): Context =
  ## The canvas of a figure, with as many pixels as the screen has.
  let canvas = root.querySelector("canvas")
  let scale = min(ratio(), 3.0)
  canvas.setAttribute("width", cstring($int(view * scale)))
  canvas.setAttribute("height", cstring($int(view * scale)))
  result = canvas.getContext()
  {.emit: "`result`.scale(`scale`, `scale`);".}

proc paint(c: Context; shade: seq[float]; side, shown: int) =
  ## Draws a floor of tiles: `shade` says how pale each tile is, from 0 (the night) to 1. Runs of the same shade are one rectangle.
  let pitch = view / (2.0 * float(shown) + 3.0)
  let up = pitch * sqrt(3.0) / 2.0
  let edge = side div 2
  c.globalAlpha = 1.0
  c.fillStyle = token("--photo-dark")
  c.fillRect(0, 0, view, view)
  c.fillStyle = token("--photo-light")
  for row in 0 ..< side:
    let y = view / 2 + float(row - edge) * up - up / 2
    if y < -up or y > view: continue
    var start = 0
    for col in 1 .. side:
      if col == side or shade[row * side + col] != shade[row * side + start]:
        let s = shade[row * side + start]
        if s > 0:
          c.globalAlpha = s
          c.fillRect(view / 2 + (float(start - edge) + float(row - edge) / 2 - 0.5) * pitch, y, float(col - start) * pitch + 0.3, up + 0.3)
        start = col

proc buttonOn(b: Element; on: bool) =
  if on: b.classList.add("app-on") else: b.classList.remove("app-on")
  b.setAttribute("aria-pressed", if on: "true" else: "false")

# ---- Packard's rule

const ruleEdge = 44

type RuleFigure = ref object
  root, facts: Element
  context: Context
  rule: Rule
  ice, far: Array
  steps: int
  growing: bool

proc show(g: RuleFigure) =
  g.context.paint(toFloats(astype(g.ice, dtFloat64).reshape([-1])), 2 * ruleEdge + 1, ruleEdge)
  let name = if g.rule.name.len > 0: g.rule.name else: "nothing"
  var text = "<span>freezes with <b>" & name & "</b> icy neighbours</span> <span>step <b>" & $g.steps & "</b></span> <span><b>" &
    $toInt(countNonzero(g.ice)) & "</b> tiles of ice</span>"
  if not g.rule[1]: text.add " <span>Without 1 nothing can start: around one tile of ice, every tile has one icy neighbour.</span>"
  g.facts.innerHTML = cstring(text)

proc restart(g: RuleFigure) =
  g.ice = seed(ruleEdge)
  g.steps = 0
  g.growing = g.rule[1]
  g.show()

proc tick(g: RuleFigure) =
  if not g.growing: return
  g.ice = grow(g.ice, g.rule)
  inc g.steps
  if reach(g.ice, g.far) >= ruleEdge - 2: g.growing = false
  g.show()

proc wire(g: RuleFigure; b: Element; n: int) =
  ## What a button does: a number goes in or out of the rule, and the crystal starts again.
  if n > 0: b.buttonOn(g.rule[n])
  b.addEventListener("click", proc (ev: Event) =
    if n > 0:
      g.rule[n] = not g.rule[n]
      b.buttonOn(g.rule[n])
    g.restart())

proc ruleFigure(root: Element) =
  let g = RuleFigure(root: root, rule: rule([1]), far: tilesFromMiddle(ruleEdge))
  var html = "<canvas class=\"app-sky\" role=\"img\" aria-label=\"A crystal grown by the chosen rule\"></canvas>" &
    "<p class=\"app-note\">A tile of air freezes when the number of its neighbours that are ice is one of these. Press a number to put it in or take it out.</p>" &
    "<div class=\"app-buttons\">"
  for n in 1 .. 6: html.add "<button type=\"button\" data-n=\"" & $n & "\">" & $n & "</button>"
  html.add "<button type=\"button\" class=\"app-back\" data-n=\"0\">grow it again</button></div><p class=\"app-facts\" aria-live=\"off\"></p>"
  root.innerHTML = cstring(html)
  g.context = canvasOf(root)
  g.facts = root.querySelector(".app-facts")
  for button in root.querySelectorAll("button"): g.wire(button, parseInt($button.getAttribute("data-n")))
  g.restart()
  discard window.setInterval(proc () = g.tick(), 90)

# ---- Gravner and Griffeath's model

const
  growEdge = 48
  tries = ["dendrite", "star", "dendrite_ends", "vapour_45", "melting_04", "primitive"]

type GrowFigure = ref object
  root, facts, what: Element
  context: Context
  s: Snowfake
  place: int
  vapour: float        ## the vapour at the start, which the reader may change
  running: bool

proc show(g: GrowFigure) =
  let side = 2 * growEdge + 1
  let ice = toFloats(where(g.s.attached, clip(0.45 + (g.s.ice - 0.9) * 0.9, 0.45, 1.0), g.s.vapour / g.vapour * 0.22).reshape([-1]))
  var shade = newSeq[float](ice.len)
  for i, x in ice: shade[i] = round(x * 16) / 16
  g.context.paint(shade, side, 2 * growEdge div 3 + 2)
  g.facts.innerHTML = cstring("<span>step <b>" & $g.s.steps & "</b></span> <span><b>" & $toInt(countNonzero(g.s.attached)) &
    "</b> tiles of crystal</span> <span>all the mass: <b>" & formatFloat(g.s.mass, ffDecimal, 6) & "</b></span>" &
    (if g.s.done: " <span>It has reached the window.</span>" else: ""))

proc restart(g: GrowFigure) =
  var n = recipe(tries[g.place]).n
  n.rho = g.vapour
  g.s = snowfake(n, growEdge)
  g.running = true
  let r = recipe(tries[g.place])
  g.what.innerHTML = cstring("<b>" & r.title & "</b><small>vapour " & formatFloat(g.vapour, ffDecimal, 2) &
    (if abs(g.vapour - r.n.rho) < 0.001: ", as in the paper" else: ", the paper has " & formatFloat(r.n.rho, ffDecimal, 2)) & "</small>")
  g.show()

proc tick(g: GrowFigure) =
  if not g.running: return
  let start = now()
  while now() - start < 40 and not g.s.done:
    for i in 1 .. 4: g.s.grow()
  if g.s.done or g.s.steps >= 60000: g.running = false
  g.show()

proc wire(g: GrowFigure; b: Element; what: string) =
  ## What a button does: another recipe, or more or less vapour, and the crystal starts again.
  b.addEventListener("click", proc (ev: Event) =
    case what
    of "before", "next":
      g.place = (g.place + (if what == "next": 1 else: tries.len - 1)) mod tries.len
      g.vapour = recipe(tries[g.place]).n.rho
    of "less": g.vapour = max(0.2, g.vapour - 0.02)
    of "more": g.vapour = min(0.9, g.vapour + 0.02)
    else: discard
    g.restart())

proc growFigure(root: Element) =
  let g = GrowFigure(root: root, place: 0, vapour: recipe(tries[0]).n.rho)
  root.innerHTML = cstring("<canvas class=\"app-sky\" role=\"img\" aria-label=\"A crystal growing in vapour\"></canvas>" &
    "<p class=\"app-note\">Pale is crystal, paler where it is thicker. The grey around it is vapour: it gets dark where the crystal has taken it.</p>" &
    "<div class=\"app-axes\"><div class=\"app-axis app-buttons\"><span class=\"app-axis-name\" data-part=\"what\"></span>" &
    "<button type=\"button\" class=\"app-step\" data-do=\"before\" aria-label=\"The recipe before\">◀</button>" &
    "<button type=\"button\" class=\"app-step\" data-do=\"next\" aria-label=\"The next recipe\">▶</button></div>" &
    "<div class=\"app-axis app-buttons\"><span class=\"app-axis-name\">vapour<small>how damp the air is at the start</small></span>" &
    "<button type=\"button\" class=\"app-step\" data-do=\"less\" aria-label=\"Less vapour\">−</button>" &
    "<button type=\"button\" class=\"app-step\" data-do=\"more\" aria-label=\"More vapour\">+</button></div></div>" &
    "<p class=\"app-facts\" aria-live=\"off\"></p>")
  g.context = canvasOf(root)
  g.facts = root.querySelector(".app-facts")
  g.what = root.querySelector("[data-part=\"what\"]")
  for button in root.querySelectorAll("button"): g.wire(button, $button.getAttribute("data-do"))
  g.restart()
  discard window.setInterval(proc () = g.tick(), 60)

proc main() =
  for root in document.querySelectorAll(".app[data-app=\"rule\"]"): ruleFigure(root)
  for root in document.querySelectorAll(".app[data-app=\"grow\"]"): growFigure(root)

# the script comes after the figures in the page, so they are there already
when isMainModule: main()
