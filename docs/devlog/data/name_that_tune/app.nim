## The boards to press of the post *Name that tune*, compiled with `nim js` when the page is built. It is nimarray in the browser: the
## tune, the hiss, the stars and the votes are computed there. A sound plays only when its button is pressed.
import std/[dom, strutils]
import nimarray
import ../a_sound_as_a_picture/audio
import tunes, shazam, telephone, boards

proc now(): int {.importjs: "(Date.now() % 1000000007)".}

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

proc mountListen(root: Element) =
  let sky = constellations($root.querySelector("[data-sky]").getAttribute("data-sky"))
  let lib = libraryOf(sky)
  let rng = randomState(now())
  var b = listen(5, 2, randomState(5))
  var last = -1
  # the buttons stay where they are while the votes move: only what is under them is written again
  root.innerHTML = "<div data-part=\"board\"></div>"
  let board = root.querySelector("[data-part]")
  proc render() = board.innerHTML = listenPanel(b, lib, sky).cstring
  proc hear(sound: Array) =
    silence()
    play(sound, rate, proc (part: float) =
      if b.bare: return
      b.heard = part * float(seconds)
      let tenth = int(b.heard * 4.0)
      if tenth != last:
        last = tenth
        render(), proc () =
      b.playing = false
      b.heard = float(seconds)
      render())
    b.playing = true
    if not b.bare: b.heard = 0.0
    render()
  # a finger that goes down on a button and up a moment later may find it written again: listen to the finger going down
  root.addEventListener("click", proc (ev: Event) =
    let target = Element(ev.target)
    let noise = target.attr("data-noise")
    if noise.len > 0 or target.attr("data-new").len > 0:
      let level = if noise.len > 0: parseInt(noise) else: b.noise
      let song = if noise.len > 0: b.song elif rng.randint(8) == 0: -1 else: rng.randint(songs.len)
      silence()
      b = listen(song, level, rng)
      hear(b.sound)
    elif target.attr("data-again").len > 0:
      let was = b.playing
      silence()
      if was: return
      b.bare = false
      hear(b.sound)
    elif target.attr("data-bare").len > 0:
      silence()
      b.bare = true
      hear(b.clean))
  render()

proc mountDial(root: Element) =
  let rng = randomState(now())
  var d = Dialled(strength: newSeq[float](7))
  proc render() = root.innerHTML = dialPanel(d).cstring
  proc hear(sound: Array) =
    # a moment of silence first: a phone may lose the start of a sound
    play(concat([zeros(pressed), sound]), rate, proc (part: float) = discard, proc () = discard)
  root.addEventListener("click", proc (ev: Event) =
    let target = Element(ev.target)
    let (key, hiss) = (target.attr("data-key"), target.attr("data-hiss"))
    if key.len > 0: hear(d.press(key[0], rng))
    elif target.attr("data-number").len > 0:
      hear(d.aloud(d.keys, rng))
      return
    elif hiss.len > 0:
      d = Dialled(noise: parseInt(hiss), strength: newSeq[float](7))
    else: return
    render())
  render()

# the script comes after the figures in the page, so they are there already
for root in document.querySelectorAll(".app[data-app]"):
  case $root.getAttribute("data-app")
  of "listen": mountListen(root)
  of "dial": mountDial(root)
  else: discard
