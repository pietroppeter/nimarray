## Who gives the memory back when a program drops an array? Adds two arrays again and again, dropping each answer, and says
## how much memory WebAssembly has taken: HOW ITEMS TURNS, where HOW is `sync` (one long loop), `breathe` (back to the event
## loop after each answer, as a page that draws does) or `now` (each answer is given back by hand).
## Prints: how | items | turns | answers given back at the end | MB of WebAssembly at the end | what went wrong
import std/[asyncjs, strutils]
import narry
import wasm

proc argument(i: int): cstring {.importjs: "process.argv.slice(2)[#]".}
proc breathe(): Future[void] {.importjs: "new Promise((go) => setTimeout(go, 0))@".}
proc gone(): int {.importjs: "globalThis.narryGone@".}
proc megabytes(): float {.importjs: "(globalThis.narryMemory(@) / 1048576)".}

proc main() {.async.} =
  let how = $argument(0)
  let items = parseInt($argument(1))
  let turns = parseInt($argument(2))
  let a = ones(@[items], bkWasm)
  let b = ones(@[items], bkWasm)
  var wrong = ""
  for turn in 1 .. turns:
    try:
      let c = a + b
      if how == "now": giveBack(own(c, WasmArray))
    except CatchableError as e:
      wrong = e.msg & " (turn " & $turn & ")"
      break
    except:
      wrong = "stopped at turn " & $turn
      break
    if how == "breathe": await breathe()
  echo how, " | ", items, " | ", turns, " | ", gone(), " | ", formatFloat(megabytes(), ffDecimal, 0), " | ", wrong

discard main()
