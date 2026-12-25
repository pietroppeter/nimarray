## Draws where the bytes of a program are: two bars a line, every dtype and only float32.
import std/[json, strformat, strutils]

const groups = {
  "arithmetic": "+ - * / and the rest", "C's libraries": "C's maths and memory", "cpu": "choosing, picking, joining", "casts": "from dtype to dtype",
  "folds": "sums and other folds", "comparisons": "comparisons and bits", "functions": "sqrt, exp, sin, ...", "sorting": "sorting",
  "complexkernels": "complex numbers", "tape": "the backend that records", "product": "the matrix product"}

proc bytesPicture*(measured: JsonNode; left, right: string): string =
  ## Two builds side by side, a line for each part of the library.
  const (top, line, zero, width) = (34.0, 34.0, 158.0, 150.0)
  let (a, b) = (measured["sizes"][left]["parts"], measured["sizes"][right]["parts"])
  var most = 0.0
  for (key, _) in groups: most = max(most, a{key}.getFloat)
  let height = top + line * float(groups.len) + 4
  result = &"""<svg viewBox="0 0 360 {int(height)}" role="img" aria-label="Bytes of each part of the library in two builds">"""
  result.add &"""<rect x="8" y="8" width="10" height="10" fill="var(--primary)"/><text x="23" y="17" font-size="11" fill="var(--ink)">every dtype</text>"""
  result.add &"""<rect x="110" y="8" width="10" height="10" fill="var(--secondary)"/><text x="125" y="17" font-size="11" fill="var(--ink)">only float32</text>"""
  for i, (key, label) in groups:
    let y = top + line * float(i)
    result.add &"""<text x="{zero - 8}" y="{int(y + 15)}" font-size="11" text-anchor="end" fill="var(--ink)">{label.replace("<", "&lt;")}</text>"""
    for k, (parts, colour) in [(a, "--primary"), (b, "--secondary")]:
      let bytes = parts{key}.getFloat
      let w = max(1.0, bytes / most * width)
      let at = y + 12 * float(k)
      result.add &"""<rect x="{zero}" y="{int(at)}" width="{w:.1f}" height="10" fill="var({colour})"/>"""
      result.add &"""<text x="{zero + w + 4:.1f}" y="{int(at + 9)}" font-size="10" fill="var(--neutral-8)">{bytes / 1000:.1f}</text>"""
  result.add "</svg>"
