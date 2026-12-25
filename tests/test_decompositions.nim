## The judge of decompositions (tools/decompositions.nim) on the tables of reference/decompositions/: NumPy's answers
## pass, so do other right answers, and each wrong answer of tests/decomposition_answers.nim fails for its own reason. The library
## has no decomposition yet: the step that builds one compares it here.
import std/assertions
import ../tools/[referee, decompositions]
import decomposition_answers

when defined(nimony):
  import std/syncio

var tables = 0
var refusals = 0
var most = 0.0
for text in decompositionCases():
  let file = parseReference(text)
  assert file.problems.len == 0
  for c in file.cases:
    tables = tables + 1
    var got = c.answers
    if answerText(c, "raises") != "":
      refusals = refusals + 1
      got = @[refused()]
    let found = judge(c, got)
    if not found.ok: echo "ERROR " & c.function & " " & c.label & ": " & found.problems[0]
    assert found.ok
    if found.back > most: most = found.back
    if found.square > most: most = found.square
    if found.values > most: most = found.values
assert tables == 175 and refusals == 11
# NumPy is never more than a tenth of what is allowed away
assert most < allowed / 9.0

for t in rightAnswers():
  let found = judge(t.c, t.got)
  if not found.ok: echo "ERROR refused: " & t.what & ": " & found.problems[0]
  assert found.ok

for t in wrongAnswers():
  let found = judge(t.c, t.got)
  var said = false
  for p in found.problems:
    if p == t.complaint: said = true
  if found.ok or not said:
    echo "ERROR not found: " & t.what
    for p in found.problems: echo "  " & p
  assert not found.ok and said
