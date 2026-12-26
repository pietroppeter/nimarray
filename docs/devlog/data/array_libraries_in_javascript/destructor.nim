## Does Nim's JavaScript target run a destructor for what a reference holds? `nim js -d:nodejs -r destructor.nim`
## prints what destructor.txt keeps: no. An object in a variable is destroyed at the end of its scope (the
## first two lines); the same object behind a `ref` is left to JavaScript's garbage collector, which calls nobody.
type
  Held = object
    id: int
  Box = ref object
    h: Held

proc `=destroy`(h: Held) = echo "destroyed ", h.id

proc direct() =
  let h = Held(id: 1)
  echo "using ", h.id

proc behindARef() =
  let b = Box(h: Held(id: 2))
  echo "using ", b.h.id

direct()
behindARef()
echo "end"
