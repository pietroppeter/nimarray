## The product to step through of the post *A matrix product that fits the cache*, compiled with `nim js` when the page is
## built. The page calls `firstPanel` too, for what is shown before the script runs.
import toy, board

type Player* = object
  m*: Machine
  playing*: bool

const notes: array[Way, string] = [
  "Each number of z is a row of x times a column of y. Going down the column of y, every step lands in another line.",
  "One number of x at a time, times a whole row of y. Four neighbours come with one fetch, but z is read and written at every step.",
  "Eight numbers of z at once. They stay in the registers for eight steps, and each step makes eight multiplications."]

proc fresh*(way: Way): Player = Player(m: start(way))

proc choose*(p: var Player; what: string) =
  ## What a button does.
  case what
  of "way0", "way1", "way2": p = fresh(Way(ord(what[3]) - ord('0')))
  of "play":
    if p.m.at >= p.m.moments.len: p = fresh(p.m.way)
    p.playing = not p.playing
  of "one":
    p.playing = false
    p.m.step()
  of "end":
    p.playing = false
    p.m.toEnd()
  of "again": p = fresh(p.m.way)
  else: discard

proc turn*(p: var Player) =
  p.m.step()
  if p.m.at >= p.m.moments.len: p.playing = false

proc facts*(p: Player): string =
  "<span>multiplications <b>" & $p.m.products & "</b> of 512</span> <span>steps <b>" & $p.m.at &
    "</b></span> <span>lines fetched <b>" & $p.m.fetched & "</b></span>"

proc note*(p: Player): string =
  if p.m.at < p.m.moments.len: notes[p.m.way]
  else: "Done: " & $p.m.fetched & " lines fetched, in " & $p.m.at & " steps."

proc buttons*(p: Player): string =
  proc button(what, label: string; on = false): string =
    "<button type=\"button\" data-do=\"" & what & "\"" & (if on: " class=\"app-on\" aria-pressed=\"true\"" else: "") & ">" & label & "</button>"
  proc row(inside: string): string = "<div class=\"app-buttons\">" & inside & "</div>"
  row(button("way0", "definition", p.m.way == wDefinition) & button("way1", "by rows", p.m.way == wRows) &
      button("way2", "in tiles", p.m.way == wTiles)) &
    row(button("play", if p.playing: "◼ stop" else: "▶ play", p.playing) & button("one", "step") & button("end", "to the end") &
        button("again", "again"))

proc panel*(p: Player): string =
  "<p class=\"app-facts\">" & p.facts & "</p><div class=\"app-drawing\">" & board(p.m) & "</div><p class=\"app-note\">" & p.note &
    "</p><div data-part=\"buttons\">" & p.buttons & "</div>"

proc firstPanel*(): string =
  ## A few steps in, so that the picture shows something before it is touched.
  var p = fresh(wDefinition)
  for k in 1 .. 5: p.m.step()
  p.panel

when defined(js) and isMainModule:
  import std/dom

  type Figure = ref object
    root: Element
    p: Player

  proc render(f: Figure) =
    ## The buttons are written again only when pressed: one replaced between the finger's down and up is never pressed.
    f.root.querySelector(".app-facts").innerHTML = cstring(f.p.facts)
    f.root.querySelector(".app-drawing").innerHTML = cstring(board(f.p.m))
    f.root.querySelector(".app-note").innerHTML = cstring(f.p.note)

  proc renderButtons(f: Figure) = f.root.querySelector("[data-part=\"buttons\"]").innerHTML = cstring(f.p.buttons)

  proc run(root: Element) =
    let f = Figure(root: root, p: fresh(wDefinition))
    for k in 1 .. 5: f.p.m.step()
    root.innerHTML = cstring(f.p.panel)
    root.addEventListener("click", proc (ev: Event) =
      let target = Element(ev.target)
      if target.hasAttribute("data-do"):
        f.p.choose($target.getAttribute("data-do"))
        f.render()
        f.renderButtons())
    discard window.setInterval(proc () =
      if f.p.playing:
        f.p.turn()
        f.render()
        if not f.p.playing: f.renderButtons(), 110)

  for root in document.querySelectorAll(".app[data-app=\"product\"]"): run(root)
