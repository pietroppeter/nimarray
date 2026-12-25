## The snowflake to press of the post *nimarray 0.1*, compiled with `nim js` when the page is built:
## flake.nim on real arrays, in the reader's browser. The page calls `firstPanel` for what is shown before.
import std/strutils
import nimarray
import flake, picture

const longest = 24          ## letters in a name

func safe*(text: string): string =
  ## A name as it may stand in the page.
  text.multiReplace(("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"), ("'", "&#39;"))

func facts*(f: Flake; name: string): string =
  "<span>the snowflake of <b>" & safe(name) & "</b></span> <span>step <b>" & $f.steps & "</b></span>"

proc panel*(f: Flake; name: string): string {.raises: ArrayError.} =
  func button(what, label: string): string =
    "<button type=\"button\" data-do=\"" & what & "\">" & label & "</button>"
  "<form class=\"app-buttons\"><input class=\"app-name\" type=\"text\" maxlength=\"" & $longest &
    "\" placeholder=\"your name\" aria-label=\"Your name\" autocomplete=\"off\" enterkeyhint=\"go\">" &
    "<button type=\"submit\">❄ grow</button></form>" &
    "<div class=\"app-drawing\">" & sky(ice(f), "A snow crystal with six arms") & "</div>" &
    "<p class=\"app-facts\">" & facts(f, name) & "</p>" &
    "<div class=\"app-buttons\">" & button("name:Nim", "Nim") & button("name:Nimony", "Nimony") &
    button("name:NumPy", "NumPy") & button("link", "copy its link") & "</div>"

proc firstPanel*(): string {.raises: ArrayError.} = panel(grown("nimarray"), "nimarray")

when defined(js) and isMainModule:
  import std/[dom, jsffi]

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
    if not g.growing: return
    let started = now()
    var steps = 0
    while not g.f.done and steps < 9 and now() - started < 30:
      g.f.grow()
      inc steps
    if g.f.done: g.growing = false
    if g.f.done or not calm(): g.render()

  proc link(g: Figure): cstring =
    window.location.origin & window.location.pathname & "#flake=" & encoded(cstring(g.name))

  proc fromLink(g: Figure): bool =
    let hash = $window.location.hash
    if hash.startsWith("#flake="):
      g.start(decoded(cstring(hash["#flake=".len .. ^1])))
      result = true

  for root in document.querySelectorAll(".app[data-app=\"flake\"]"):
    let g = Figure(root: root, name: "nimarray")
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
      elif what == "link":
        copyText(g.link, proc () = target.textContent = "copied")
        discard window.setTimeout(proc () = target.textContent = "copy its link", 2000))
    window.addEventListener("hashchange", proc (ev: Event) = discard g.fromLink())
    if g.fromLink(): root.scrollIntoView()
    discard window.setInterval(proc () = g.tick(), 45)
