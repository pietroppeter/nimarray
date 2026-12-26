## What a phone feels, for a page: which way things fall in it, how hard, and how fast it turns. JavaScript only.
import std/[dom, math]

type
  Motion {.importc: "DeviceMotionEvent".} = ref object of Event
  Feel* = ref object
    pull*, turning*: array[3, float]   ## the sum of the readings since `take`: x to the right of the screen, y up, z to the reader
    count: int
    last: tuple[pull, turning: array[3, float]]
    ever*: bool                        ## whether a reading ever came

proc canFeel*(): bool {.importjs: "('DeviceMotionEvent' in window && navigator.maxTouchPoints > 0 && (() => true)(@))".}
proc mustAsk(): bool {.importjs: "((() => typeof DeviceMotionEvent.requestPermission == 'function')(@))".}
proc isApple(): bool {.importjs: "((() => CSS.supports('-webkit-touch-callout', 'none'))(@))".}
proc ask(yes, no: proc ()) {.importjs: "DeviceMotionEvent.requestPermission().then(a => a == 'granted' ? (#)() : (#)(), () => {})".}
proc heavy(m: Motion; axis: cstring): float {.importjs: "((#.accelerationIncludingGravity || {})[#] || 0)".}
proc turns(m: Motion; axis: cstring): float {.importjs: "((#.rotationRate || {})[#] || 0)".}
proc known(m: Motion): bool {.importjs: "(#.accelerationIncludingGravity?.x != null)".}
proc screenTurned(): float {.importjs: "((window.orientation ?? screen.orientation?.angle ?? 0) * Math.PI / 180 + (() => 0)(@))".}

proc toScreen(v: array[3, float]): array[3, float] =
  ## The axes of a phone stay with the phone; the page turns when the phone lies on its side. The angle is 90 when the phone was turned
  ## to the left.
  let a = screenTurned()
  [v[0] * cos(a) - v[1] * sin(a), v[0] * sin(a) + v[1] * cos(a), v[2]]

proc listen*(f: Feel; refused: proc ()) =
  ## Starts to feel. On an iPhone the page has to ask, and only from a press.
  # the specification counts the push of the hand that holds the phone, so gravity points up; an iPhone counts the pull, so it points
  # down (WebKit adds CoreMotion's gravity as it is). Who must ask does not tell them apart, because Chromium is getting the question
  # too; a rule of style that only WebKit on a phone knows does
  let toPull = if isApple(): 1.0 / 9.80665 else: -1.0 / 9.80665
  proc begin() =
    window.addEventListener("devicemotion", proc (ev: Event) =
      let m = Motion(ev)
      if not m.known: return
      f.ever = true
      let pull = toScreen([m.heavy("x") * toPull, m.heavy("y") * toPull, m.heavy("z") * toPull])
      # degrees a second about x, y and z are called alpha, beta and gamma here
      let turning = toScreen([m.turns("alpha") * PI / 180.0, m.turns("beta") * PI / 180.0, m.turns("gamma") * PI / 180.0])
      for k in 0 .. 2:
        f.pull[k] += pull[k]
        f.turning[k] += turning[k]
      f.count += 1)
  if mustAsk(): ask(begin, refused) else: begin()

proc take*(f: Feel): tuple[pull, turning: array[3, float]] =
  ## The mean of what was felt since the last time, or the last if nothing new came.
  if f.count > 0:
    for k in 0 .. 2:
      f.last.pull[k] = f.pull[k] / float(f.count)
      f.last.turning[k] = f.turning[k] / float(f.count)
      f.pull[k] = 0.0
      f.turning[k] = 0.0
    f.count = 0
  f.last
