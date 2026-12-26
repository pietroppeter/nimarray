## The browser's loudspeaker for rows of samples between -1 and 1 (`nim js` only): the one way every page of this site makes a sound.
## The samples are written as a WAV file in memory, which an audio element plays. Web Audio, the other way, stayed silent on an iPhone
## (Claude's app, iOS 18.7, 26 December 2026) with its clock running and no error; the audio element was heard.
## Nothing here plays by itself: a page calls `playSamples` when a button is pressed.
import std/dom

type
  Speaker {.importc.} = ref object
  Bytes {.importc.} = ref object

proc newSpeaker(): Speaker {.importjs: "new Audio()".}
proc newBytes(n: int): Bytes {.importjs: "new DataView(new ArrayBuffer(#))".}
proc put8(b: Bytes; at, v: int) {.importjs: "#.setUint8(#, #)".}
proc put16(b: Bytes; at, v: int) {.importjs: "#.setInt16(#, #, true)".}
proc put32(b: Bytes; at, v: int) {.importjs: "#.setUint32(#, #, true)".}
proc link(b: Bytes): cstring {.importjs: "URL.createObjectURL(new Blob([#.buffer], {type: 'audio/wav'}))".}
proc forget(link: cstring) {.importjs: "URL.revokeObjectURL(#)".}
proc load(s: Speaker; link: cstring) {.importjs: "#.src = #".}
proc start(s: Speaker; refused: proc ()) {.importjs: "#.play().catch(#)".}
proc pause(s: Speaker) {.importjs: "#.pause()".}
proc over(s: Speaker): bool {.importjs: "#.ended".}
proc now(s: Speaker): float {.importjs: "#.currentTime".}

proc wav(channels: seq[seq[float]]; rate: int): Bytes =
  ## A WAV file: a header of 44 bytes, then for each moment a sample of 16 bits for each channel.
  let (wide, long) = (2 * channels.len, channels[0].len)
  result = newBytes(44 + wide * long)
  for (at, word) in [(0, "RIFF"), (8, "WAVE"), (12, "fmt "), (36, "data")]:
    for k, letter in word: result.put8(at + k, ord(letter))
  result.put32(4, 36 + wide * long)
  result.put32(16, 16)
  result.put16(20, 1)                       # plain samples, not compressed
  result.put16(22, channels.len)
  result.put32(24, rate)
  result.put32(28, rate * wide)
  result.put16(32, wide)
  result.put16(34, 16)
  result.put32(40, wide * long)
  for c in 0 ..< channels.len:
    for i in 0 ..< long:
      result.put16(44 + wide * i + 2 * c, int(32767 * max(-1.0, min(1.0, channels[c][i]))))

var
  speaker: Speaker       ## one for the page: a phone that let it play once lets it play again
  address = cstring""
  playing = false
  turn = 0
  timer: Interval
  onEnd: proc ()

proc silence*() =
  ## Stops what is playing, if anything is.
  if not playing: return
  playing = false
  window.clearInterval(timer)
  speaker.pause()
  onEnd()

proc playSamples*(channels: seq[seq[float]]; rate: int; moved: proc (part: float); ended: proc ()) =
  ## Plays the sound once, a row of samples for each channel. `moved` hears how much of it has been heard, from 0 to 1.
  silence()
  if speaker == nil: speaker = newSpeaker()
  if address.len > 0: forget(address)
  address = wav(channels, rate).link
  speaker.load(address)
  onEnd = ended
  playing = true
  inc turn
  let mine = turn
  speaker.start(proc () =
    if mine == turn: silence())            # the browser refused: the page goes back to rest
  let long = float(channels[0].len) / float(rate)
  timer = window.setInterval(proc () =
    if speaker.over: silence() else: moved(min(1.0, speaker.now / long)), 30)
