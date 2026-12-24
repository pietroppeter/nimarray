## The interactive figure of the post *Why arrays?*, compiled with `nim js` when the page is
## built. The `<div class="app" data-app="memories">` of the page becomes three memories that
## hold the same three days of temperatures, and four questions to ask them: memory.nim answers by
## walking, draw.nim draws the walk, the same two files that made the figures of the page.
import std/[dom, strutils]
import memory, draw

type Asker = ref object
  root: Element
  question: Question

proc render(a: Asker) =
  var html = "<p class=\"app-note\">A weather notebook: three days, four readings a day, in degrees Celsius. Days and readings are counted from 0. Ask for:</p>" &
    "<div class=\"app-buttons\">"
  for q in [quItem, quRow, quColumn, quAll]:
    html.add "<button type=\"button\" data-q=\"" & $ord(q) & "\"" &
      (if q == a.question: " class=\"app-on\" aria-pressed=\"true\"" else: " aria-pressed=\"false\"") & ">" & (if q == quItem: "one reading" elif q == quAll: "everything" else: label(q)) & "</button>"
  html.add "</div>" & panels(a.question)
  a.root.innerHTML = html.cstring

proc attr(node: Element; name: string): string =
  ## The attribute `name` of the element or of the nearest one around it that has it.
  var n = node
  while n != nil and n != document.documentElement:
    if n.hasAttribute(name.cstring): return $n.getAttribute(name.cstring)
    n = Element(n.parentNode)
  result = ""

proc mount(root: Element) =
  let a = Asker(root: root, question: quItem)
  root.addEventListener("click", proc (ev: Event) =
    let q = Element(ev.target).attr("data-q")
    if q.len > 0:
      a.question = Question(parseInt(q))
      a.render())
  a.render()

proc main() =
  for root in document.querySelectorAll(".app[data-app=\"memories\"]"): mount(root)

# the script comes after the figure in the page, so it is there already
main()
