## The two figures to press of the post *A picture in few numbers*, compiled with `nim js` when the page
## is built. It is nimarray in the browser: a picture is taken apart by `svd` when it is chosen, and every move of the slider is a
## matrix product. The page calls `firstPanel` and `firstTurn` too, for what is shown before the script runs.
import std/strutils
import nimarray
import pictures, parts, draw

type
  Subject* = object
    ## A chosen picture, taken apart.
    name: string
    picture, truth: Array       ## the same, but for the bay under noise, which is compared with the bay
    apart: Parts

const names = ["a drawing", "a mosaic", "a plaid", "noise", "a noisy drawing"]

proc choose(name: string): Subject {.raises: ArrayError.} =
  let picture = case name
    of "a mosaic": mosaic()
    of "a plaid": plaid()
    of "noise": noise()
    of "a noisy drawing": noisyBay()
    else: bay()
  Subject(name: name, picture: picture, truth: (if name == "a noisy drawing": bay() else: picture), apart: takeApart(picture))

func greyText(x: float): string = formatFloat(x, ffDecimal, 1)

proc facts(s: Subject; k: int): string {.raises: ArrayError.} =
  "<span>parts <b>" & $k & "</b> of " & $s.apart.count & "</span> <span>numbers <b>" & $(k * (rows + columns)) & "</b> for " &
    $(rows * columns) & " pixels</span> <span>off by <b>" & greyText(off(s.apart.first(k), s.truth)) & "</b> greys of 256" &
    (if s.name == "a noisy drawing": ", from the drawing without noise" else: "") & "</span>"

proc note(s: Subject; k: int): string {.raises: ArrayError.} =
  let greys = s.apart.offAfter(k)
  if s.name == "a noisy drawing":
    if k < 5: "Each part still brings more of the drawing than of the noise."
    elif k == 5: "The best it gets. From here on each part brings more noise than drawing."
    else: "Closer to the noisy picture, and further from the drawing."
  elif greys < 0.05: "Nothing is missing. The other parts weigh nothing."
  elif k * (rows + columns) >= rows * columns: "More numbers than pixels: no longer a saving."
  elif s.name == "noise": "Every part helps as little as the one before."
  elif greys <= 5.0: "Hard to tell from the whole."
  elif greys <= 20.0: "You can tell what it is."
  else: "Only what is alike along whole rows and whole columns."

proc place(id, label: string; g: Greys; still: bool): string =
  ## A picture: drawn as SVG in the page as it is built, an empty canvas for the script to paint.
  "<div class=\"app-greys\">" & (if still: svgOf(g, label)
    else: "<canvas data-canvas=\"" & id & "\" role=\"img\" aria-label=\"" & label & "\"></canvas>") & "</div>"

proc slider(name, label: string; least, most, value: int): string =
  "<div class=\"app-slide app-buttons\"><button type=\"button\" data-step=\"-1\" aria-label=\"less\">−</button>" &
    "<input type=\"range\" data-slide=\"" & name & "\" min=\"" & $least & "\" max=\"" & $most & "\" value=\"" & $value & "\" aria-label=\"" & label &
    "\"><button type=\"button\" data-step=\"1\" aria-label=\"more\">+</button></div>"

proc panel(s: Subject; k: int; still: bool): string {.raises: ArrayError.} =
  let sum = s.apart.first(k)
  result = "<p class=\"app-facts\" data-facts>" & facts(s, k) & "</p>" & place("sum", "The sum of the first parts", greys(sum), still) &
    slider("parts", "how many parts", 1, s.apart.count, k) & "<p class=\"app-note\" data-note>" & note(s, k) & "</p>" &
    "<div class=\"app-pair\"><div><p class=\"app-title\">The last part added</p>" &
    place("part", "The last part: a column times a row", partGreys(s.apart, k - 1), still) &
    "</div><div><p class=\"app-title\">Still missing</p>" & place("missing", "The picture less the sum", missingGreys(s.picture, sum), still) &
    "</div></div><div class=\"app-buttons\">"
  for name in names:
    result.add "<button type=\"button\" data-choose=\"" & name & "\"" & (if name == s.name: " class=\"app-on\"" else: "") & ">" & name & "</button>"
  result.add "</div>"

proc firstPanel*(): string {.raises: ArrayError.} = panel(choose("a drawing"), 5, still = true)

const kept = 5          ## how many parts of the turned bar are shown
const near* = 10.0       ## how close, in greys, counts as there

proc turnFacts(degrees: int; apart: Parts): string {.raises: ArrayError.} =
  "<span>turned by <b>" & $degrees & "</b>°</span> <span>parts to come within 10 greys <b>" & $apart.enough(near) & "</b></span>"

proc turnPanel(degrees: int; still: bool): string {.raises: ArrayError.} =
  let picture = bar(float(degrees))
  let apart = takeApart(picture)
  "<p class=\"app-facts\" data-facts>" & turnFacts(degrees, apart) & "</p><div class=\"app-pair\"><div><p class=\"app-title\">The bar</p>" &
    place("bar", "A white bar on black", greys(picture), still) & "</div><div><p class=\"app-title\">Its first " & $kept & " parts</p>" &
    place("few", "The sum of the first parts of the bar", greys(apart.first(kept)), still) & "</div></div>" &
    slider("degrees", "how far the bar is turned, in degrees", 0, 90, degrees)

proc firstTurn*(): string {.raises: ArrayError.} = turnPanel(30, still = true)

when defined(js) and isMainModule:
  import std/dom

  type
    Context {.importjs: "CanvasRenderingContext2D".} = ref object
    ImageData {.importjs: "ImageData".} = ref object
    Bytes {.importjs: "Uint8ClampedArray".} = ref object
  proc getContext(canvas: Element): Context {.importjs: "#.getContext('2d')".}
  proc createImageData(c: Context; w, h: int): ImageData {.importjs: "#.createImageData(#, #)".}
  proc putImageData(c: Context; d: ImageData; x, y: int) {.importjs: "#.putImageData(#, #, #)".}
  proc data(d: ImageData): Bytes {.importjs: "#.data".}
  proc `[]=`(b: Bytes; i, x: int) {.importjs: "#[#] = #".}
  proc `[]`(b: Bytes; i: int): int {.importjs: "#[#]".}
  proc size(canvas: Element; w, h: int) {.importjs: "(function(c, w, h) { c.width = w; c.height = h; })(#, #, #)".}
  proc token(name: cstring): cstring {.importjs: "getComputedStyle(document.documentElement).getPropertyValue(#).trim()".}
  proc fill(c: Context; colour: cstring) {.importjs: "#.fillStyle = #".}
  proc fillRect(c: Context; x, y, w, h: int) {.importjs: "#.fillRect(#, #, #, #)".}
  proc getImageData(c: Context; x, y, w, h: int): ImageData {.importjs: "#.getImageData(#, #, #, #)".}
  proc valueOf(e: Element): int {.importjs: "(+#.value)".}
  proc setValue(e: Element; x: int) {.importjs: "#.value = #".}
  proc closest(e: Element; what: cstring): Element {.importjs: "#.closest(#)".}

  proc colour(name: cstring): array[3, int] =
    ## Red, green and blue of a colour of the look, asked of a canvas, which knows every way to write one.
    let canvas = document.createElement("canvas")
    let c = canvas.getContext()
    c.fill(token(name))
    c.fillRect(0, 0, 1, 1)
    let d = c.getImageData(0, 0, 1, 1).data
    [d[0], d[1], d[2]]
  let (dark, light) = (colour("--photo-dark"), colour("--photo-light"))

  proc paint(root: Element; id: cstring; g: Greys) =
    let canvas = root.querySelector(cstring("[data-canvas=\"" & $id & "\"]"))
    canvas.size(g.columns, g.rows)
    let c = canvas.getContext()
    let image = c.createImageData(g.columns, g.rows)
    let bytes = image.data
    for i, x in g.v:
      if x != x: continue
      let t = min(max(x, 0.0), 1.0)
      for b in 0 .. 2: bytes[4 * i + b] = int(float(dark[b]) + t * float(light[b] - dark[b]) + 0.5)
      bytes[4 * i + 3] = 255
    c.putImageData(image, 0, 0)

  proc step(root: Element; target: Element): bool =
    ## A press on − or +: moves the slider by one, and says if it was one of the two.
    let button = target.closest("[data-step]")
    if button == nil: return false
    let slide = root.querySelector("input")
    slide.setValue(slide.valueOf + parseInt($button.getAttribute("data-step")))
    true

  proc sums(root: Element) =
    var s = choose("a drawing")
    proc show() =
      let k = root.querySelector("input").valueOf
      let sum = s.apart.first(k)
      root.querySelector("[data-facts]").innerHTML = cstring(facts(s, k))
      root.querySelector("[data-note]").innerHTML = cstring(note(s, k))
      root.paint("sum", greys(sum))
      root.paint("part", partGreys(s.apart, k - 1))
      root.paint("missing", missingGreys(s.picture, sum))
    proc draw(k: int) =
      root.innerHTML = cstring(panel(s, k, still = false))
      show()
    draw(5)
    root.addEventListener("input", proc (ev: Event) = show())
    root.addEventListener("click", proc (ev: Event) =
      let target = Element(ev.target)
      if root.step(target): show()
      else:
        let button = target.closest("[data-choose]")
        if button != nil:
          let k = root.querySelector("input").valueOf
          s = choose($button.getAttribute("data-choose"))
          draw(k))

  proc turns(root: Element) =
    proc show() =
      let degrees = root.querySelector("input").valueOf
      let picture = bar(float(degrees))
      let apart = takeApart(picture)
      root.querySelector("[data-facts]").innerHTML = cstring(turnFacts(degrees, apart))
      root.paint("bar", greys(picture))
      root.paint("few", greys(apart.first(kept)))
    root.innerHTML = cstring(turnPanel(30, still = false))
    show()
    root.addEventListener("input", proc (ev: Event) = show())
    root.addEventListener("click", proc (ev: Event) =
      if root.step(Element(ev.target)): show())

  for root in document.querySelectorAll(".app[data-app=\"sums\"]"): sums(root)
  for root in document.querySelectorAll(".app[data-app=\"turn\"]"): turns(root)
