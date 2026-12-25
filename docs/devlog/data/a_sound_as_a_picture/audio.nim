## The browser's loudspeaker for an array of samples between -1 and 1 (`nim js` only). Nothing
## here plays by itself: app.nim calls `play` when a button is pressed.
import std/dom
import nimarray

type
  AudioContext {.importc.} = ref object
  AudioBuffer {.importc.} = ref object
  AudioSource {.importc.} = ref object
  Samples {.importc.} = ref object

proc newAudioContext(): AudioContext {.importjs: "new (window.AudioContext || window.webkitAudioContext)()".}
proc resume(c: AudioContext) {.importjs: "#.resume()".}
proc now(c: AudioContext): float {.importjs: "#.currentTime".}
proc createBuffer(c: AudioContext; channels, length, rate: int): AudioBuffer {.importjs: "#.createBuffer(#, #, #)".}
proc channel(b: AudioBuffer; i: int): Samples {.importjs: "#.getChannelData(#)".}
proc put(s: Samples; i: int; v: float) {.importjs: "#[#] = #".}
proc source(c: AudioContext; b: AudioBuffer): AudioSource {.importjs: "Object.assign(#.createBufferSource(), {buffer: #})".}
proc toLoudspeaker(s: AudioSource; c: AudioContext) {.importjs: "#.connect(#.destination)".}
proc start(s: AudioSource) {.importjs: "#.start()".}
proc halt(s: AudioSource) {.importjs: "#.stop()".}

var
  context: AudioContext
  playing: AudioSource
  timer: Interval
  onEnd: proc ()

proc silence*() =
  ## Stops what is playing, if anything is.
  if playing == nil: return
  window.clearInterval(timer)
  playing.halt()
  playing = nil
  onEnd()

proc play*(sound: Array; rate: int; moved: proc (part: float); ended: proc ()) =
  ## Plays the sound once. `moved` hears how much of it has been played, from 0 to 1.
  silence()
  if context == nil: context = newAudioContext()
  context.resume()
  let samples = toFloats(sound)
  let buffer = context.createBuffer(1, samples.len, rate)
  let into = buffer.channel(0)
  for i in 0 ..< samples.len: into.put(i, samples[i])
  playing = context.source(buffer)
  playing.toLoudspeaker(context)
  playing.start()
  onEnd = ended
  let began = context.now
  let long = float(samples.len) / float(rate)
  timer = window.setInterval(proc () =
    let part = (context.now - began) / long
    if part >= 1: silence() else: moved(part), 30)
