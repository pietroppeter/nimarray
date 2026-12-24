## The interactive figure of the post *A number that is not there*, compiled with `nim js` when
## the page is built: tap a day to lose its temperature, and nimarray, in the browser, answers
## the same question three ways. The drawing is week.nim's, the one of the page.
import std/dom
import week

type Figure = ref object
  root: Element
  lost: seq[bool]
  question: Question

proc render(f: Figure) =
  var html = "<div class=\"app-drawing\">" & drawWeek(f.lost, f.question) & "</div><div class=\"app-buttons\">"
  for q in Question:
    html.add "<button type=\"button\" data-q=\"" & $ord(q) & "\"" & (if q == f.question: " class=\"app-on\"" else: "") & ">" & $q & "</button>"
  f.root.innerHTML = (html & "</div>").cstring

proc number(node: Element; name: cstring): int =
  ## The number in the attribute `name` of the element or of the nearest one around it, or -1.
  var e = node
  while e != nil and e != document.documentElement:
    if e.hasAttribute(name):
      for c in $e.getAttribute(name): result = result * 10 + ord(c) - ord('0')
      return
    e = Element(e.parentNode)
  -1

for root in document.querySelectorAll(".app[data-app=\"week\"]"):
  let f = Figure(root: root, lost: @[false, false, true, false, false, false, false])
  f.render()
  root.addEventListener("click", proc (ev: Event) =
    let target = Element(ev.target)
    let (day, question) = (target.number("data-i"), target.number("data-q"))
    if day >= 0: f.lost[day] = not f.lost[day]
    if question >= 0: f.question = Question(question)
    if day >= 0 or question >= 0: f.render())
