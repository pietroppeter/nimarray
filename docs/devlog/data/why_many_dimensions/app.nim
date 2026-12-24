## The figures to press of the post *Why so many dimensions?*, compiled with `nim js` when
## the page is built. Each `<div class="app" data-app="...">` of the page is filled by
## panels.nim, the same code that made the figure as the page shows it before a press; this
## file only keeps what was pressed, and plays the sound.
import std/[dom, strutils]
import nd, scenes, slicer, panels

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

# ------------------------------------------------------------------------------ the picture
type PictureApp = ref object
  root: Element
  sheet: Sheet
  sel: int

proc mountPicture(root: Element) =
  let app = PictureApp(root: root, sheet: shColour, sel: -1)
  root.addEventListener("click", proc (ev: Event) =
    let sheet = Element(ev.target).attr("data-sheet")
    let tile = Element(ev.target).attr("data-i")
    if sheet.len > 0: app.sheet = Sheet(parseInt(sheet))
    elif tile.len > 0: app.sel = (if app.sel == parseInt(tile): -1 else: parseInt(tile))
    else: return
    app.root.innerHTML = picturePanel(app.sheet, app.sel).cstring)
  root.innerHTML = picturePanel(app.sheet, app.sel).cstring

# ---------------------------------------------------------------- an array, a choice an axis
type SlicerApp = ref object
  root: Element
  scene: Scene
  choice: seq[int]
  last: seq[int]      ## the step each axis was at when it was last chosen
  timer: Interval     ## runs while the frames play, nil otherwise

proc render(app: SlicerApp) =
  app.root.innerHTML = slicerPanel(app.scene, app.choice, app.timer != nil).cstring

proc stop(app: SlicerApp) =
  if app.timer != nil:
    window.clearInterval(app.timer)
    app.timer = nil

proc step(app: SlicerApp; axis, by: int) =
  ## The next or the previous step of an axis, going round at the ends.
  let n = app.scene.a.shape[axis]
  if app.choice[axis] == all: app.choice[axis] = app.last[axis]
  else: app.choice[axis] = (app.choice[axis] + by + n) mod n
  app.last[axis] = app.choice[axis]

proc mountSlicer(root: Element; scene: Scene) =
  let app = SlicerApp(root: root, scene: scene)
  for axis in 0 ..< scene.a.shape.len:
    app.choice.add all
    app.last.add 0
  root.addEventListener("click", proc (ev: Event) =
    let what = Element(ev.target).attr("data-do")
    let axisText = Element(ev.target).attr("data-axis")
    if what == "play":
      if app.timer != nil: app.stop()
      else:
        if app.choice[0] == all: app.step(0, 0)
        app.timer = window.setInterval(proc () =
          app.step(0, 1)
          app.render(), 350)
    elif what.len > 0 and axisText.len > 0:
      let axis = parseInt(axisText)
      if axis == 0: app.stop()
      if what == "all": app.choice[axis] = all
      elif what == "less": app.step(axis, -1)
      elif what == "more": app.step(axis, 1)
    else: return
    app.render())
  app.render()

# -------------------------------------------------------------------------------- the sound
# The browser's own loudspeaker: a buffer of numbers from -1 to 1 for each channel, and a
# source that plays it once.
type
  AudioContext {.importc.} = ref object
  AudioBuffer {.importc.} = ref object
  AudioSource {.importc.} = ref object
  Samples {.importc.} = ref object

proc newAudioContext(): AudioContext {.importjs: "new (window.AudioContext || window.webkitAudioContext)()".}
proc resume(c: AudioContext) {.importjs: "#.resume()".}
proc createBuffer(c: AudioContext; channels, length, rate: int): AudioBuffer {.importjs: "#.createBuffer(#, #, #)".}
proc channel(b: AudioBuffer; i: int): Samples {.importjs: "#.getChannelData(#)".}
proc put(s: Samples; i: int; v: float) {.importjs: "#[#] = #".}
proc source(c: AudioContext; b: AudioBuffer): AudioSource {.importjs: "Object.assign(#.createBufferSource(), {buffer: #})".}
proc toLoudspeaker(s: AudioSource; c: AudioContext) {.importjs: "#.connect(#.destination)".}
proc start(s: AudioSource) {.importjs: "#.start()".}
proc halt(s: AudioSource) {.importjs: "#.stop()".}

type SoundApp = ref object
  root: Element
  sound: Toy
  take: Take
  context: AudioContext
  playing: AudioSource

proc play(app: SoundApp; part: Toy) =
  ## Hands the part to the loudspeaker: a sample from -32768 to 32767 becomes -1 to 1.
  if app.context == nil: app.context = newAudioContext()
  app.context.resume()
  if app.playing != nil: app.playing.halt()
  let channels = if part.shape.len == 2: part.shape[1] else: 1
  let buffer = app.context.createBuffer(channels, part.shape[0], rate)
  for c in 0 ..< channels:
    let one = if part.shape.len == 2: part.pick(1, c) else: part
    let samples = buffer.channel(c)
    var where = one.offset
    for i in 0 ..< one.shape[0]:
      samples.put(i, one.buffer.items[where] / 32768)
      where = where + one.strides[0]
  app.playing = app.context.source(buffer)
  app.playing.toLoudspeaker(app.context)
  app.playing.start()

proc mountSound(root: Element) =
  let app = SoundApp(root: root, sound: tune(), take: tkBoth)
  root.addEventListener("click", proc (ev: Event) =
    let take = Element(ev.target).attr("data-take")
    if take.len == 0: return
    app.take = Take(parseInt(take))
    try: app.play(app.sound.takeOf(app.take))
    except CatchableError: discard   # a page that may not play sound still shows the part
    app.root.innerHTML = soundPanel(app.sound, app.take, true).cstring)
  root.innerHTML = soundPanel(app.sound, app.take).cstring

proc main() =
  for root in document.querySelectorAll(".app[data-app]"):
    case $root.getAttribute("data-app")
    of "picture": mountPicture(root)
    of "clip": mountSlicer(root, clipScene())
    of "valley": mountSlicer(root, weatherScene())
    of "sound": mountSound(root)
    else: discard

# the script comes after the figures in the page, so they are there already
main()
