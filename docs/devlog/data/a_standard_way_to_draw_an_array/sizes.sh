#!/bin/sh
# Compiles plain.nim and drawing.nim on the three targets and writes to sizes.json how large
# each program is and what the second one printed: the price of a drawing, and the proof
# that the three targets draw the same.
#   sh docs/devlog/data/a_standard_way_to_draw_an_array/sizes.sh
set -eu
cd "$(dirname "$0")"
root=$(cd ../../../.. && pwd)
export PATH="${NIMONY_HOME:-$HOME/.local/nimony}/bin:$PATH"
tmp=$(mktemp -d)
bytes() { wc -c < "$1" | tr -d ' '; }
for p in plain drawing; do
  nim c -d:release --opt:size --hints:off --nimcache:"$tmp/c_$p" -o:"$tmp/$p" "$p.nim"
  strip "$tmp/$p"
  nim js -d:release -d:nodejs --hints:off --nimcache:"$tmp/js_$p" -o:"$tmp/$p.js" "$p.nim"
  nimony c --path:"$root/src" "$p.nim" > /dev/null 2>&1
done
c_len=$("$tmp/drawing" | tail -1)
js_len=$(node "$tmp/drawing.js" | tail -1)
nimony_len=$(nimony c -r --path:"$root/src" drawing.nim 2>/dev/null | tail -1)
cat > sizes.json <<JSON
{
  "about": "How large a small program is without and with one drawing, in bytes, and the length of the SVG each target wrote. Written by sizes.sh.",
  "c": {"without": $(bytes "$tmp/plain"), "with": $(bytes "$tmp/drawing")},
  "js": {"without": $(bytes "$tmp/plain.js"), "with": $(bytes "$tmp/drawing.js")},
  "svg_length": {"c": $c_len, "js": $js_len, "nimony": $nimony_len}
}
JSON
rm -rf "$tmp" nimcache plain drawing
cat sizes.json
