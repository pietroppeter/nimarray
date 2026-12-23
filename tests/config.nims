# A test is imported for its asserts, not for a name: Nim 2 would warn about each import.
# (Nimony does not read this file, and rejects the pragma that would say the same in all.nim.)
switch("warning", "UnusedImport:off")
