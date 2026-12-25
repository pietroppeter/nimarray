## The picture of the post *What a first build costs*: the C files of a build laid on the four cores of the machine, each as
## long as the C compiler takes for it. SVG text in the page's own colours (docs/theme.nim).
import std/strutils

type CFile* = object
  name*: string
  seconds*: float

const wide = 340.0

func n(x: float): string = formatFloat(x, ffDecimal, 1)
func text(x, y: float; anchor, s: string): string =
  "<text class=\"lab\" x=\"" & n(x) & "\" y=\"" & n(y) & "\" text-anchor=\"" & anchor & "\">" & s & "</text>"

proc coresPicture*(builds: seq[(string, seq[CFile])]; cores = 4): string =
  ## Longest file first, each on the core that is free first. The same second is as wide in every build.
  var parts = ""
  var longest = 0.0
  for (_, files) in builds:
    for f in files: longest = max(longest, f.seconds)
  let second = wide / (longest * 1.02)
  var y = 14.0
  for (title, files) in builds:
    parts.add "<text x=\"0\" y=\"" & n(y) & "\">" & title & "</text>"
    y += 8.0
    var free = newSeq[float](cores)
    for f in files:
      var core = 0
      for k in 1 ..< cores:
        if free[k] < free[core]: core = k
      let x = free[core] * second
      let w = f.seconds * second
      let top = y + float(core) * 22.0
      let ours = f.name.startsWith("backends/cpu")
      parts.add "<rect fill=\"var(" & (if ours: "--primary" else: "--neutral-5") & ")\" x=\"" & n(x) & "\" y=\"" & n(top) &
        "\" width=\"" & n(max(w - 1.0, 0.5)) & "\" height=\"18\"><title>" & f.name & ": " & n(f.seconds) & " s</title></rect>"
      free[core] += f.seconds
    y += float(cores) * 22.0 + 26.0
  var s = 0
  while float(s) <= longest:
    parts.add text(float(s) * second, y - 8.0, (if s == 0: "start" else: "middle"), $s & (if s == 0: " s" else: ""))
    s += 10
  "<svg class=\"arr\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " & n(wide) & " " & n(y) & "\" width=\"" & n(wide) &
    "\" role=\"img\" aria-label=\"The C files of a first build on four cores: before, one file keeps one core busy while three wait; now, nine files share the four cores\">" &
    parts & "</svg>"
