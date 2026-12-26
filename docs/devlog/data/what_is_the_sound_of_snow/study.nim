## Measures the whole of the six recordings (recordings.sh fetches them) and writes study.json, which the post reads. A minute.
##   nim r -d:release --path:src docs/devlog/data/what_is_the_sound_of_snow/study.nim FOLDER
import std/[os, json, math]
import narry
import snow

proc floats(path: string): Array =
  ## A file of 32-bit floats as an array.
  let text = readFile(path)
  var numbers = newSeq[float32](text.len div 4)
  copyMem(addr numbers[0], addr text[0], 4 * numbers.len)
  var wide = newSeq[float](numbers.len)
  for i, v in numbers: wide[i] = float(v)
  asarray(wide)

func short(x: float): float = round(100 * x) / 100
func short(x: seq[float]): seq[float] =
  for v in x: result.add short(v)

var all = newJArray()
for name in ["614052", "614051", "376186", "161192", "454021", "260602"]:
  let steps = stepping(power(floats(paramStr(1) / name & ".f32")))
  let r = toFloats(highOverLow(steps))
  let c = toFloats(curve(steps))
  all.add %*{"name": name, "pieces": r.len, "quarter": short(r[r.len div 4]), "middle": short(r[r.len div 2]), "threeQuarters": short(r[r.len * 3 div 4]),
             "curve": short(c)}
  echo name, " ", r.len, " ", short(r[r.len div 4]), " ", short(r[r.len div 2]), " ", short(r[r.len * 3 div 4])
writeFile(currentSourcePath.parentDir / "study.json", pretty(%*{"about": "The six recordings measured whole, by study.nim: decibels of 1000-1600 hertz over 250-400 in the loudest quarter of each (a quarter, half and three quarters of the pieces are below), and the loudness of each band of a third of an octave", "recordings": all}) & "\n")
