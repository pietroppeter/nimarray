## The three interactive figures of the post *Not a number, a biography*, compiled with `nim js` when the page is built: a
## float of 8 bits to flip (tiny.nim), a NaN to put in the way of a sort (wall.nim), and the GPU of the reader's own phone or
## computer, asked about a NaN (customs.nim).
import std/[dom, asyncjs, strutils]
import narry
import tiny, wall, customs
import ../a_right_answer_in_float32/browser

proc number(node: Element; name: cstring): int =
  ## The number in the attribute `name` of the element or of the nearest one around it, or -1.
  var e = node
  while e != nil and e != document.documentElement:
    if e.hasAttribute(name): return parseInt($e.getAttribute(name))
    e = Element(e.parentNode)
  -1

proc copyText(s: cstring) {.importjs: "navigator.clipboard.writeText(#)".}

proc drawn(root: Element; svg: string) =
  root.querySelector(".app-drawing").innerHTML = svg.cstring

for r in document.querySelectorAll(".app[data-app=\"tiny\"]"):
  let root = r
  var byte = 0b0_1111_100
  root.addEventListener("click", proc (ev: Event) =
    let i = Element(ev.target).number("data-i")
    if i >= 1000: byte = byte xor (1 shl (i - 1000))
    elif i >= 0: byte = i
    if i >= 0: root.drawn(drawTiny(byte)))

for r in document.querySelectorAll(".app[data-app=\"wall\"]"):
  let root = r
  root.addEventListener("click", proc (ev: Event) =
    let i = Element(ev.target).number("data-i")
    if i >= 0:
      try: root.drawn(drawWall(i))
      except ArrayError: discard)

proc ask(root: Element) {.async.} =
  root.innerHTML = "<p class=\"app-note\">Looking for a GPU…</p>"
  let g = await openGpu()
  if g == nil:
    root.innerHTML = "<p class=\"app-note\">This browser gives a page no GPU. Safari does from version 26, and Chrome does on most phones and computers.</p>"
    return
  let x = newFloats(questions.len)
  for k in 0 ..< questions.len: x[k] = NaN
  let (asked, answered) = (g.upload(x), g.room(questions.len))
  let k = await g.kernel(kernel())
  g.run(k, [asked, answered], 1)
  let got = await g.download(answered, questions.len)
  var rows = ""
  var wrong = 0
  var lines = "machine | " & g.name & " through " & $navigator.userAgent
  for k, q in questions:
    let a = answer(k, got[k])
    if not follows(k, a): inc wrong
    rows.add "<tr><td><code>" & q.name & "</code></td><td>" & q.rule & "</td><td>" & (if follows(k, a): "✓&nbsp;" else: "✗&nbsp;") & a & "</td></tr>"
    lines.add "\n" & q.name & " | " & a
  let who = (if g.name == "": "" else: " (" & g.name & ")")
  root.innerHTML = cstring("<p class=\"app-note\"><b>Your GPU" & who & ":</b> " & (if wrong == 0: "it follows every rule we asked about." else:
    $wrong & " of " & $questions.len & " answers are not the ones of the rules.") & "</p><table><thead><tr><th>a is NaN</th><th>The rules</th><th>Your GPU</th></tr></thead><tbody>" &
    rows & "</tbody></table><div class=\"app-buttons\"><button type=\"button\">Copy the answers</button></div>")
  root.querySelector("button").addEventListener("click", proc (ev: Event) =
    copyText(lines.cstring)
    ev.target.innerHTML = "Copied")

for r in document.querySelectorAll(".app[data-app=\"customs\"]"):
  let root = r
  root.innerHTML = "<div class=\"app-buttons\"><button type=\"button\">Ask the GPU of this device</button></div>"
  root.querySelector("button").addEventListener("click", proc (ev: Event) = discard ask(root))
