"""Makes the copy of nimarray that the post measures: a build that keeps only the dtypes of -d:nimarrayDtypes=float32,bool.
Usage: python3 few.py SRC, where SRC is a copy of nimarray's src folder (it is changed in place)."""
import re, sys, pathlib
src = pathlib.Path(sys.argv[1]) / "nimarray"
# 1. the list, and the question a branch asks
p = src / "dtypes.nim"
t = p.read_text()
t += '''
const nimarrayDtypes {.strdefine.} = ""
func keeps*(dtype: DType): bool =
  ## Whether this build has loops for the dtype.
  if nimarrayDtypes.len == 0: return true
  let want = ($dtype)
  var word = ""
  for c in nimarrayDtypes & ",":
    if c == ',':
      if "dt" & word == want or word == "" & char(ord(want[0]) - 32) & want[1 .. ^1]: return true
      word = ""
    elif word.len == 0: word.add char(ord(c) - 32)
    else: word.add c
  result = false
'''
p.write_text(t)
# 2. a loop is written only for a dtype that is kept
p = src / "backends/cpu/loops.nim"
out, guard = [], None
for line in p.read_text().split("\n"):
    m = re.match(r"  of (dt\w+):$", line)
    if line.startswith("template complexTrio"): cx = True
    elif line.startswith("template "): cx = False
    if m:
        d = m[1]
        if cx: d = {"dtFloat32": "dtComplex64", "dtFloat64": "dtComplex128"}[d]
        out += [line, f"    when keeps({d}):"]; guard = True; continue
    if guard and line.startswith("    "): out.append("  " + line); continue
    if line.strip(): guard = None
    out.append(line)
p.write_text("\n".join(out))
# 3. and no buffer of another dtype can be made: the one check that keeps the rest honest
p = src / "backends/cpu/buffers.nim"
t = p.read_text()
head = "  ## A buffer for `n` items of the dtype, which the caller writes, every one; or `n` zeros.\n"
assert head in t
t = t.replace(head, head + '  if not keeps(dtype): fail("this build has no loops for " & $dtype)\n')
def one(m): return f"  of {m[1]}:\n    when keeps({m[1]}): {m[2]}"
a, b = t.split("  case dtype\n", 1)
body, rest = b.split("\nwhen not defined(js)", 1)
body = re.sub(r"  of (dt\w+): (result.*)", one, body)
p.write_text(a + "  case dtype\n" + body + "\nwhen not defined(js)" + rest)

# 4. the same for the lines of the other files that call one procedure per dtype
for p in [src / "backends/cpu.nim"] + sorted((src / "backends/cpu").glob("*.nim")):
    if p.name in ("loops.nim", "buffers.nim"): continue
    p.write_text(re.sub(r"(?m)^( +)of (dt\w+): (\S.*)$", r"\1of \2:\n\1  when keeps(\2): \3", p.read_text()))
