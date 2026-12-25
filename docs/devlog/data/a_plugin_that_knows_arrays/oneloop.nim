## What a program imports to ask for it: `oneLoop()`, on a line of its own, hands the module to the
## plugin `joined.nim` on Nimony, and does nothing on Nim 2. Part of the prototype of the post *A plugin
## that knows arrays*: build.sh puts it in a copy of the library.
when defined(nimony):
  template oneLoop*() = {.plugin: "compat/plugins/joined".}
else:
  template oneLoop*() = discard
