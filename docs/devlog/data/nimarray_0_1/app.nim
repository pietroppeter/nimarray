## The snowflake to press of the post *nimarray 0.1*, compiled with `nim js` when the page is built:
## flake.nim and snowfall.nim on real arrays, in the reader's browser. states.nim says what comes after what.
## The page calls `firstPanel` for what is shown before.
import std/strutils
import nimarray
import flake, picture, snowfall, states

const
  longest = 24              ## letters in a text
  batch = 12                ## crystals in a batch of snow
  small = 24                ## cells from the middle to the edge of a crystal of the snow
  invite = "Grow at least three, and compare them."

func safe*(text: string): string =
  ## A text as it may stand in the page.
  text.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"), ("'", "&#39;"))

func facts*(f: Flake; name: string): string =
  "<span>the snowflake of <b>" & safe(name) & "</b></span> <span>step <b>" & $f.steps & "</b></span>"

proc panel*(f: Flake; name: string): string {.raises: ArrayError.} =
  func button(what, label: string): string =
    "<button type=\"button\" data-do=\"" & what & "\" hidden>" & label & "</button>"
  "<p class=\"app-title\">A snowflake generating app</p>" &
    "<p class=\"app-note\"><b>Every snowflake is unique</b>, and in 2005 the mathematician Clifford Reiter found a small model that grows one like " &
    "nature does: a floor of tiles, damp air, and two rules. Real snowflakes differ because each falls through its own weather. Here the weather is " &
    "drawn from a text. Write your name, or anything you like, press <i>grow</i>, and watch the crystal that belongs to it. The same text always " &
    "grows the same one.</p>" &
    "<p class=\"app-note\">It is nimarray that grows it: Nim, compiled to JavaScript, running in this page.</p>" &
    "<form class=\"app-buttons\"><span class=\"app-field\"><input class=\"app-name\" type=\"text\" maxlength=\"" & $longest &
    "\" placeholder=\"your name, or anything\" aria-label=\"Your name, or any text\" autocomplete=\"off\" enterkeyhint=\"go\">" &
    "<button type=\"button\" class=\"app-clear\" data-do=\"clear\" aria-label=\"Clear the text\" hidden>×</button></span>" &
    "<button type=\"submit\">❄ grow</button></form>" &
    "<div class=\"app-drawing\">" & sky(ice(f), "A snow crystal with six arms") & "</div>" &
    "<p class=\"app-facts\">" & facts(f, name) & "</p>" &
    "<div class=\"app-flakes\" data-part=\"grown\"></div>" &
    "<p class=\"app-note\" data-part=\"hint\" aria-live=\"polite\">" & invite & "</p>" &
    "<div class=\"app-buttons\">" & button("batch", "❄ a batch of snow") & button("snow", "❄ let it snow") &
    button("stop", "stop") & button("behind", "move it to the background") & button("front", "bring it to the front") & "</div>" &
    "<p class=\"app-facts\" data-part=\"count\"></p>"

proc firstPanel*(): string {.raises: ArrayError.} = panel(grown("nimarray"), "nimarray")

when defined(js) and isMainModule:
  import std/[dom, random]
  import counter

  proc encoded(s: cstring): cstring {.importjs: "encodeURIComponent(#)".}
  proc now(): float {.importjs: "performance.now()".}
  proc calm(): bool {.importjs: "matchMedia('(prefers-reduced-motion: reduce)').matches".}
  proc cut(s: cstring; n: int): cstring {.importjs: "Array.from(#).slice(0, #).join('')".}

  type Figure = ref object
    root, sky: Element         ## the figure, and the layer where the flakes fall
    state: State
    first, firstFacts: cstring ## what the figure showed when the page was opened
    f: Flake                   ## the crystal that grows in the figure
    name: string
    growing: bool
    next: seq[string]          ## the texts sent while a crystal was growing
    counted: float             ## the operations the figure last showed
    names: seq[string]         ## the texts grown since the start
    waiting: seq[string]       ## the texts of the small crystals still to grow
    little: Flake              ## the small crystal that grows out of sight
    littleOn: bool
    made: int                  ## how many small crystals had a text so far
    snow: Snow
    flakes: seq[Element]       ## one for each flake of `snow`
    last: float                ## when the snow last moved

  proc part(g: Figure; name: string): Element = g.root.querySelector(cstring("[data-part=\"" & name & "\"]"))

  proc maskOf(f: Flake): string =
    let mask = "url(\"data:image/svg+xml," & $encoded(cstring(cutout(f))) & "\")"
    "-webkit-mask-image:" & mask & ";mask-image:" & mask

  proc show(what: Element; shown: bool) =
    if shown: what.removeAttribute("hidden") else: what.setAttribute("hidden", "")

  # ---- the state, and what it shows

  proc update(g: Figure) =
    let snowing = g.state in {stSnow, stBehind}
    for (what, shown) in [("batch", g.state in {stThree, stReady}), ("snow", g.state == stReady), ("stop", snowing),
                          ("behind", g.state == stSnow), ("front", g.state == stBehind)]:
      g.root.querySelector(cstring("[data-do=\"" & what & "\"]")).show(shown)
    g.root.querySelector("form").show(not snowing)
    g.sky.setAttribute("class", if g.state == stBehind: "snowfall behind" else: "snowfall")
    g.part("hint").textContent = case g.state
      of stNone: cstring(invite)
      of stOne: cstring"Two more, with other texts."
      of stTwo: cstring"One more."
      of stThree: cstring"No two alike. Now you can make a batch of snow."
      of stReady: cstring"Twelve more are on their way, one by one. You can let it snow."
      of stSnow, stBehind: cstring""

  proc clear(g: Figure) =
    InputElement(g.root.querySelector(".app-name")).value = ""
    g.root.querySelector(".app-clear").show(false)

  proc happens(g: Figure; event: Happening) =
    if not g.state.can(event): return
    g.state = g.state.after(event)
    case event
    of evBatch:
      for i in 1 .. batch:
        inc g.made
        g.waiting.add g.name & " " & $g.made
    of evStop:                 # the start again; what is in the air still lands
      g.names.setLen 0
      g.waiting.setLen 0
      g.next.setLen 0
      g.littleOn = false
      g.growing = false
      g.name = "nimarray"
      g.part("grown").innerHTML = ""
      g.part("ice").innerHTML = g.first
      g.root.querySelector(".app-facts").innerHTML = g.firstFacts
      g.clear()
    else: discard
    g.update()

  # ---- the snow

  proc letFall(g: Figure; f: Flake; near: float) =
    if g.flakes.len >= 40: return
    if calm() and g.state < stReady: return      # for who asks for less motion, nothing falls until a button is pressed
    let width = int(12 + 48 * near)
    let one = document.createElement("span")
    one.setAttribute("style", cstring("width:" & $width & "px;height:" & $width & "px;opacity:" & $(0.4 + 0.5 * min(near, 1.0)) & ";" & maskOf(f)))
    g.snow.drop(rand(float(window.innerWidth) - float(width)), -float(width) - 10, near, rand(1.0))
    g.sky.appendChild(one)
    g.flakes.add one

  proc moveSnow(g: Figure; at: float) =
    ## One picture of the snow: the arrays move, then each flake goes where they say.
    let seconds = min(at - g.last, 50.0) / 1000
    g.last = at
    if g.flakes.len == 0: return
    g.snow.fall(seconds)
    let (x, y, tilt, turned) = (toFloats(g.snow.x), toFloats(g.snow.y), toFloats(g.snow.tilt), toFloats(g.snow.turned))
    var still = newSeq[bool](x.len)
    var left: seq[Element]
    for i, one in g.flakes:
      still[i] = y[i] < float(window.innerHeight) + 10
      if still[i]:
        one.style.transform = cstring("translate3d(" & $x[i] & "px," & $y[i] & "px,0) perspective(300px) rotateY(" & $tilt[i] &
          "deg) rotateX(" & $(tilt[i] * 0.6) & "deg) rotate(" & $turned[i] & "deg)")
        left.add one
      else: one.remove()
    if left.len < x.len:
      g.snow.keep(still)
      g.flakes = left

  proc growLittle(g: Figure) =
    ## The small crystals grow out of sight, one after the other, and each falls when it is done.
    if not g.littleOn:
      if g.waiting.len == 0:
        if g.state notin {stSnow, stBehind} or g.flakes.len >= 30: return
        inc g.made
        g.waiting.add g.name & " " & $g.made
      g.little = seedIn(weatherOf(g.waiting[0]), bkCounter, edge = small)
      g.waiting.delete(0)
      g.littleOn = true
    let started = now()
    while not g.little.done and now() - started < 8: g.little.grow()
    if g.little.done:
      g.littleOn = false
      g.letFall(g.little, 0.3 + rand(0.5))

  # ---- the crystal of the figure

  proc render(g: Figure) =
    g.part("ice").innerHTML = cstring(ice(g.f))
    g.root.querySelector(".app-facts").innerHTML = cstring(facts(g.f, g.name))

  proc start(g: Figure; text: cstring) =
    let name = ($cut(text, longest)).strip
    if name.len == 0: return
    if g.growing:
      if name != g.name and name notin g.next:
        g.next.add name
        g.part("hint").textContent = cstring(name & " grows next.")
      return
    g.name = name
    g.f = seedIn(weatherOf(name), bkCounter)
    g.growing = true
    g.render()

  proc finished(g: Figure) =
    ## A copy of the crystal falls, and a new one gets its place in the row, with its text.
    g.letFall(g.f, 1.4)
    if g.name in g.names:
      g.part("hint").textContent = "You have that one already. Try another text."
      return
    g.names.add g.name
    let one = document.createElement("figure")
    one.innerHTML = cstring("<span><i style='" & maskOf(g.f).replace("'", "%27") & "'></i></span><figcaption>" & safe(g.name) & "</figcaption>")
    g.part("grown").appendChild(one)
    g.happens evGrown

  proc tick(g: Figure) =
    ## Grows for a few milliseconds, then draws: every browser keeps up at its own pace.
    if not g.growing:
      g.growLittle()
      return
    let started = now()
    var steps = 0
    while not g.f.done and steps < 9 and now() - started < 30:
      g.f.grow()
      inc steps
    if g.f.done or not calm(): g.render()
    if g.f.done:
      g.growing = false
      g.finished()
      if g.next.len > 0:
        let name = g.next[0]
        g.next.delete(0)
        g.start(cstring(name))

  # ---- the counter

  proc big(x: float): string =
    ## A count in words: it grows by millions.
    if x < 1e6: insertSep($int(x), ',')
    elif x < 1e9: formatFloat(x / 1e6, ffDecimal, 0) & " million"
    else: formatFloat(x / 1e9, ffDecimal, 1) & " billion"

  proc count(g: Figure) =
    if operations == g.counted: return
    g.counted = operations
    g.part("count").innerHTML = cstring("<span><b>" & big(operations) & "</b> array operations</span> <span><b>" & big(calculations) & "</b> calculations</span>")

  randomize()
  for root in document.querySelectorAll(".app[data-app=\"flake\"]"):
    let g = Figure(root: root, name: "nimarray", snow: calmAir(rand(100000), bkCounter))
    g.first = g.part("ice").innerHTML
    g.firstFacts = root.querySelector(".app-facts").innerHTML
    g.sky = document.createElement("div")
    g.sky.setAttribute("aria-hidden", "true")
    document.body.appendChild(g.sky)
    g.update()
    let field = root.querySelector(".app-name")
    field.addEventListener("input", proc (ev: Event) = root.querySelector(".app-clear").show(field.value.len > 0))
    root.querySelector("form").addEventListener("submit", proc (ev: Event) =
      ev.preventDefault()
      field.blur()
      g.start(field.value))
    root.addEventListener("click", proc (ev: Event) =
      let target = Element(ev.target)
      if not target.hasAttribute("data-do"): return
      case $target.getAttribute("data-do")
      of "batch": g.happens evBatch
      of "snow": g.happens evSnow
      of "behind": g.happens evBehind
      of "front": g.happens evFront
      of "stop": g.happens evStop
      of "clear":
        g.clear()
        field.focus()
      else: discard)
    discard window.setInterval(proc () = g.tick(), 45)
    discard window.setInterval(proc () = g.count(), 250)
    proc frame(at: float) =
      g.moveSnow(at)
      discard window.requestAnimationFrame(frame)
    discard window.requestAnimationFrame(frame)
