# The build of playdate-nim: flags, the linker script and the memory of the console, all from the SDK.
include playdate/build/config
switch("path", currentSourcePath().parentDir() / "../../../../../src")     # nimarray's
