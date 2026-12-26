## The plane the roots fly on, as SVG text, for the figures of the post *Roots that fly*. No colour is named but the tokens.
import std/[strutils, math]

type View* = object
  left*, right*: float     ## the ends of the real line that is shown; up and down it is a fifth less
  ticks*: seq[int]

const
  side* = 340.0
  tall* = 270.0

func wide*(): View = View(left: -1.0, right: 34.0, ticks: @[1, 5, 10, 15, 20, 25, 30])
func near*(): View = View(left: 0.0, right: 22.0, ticks: @[1, 5, 10, 15, 20])
func middle*(): View = View(left: -12.0, right: 12.0, ticks: @[-10, -5, 5, 10])
func unit*(): View = View(left: -1.6, right: 1.6, ticks: @[-1, 1])

func at(x: float): string = formatFloat(x, ffDecimal, 1)
func across(v: View; x: float): float = (x - v.left) / (v.right - v.left) * side
func upward(v: View; y: float): float = tall / 2.0 - y / (v.right - v.left) * side

func ground*(v: View): string =
  ## The real line with its numbers, and the imaginary direction in words.
  let middle = at(tall / 2.0)
  result = "<line x1=\"0\" y1=\"" & middle & "\" x2=\"340\" y2=\"" & middle & "\" stroke=\"currentColor\" opacity=\"0.5\"/>"
  for t in v.ticks:
    let x = at(v.across(float(t)))
    result.add "<line x1=\"" & x & "\" y1=\"135\" x2=\"" & x & "\" y2=\"145\" stroke=\"currentColor\" opacity=\"0.5\"/>"
    result.add "<text class=\"lab\" x=\"" & x & "\" y=\"159\" text-anchor=\"middle\" font-size=\"11\">" & $t & "</text>"
  result.add "<text class=\"lab\" x=\"6\" y=\"16\" font-size=\"11\">↑ imaginary</text>"
  result.add "<text class=\"lab\" x=\"334\" y=\"127\" text-anchor=\"end\" font-size=\"11\">real →</text>"

func marks*(v: View; places: seq[float]; kind: string): string =
  ## A mark for each root: a hollow square where it started (`start`), a speck where it passed (`trail`), a disc where it is (`now`).
  result = ""
  for i in 0 ..< places.len div 2:
    let (x, y) = (v.across(places[2 * i]), v.upward(places[2 * i + 1]))
    if x < -8.0 or x > side + 8.0 or y < -8.0 or y > tall + 8.0: continue
    case kind
    of "start":
      result.add "<rect x=\"" & at(x - 4.0) & "\" y=\"" & at(y - 4.0) & "\" width=\"8\" height=\"8\" fill=\"none\" stroke=\"var(--secondary)\" stroke-width=\"1.5\"/>"
    of "trail": result.add "<circle cx=\"" & at(x) & "\" cy=\"" & at(y) & "\" r=\"1.4\" fill=\"var(--primary)\" opacity=\"0.55\"/>"
    else: result.add "<circle cx=\"" & at(x) & "\" cy=\"" & at(y) & "\" r=\"4.5\" fill=\"var(--primary)\"/>"

func plane*(inside, title: string): string =
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 270\" width=\"340\" height=\"270\" role=\"img\" aria-label=\"" &
    title & "\">" & inside & "</svg>"

func speedPicture*(ones, middles: seq[float]): string =
  ## How fast each of the twenty roots starts to move, each line of the scale a million times the one below: discs for the roots
  ## from 1 to 20, squares for the same roots around zero.
  const (top, low, high) = (30.0, -20.0, 12.0)
  func height(x: float): float = top + (high - log10(abs(x))) / (high - low) * 260.0
  result = ""
  for power in [-18, -12, -6, 0, 6]:
    let y = at(top + (high - float(power)) / (high - low) * 260.0)
    result.add "<line x1=\"44\" y1=\"" & y & "\" x2=\"334\" y2=\"" & y & "\" stroke=\"currentColor\" opacity=\"0.2\"/>"
    result.add "<text class=\"lab\" x=\"38\" y=\"" & at(parseFloat(y) + 4.0) & "\" text-anchor=\"end\" font-size=\"11\">" &
      (if power == 0: "1" else: "10<tspan dy=\"-5\" font-size=\"9\">" & $power & "</tspan>") & "</text>"
  for i in 0 ..< ones.len:
    let x = 54.0 + float(i) * 14.4
    result.add "<rect x=\"" & at(x - 4.0) & "\" y=\"" & at(height(middles[i]) - 4.0) & "\" width=\"8\" height=\"8\" fill=\"var(--secondary)\"/>"
    result.add "<circle cx=\"" & at(x) & "\" cy=\"" & at(height(ones[i])) & "\" r=\"4.5\" fill=\"var(--primary)\"/>"
    if i in [0, 4, 9, 14, 19]:
      result.add "<text class=\"lab\" x=\"" & at(x) & "\" y=\"308\" text-anchor=\"middle\" font-size=\"11\">" & $(i + 1) & "</text>"
  result.add "<text class=\"lab\" x=\"189\" y=\"324\" text-anchor=\"middle\" font-size=\"11\">which of the twenty roots</text>"
  result.add "<circle cx=\"52\" cy=\"10\" r=\"4.5\" fill=\"var(--primary)\"/><text class=\"lab\" x=\"62\" y=\"14\" font-size=\"11\">roots 1 to 20</text>"
  result.add "<rect x=\"168\" y=\"6\" width=\"8\" height=\"8\" fill=\"var(--secondary)\"/><text class=\"lab\" x=\"182\" y=\"14\" font-size=\"11\">the same, around zero</text>"
  result = "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 340 330\" width=\"340\" height=\"330\" role=\"img\" aria-label=\"" &
    "How fast each root starts to move, for the roots 1 to 20 and for the same roots around zero\">" & result & "</svg>"
