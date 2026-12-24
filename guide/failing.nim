## The guide's examples on what happens when an array function cannot do what was asked.
import nimarray

let table = reshape(arange(12), @[3, 4])

# ---- catch
try:
  echo table + asarray(@[1, 2, 3])
except ArrayError as e:
  echo "it failed: ", e.msg

# ---- ask
echo fails(table + asarray(@[1, 2, 3]))
echo fails(table + asarray(@[1, 2, 3, 4]))
