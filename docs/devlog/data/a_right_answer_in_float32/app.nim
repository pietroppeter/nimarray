## The interactive figure of the post: asks the GPU of the reader's phone or computer for each function, as it has it and as we
## wrote it, and judges both in the page. Compiled with `nim js` when the page is built.
import std/[dom, asyncjs, strformat, strutils, math]
import narry
import ../../../../tools/judge32
import ask, browser

proc small(x: seq[float]): Floats =
  result = newFloats(x.len)
  for i, v in x: result[i] = v

proc pause(): Future[void] {.importjs: "new Promise(r => setTimeout(r, 0))".}
proc copyText(s: cstring) {.importjs: "navigator.clipboard.writeText(#)".}

proc distance(j: Judgement): string =
  if j.oddWrong > 0 and j.worst < 1e6: &"{j.worst:.1f}, with ∞ or NaN wrong"
  elif j.worst >= 1e6: "over a million"
  elif j.worst >= 100: insertSep($int(j.worst), ',')
  else: &"{j.worst:.1f}"

proc ask(root: Element) {.async.} =
  var lines: seq[string]
  proc show(rows, head: string; over = false) =
    root.innerHTML = cstring("<p class=\"app-note\">" & head & "</p>" &
      (if rows == "": "" else: "<table><thead><tr><th>Function</th><th>The GPU's own</th><th>Ours</th></tr></thead><tbody>" & rows & "</tbody></table>") &
      (if over: "<div class=\"app-buttons\"><button type=\"button\" data-copy=\"1\">Copy the results</button></div>" else: ""))
  show("", "Looking for a GPU…")
  let g = await openGpu()
  if g == nil:
    show("", "This browser gives a page no GPU. Safari does from version 26, and Chrome does on most phones and computers.")
    return
  lines.add &"machine | {g.name} through {navigator.userAgent}"
  show("", "Making the numbers, and the right answers…")
  await pause()
  let x = numbers(65537'u32, 500)
  var a, b: seq[float]
  couples(60_000, a, b)
  let (gx, ga, gb, cx, cp) = (g.upload(small(x)), g.upload(small(a)), g.upload(small(b)), g.room(x.len), g.room(a.len))
  var rows = ""
  var bad: array[2, int]
  var count = 0
  for f in asked:
    if f.written == "": continue
    let want = (if f.two: right(f.binary, a, b) else: right(f.unary, x))
    let most = (if f.two: limit(f.binary) else: limit(f.unary))
    var cells = ""
    inc count
    for i, formula in [f.plain, f.written]:
      let k = await g.kernel(kernelOf(formula, f.two))
      if f.two: g.run(k, [ga, gb, cp], (a.len + 63) div 64)
      else: g.run(k, [gx, cx], (x.len + 63) div 64)
      let got = await g.download((if f.two: cp else: cx), (if f.two: a.len else: x.len))
      let j = judged(f, got, want, (if f.two: a else: x), b)
      let fine = j.worst <= most and j.oddWrong == 0
      if not fine: inc bad[i]
      cells.add "<td>" & (if fine: "✓&nbsp;" else: "✗&nbsp;") & distance(j) & "</td>"
      lines.add line(f, (if i == 0: "its own" else: "ours"), j)
    rows.add "<tr><td><code>" & f.name & "</code></td>" & cells & "</tr>"
    show(rows, &"Asking the GPU: {count} functions…")
    await pause()
  let who = (if g.name == "": "" else: " (" & g.name & ")")
  show(rows, &"<b>Your GPU{who}:</b> of {count} functions, {count - bad[0]} of its own are within the limit, and {count - bad[1]} of ours. The number is the worst distance.", over = true)
  let all = lines.join("\n")
  root.querySelector("[data-copy]").addEventListener("click", proc (ev: Event) =
    copyText(all.cstring)
    ev.target.innerHTML = "Copied")

for root in document.querySelectorAll(".app[data-app=\"judge\"]"):
  let r = root
  r.innerHTML = "<div class=\"app-buttons\"><button type=\"button\">Ask the GPU of this device</button></div>"
  r.querySelector("button").addEventListener("click", proc (ev: Event) = discard ask(r))
