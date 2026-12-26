## The library and its C program (client.c) as one program, for a tool that must see the code of both: `sh tools/lengi.sh library`.
import narry/capi
import std/os

const here = currentSourcePath().parentDir
{.passC: "-I" & here.parentDir.parentDir & "/src/narry".}
{.compile("client.c", "-Dmain=client_main").}
proc clientMain(): cint {.importc: "client_main", cdecl.}
quit clientMain()
