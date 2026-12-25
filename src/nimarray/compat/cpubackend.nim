## Internal: which CPU backend a program gets (decision 0003): the one in Nim, compiled with the program
## (`backends/cpu.nim`), or the same one already built, in a library the program links
## (`backends/linked.nim`), with `-d:nimarrayLibrary=<path of libnimarray.a>`. A compatibility module: the one place that
## reads the switch.
when defined(nimarrayLibrary):
  when defined(js):
    {.error: "a page has no library to link: build it without -d:nimarrayLibrary".}
  import ../backends/linked
  export linked
else:
  import ../backends/cpu
  export cpu
