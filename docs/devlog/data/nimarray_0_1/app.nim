## The snowflake to press of the post *nimarray 0.1*, compiled with `nim js` when the page is built:
## flake.nim on real arrays, in the reader's browser. The page calls `firstPanel` for what is shown before.
import std/strutils
import nimarray
import flake, picture

const
  longest = 24              ## letters in a name
  toUnlock = 3              ## crystals to grow before the snow is unlocked
  batch = 12                ## crystals in a batch of snow
  small = 24                ## cells from the middle to the edge of a crystal of the batch

func safe*(text: string): string =
  ## A name as it may stand in the page.
  text.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"), ("'", "&#39;"))

func facts*(f: Flake; name: string): string =
  "<span>the snowflake of <b>" & safe(name) & "</b></span> <span>step <b>" & $f.steps & "</b></span>"

proc panel*(f: Flake; name: string): string {.raises: ArrayError.} =
  func button(what, label: string; hidden = false): string =
    "<button type=\"button\" data-do=\"" & what & "\"" & (if hidden: " hidden" else: "") & ">" & label & "</button>"
  "<form class=\"app-buttons\"><input class=\"app-name\" type=\"text\" maxlength=\"" & $longest &
    "\" placeholder=\"your name, or anything\" aria-label=\"Your name, or any text\" autocomplete=\"off\" enterkeyhint=\"go\">" &
    "<button type=\"submit\">❄ grow</button></form>" &
    "<div class=\"app-drawing\">" & sky(ice(f), "A snow crystal with six arms") & "</div>" &
    "<p class=\"app-facts\">" & facts(f, name) & "</p>" &
    "<div class=\"app-buttons\">" & button("name:Nim", "Nim") & button("name:Nimony", "Nimony") &
    button("name:NumPy", "NumPy") & button("link", "copy its link") &
    button("batch", "❄ a batch of snow", hidden = true) & button("snow", "❄ let it snow", hidden = true) & "</div>" &
    "<p class=\"app-note\" data-part=\"hint\" hidden></p>"

proc firstPanel*(): string {.raises: ArrayError.} = panel(grown("nimarray"), "nimarray")

when defined(js) and isMainModule:
  import std/[dom, jsffi, random]

  proc encoded(s: cstring): cstring {.importjs: "encodeURIComponent(#)".}
  proc decoded(s: cstring): cstring {.importjs: "((s) => { try { return decodeURIComponent(s) } catch { return '' } })(#)".}
  proc now(): float {.importjs: "performance.now()".}
  proc calm(): bool {.importjs: "matchMedia('(prefers-reduced-motion: reduce)').matches".}
  proc copyText(text: cstring; done: proc ()) {.importjs: "navigator.clipboard.writeText(#).then(#, () => {})".}
  proc cut(s: cstring; n: int): cstring {.importjs: "Array.from(#).slice(0, #).join('')".}

  type Figure = ref object
    root: Element
    f: Flake
    name: string
    growing: bool
    grownHere: int            ## how many crystals the reader has grown
    waiting: seq[string]      ## the names of the small crystals still to grow
    little: Flake             ## the small crystal that is growing
    littleOn, snowing: bool
    names: int                ## how many small crystals had a name so far
    sky: Element              ## where the crystals fall
    falling: int

  proc fall(g: Figure; f: Flake; width: int; seconds: float) =
    ## A copy of a crystal falls down the page once.
    if g.falling >= 40: return
    let mask = "url(\"data:image/svg+xml," & $encoded(cstring(cutout(f))) & "\")"
    let one = document.createElement("span")
    one.setAttribute("style", cstring("width:" & $width & "px;height:" & $width & "px;left:" & $rand(2 .. 88) & "%;--sway:" &
      $rand(-60 .. 60) & "px;animation-duration:" & $seconds & "s;-webkit-mask-image:" & mask & ";mask-image:" & mask))
    one.addEventListener("animationend", proc (ev: Event) =
      one.remove()
      dec g.falling)
    g.sky.appendChild(one)
    inc g.falling

  proc show(g: Figure; what: string; shown = true) =
    let part = g.root.querySelector(cstring("[data-do=\"" & what & "\"]"))
    if shown: part.removeAttribute("hidden") else: part.setAttribute("hidden", "")

  proc hint(g: Figure; text: string) =
    let part = g.root.querySelector("[data-part=\"hint\"]")
    part.textContent = cstring(text)
    if text.len > 0: part.removeAttribute("hidden") else: part.setAttribute("hidden", "")

  proc finished(g: Figure) =
    ## The reader has grown a crystal: it falls, and the third one unlocks the snow.
    if calm(): return                    # a reader who asked for no motion gets none
    inc g.grownHere
    g.fall(g.f, 84, 11)
    let left = toUnlock - g.grownHere
    if left > 0: g.hint("There it goes. Grow " & $left & " more to unlock a batch of snow.")
    elif left == 0:
      g.show "batch"
      g.hint("Unlocked: a batch of snow, " & $batch & " new crystals and no two alike.")

  proc addName(g: Figure) =
    ## One more small crystal, with a name nobody typed.
    inc g.names
    g.waiting.add g.name & " " & $g.names

  proc growLittle(g: Figure) =
    ## The snow: small crystals grow out of sight, one after the other, and each falls when it is done.
    if not g.littleOn:
      if g.waiting.len == 0:
        if not g.snowing or g.falling >= 30: return
        g.addName()
      g.little = seedIn(weatherOf(g.waiting[0]), edge = small)
      g.waiting.delete(0)
      g.littleOn = true
    let started = now()
    while not g.little.done and now() - started < 20: g.little.grow()
    if g.little.done:
      g.littleOn = false
      g.fall(g.little, rand(26 .. 52), 8 + rand(5.0))
      if g.waiting.len == 0 and not g.snowing and g.root.querySelector("[data-do=\"snow\"]").hasAttribute("hidden"):
        g.show "snow"
        g.hint("Unlocked: let it snow, until you press it again.")

  proc render(g: Figure) =
    g.root.querySelector("[data-part=\"ice\"]").innerHTML = cstring(ice(g.f))
    g.root.querySelector(".app-facts").innerHTML = cstring(facts(g.f, g.name))

  proc start(g: Figure; name: cstring) =
    let name = ($cut(name, longest)).strip
    if name.len == 0: return
    g.name = name
    g.f = seedIn(weatherOf(name))
    g.growing = true
    g.render()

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
    if g.f.done: g.growing = false
    if g.f.done or not calm(): g.render()
    if g.f.done: g.finished()

  proc link(g: Figure): cstring =
    window.location.origin & window.location.pathname & "#flake=" & encoded(cstring(g.name))

  proc fromLink(g: Figure): bool =
    let hash = $window.location.hash
    if hash.startsWith("#flake="):
      g.start(decoded(cstring(hash["#flake=".len .. ^1])))
      result = true

  randomize()
  for root in document.querySelectorAll(".app[data-app=\"flake\"]"):
    let g = Figure(root: root, name: "nimarray")
    g.sky = document.createElement("div")
    g.sky.setAttribute("class", "snowfall")
    g.sky.setAttribute("aria-hidden", "true")
    document.body.appendChild(g.sky)
    let field = root.querySelector(".app-name")
    root.querySelector("form").addEventListener("submit", proc (ev: Event) =
      ev.preventDefault()
      field.blur()
      g.start(field.value))
    root.addEventListener("click", proc (ev: Event) =
      let target = Element(ev.target)
      if not target.hasAttribute("data-do"): return
      let what = $target.getAttribute("data-do")
      if what.startsWith("name:"): g.start(cstring(what["name:".len .. ^1]))
      elif what == "batch":
        for i in 1 .. batch: g.addName()
      elif what == "snow":
        g.snowing = not g.snowing
        target.textContent = if g.snowing: cstring"❄ stop the snow" else: cstring"❄ let it snow"
      elif what == "link":
        copyText(g.link, proc () = target.textContent = "copied")
        discard window.setTimeout(proc () = target.textContent = "copy its link", 2000))
    window.addEventListener("hashchange", proc (ev: Event) = discard g.fromLink())
    if g.fromLink(): root.scrollIntoView()
    discard window.setInterval(proc () = g.tick(), 45)
