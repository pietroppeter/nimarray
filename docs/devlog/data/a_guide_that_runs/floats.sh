# Runs floats.nim on Nim 2 (C), on JavaScript (Node) and on Nimony, and writes floats.txt.
cd "$(dirname "$0")"
{
  echo "nim (C)     | $(nim r --hints:off floats.nim)"
  echo "nim js      | $(nim js -d:nodejs --hints:off -r floats.nim)"
  echo "nimony      | $(nimony c -r floats.nim 2>/dev/null | tail -1)"
} > floats.txt
rm -rf nimcache floats floats.js
