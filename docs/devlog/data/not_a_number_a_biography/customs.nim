## Seven questions to a GPU about a NaN, as formulas of WGSL, and what the rules of IEEE 754 answer. Used by app.nim in the
## reader's page and by the page itself, which has the answers of three machines from the post *The plan for a GPU*.
import std/strutils

type Question* = object
  name*: string           ## as the reader sees it
  formula*: string        ## a number, from `a`
  rule*: string           ## what IEEE 754 says; the largest has two rules, and either is right

const questions* = [
  Question(name: "a == a", formula: "select(0.0, 1.0, a == a)", rule: "false"),
  Question(name: "a &lt; 1 or a ≥ 1", formula: "select(0.0, 1.0, a < 1.0 || a >= 1.0)", rule: "false"),
  Question(name: "a + 1", formula: "a + 1.0", rule: "NaN"),
  Question(name: "a * 0", formula: "a * 0.0", rule: "NaN"),
  Question(name: "a − a", formula: "a - a", rule: "NaN"),
  Question(name: "max(a, 1)", formula: "max(a, 1.0)", rule: "NaN or 1"),
  Question(name: "its bits", formula: "select(0.0, 1.0, (bitcast<u32>(a) & 0x7fffffffu) > 0x7f800000u)", rule: "NaN")]

proc kernel*(): string =
  ## One kernel for all: question k is answered in place k.
  result = """@group(0) @binding(0) var<storage, read> x: array<f32>;
@group(0) @binding(1) var<storage, read_write> o: array<f32>;
@compute @workgroup_size(1) fn main() {
"""
  for k, q in questions: result.add "  { let a = x[" & $k & "]; o[" & $k & "] = " & q.formula & "; }\n"
  result.add "}\n"

func answer*(k: int; x: float): string =
  ## The number that came back, in words.
  if k in [0, 1]: (if x == 1: "true" else: "false")
  elif k == 6: (if x == 1: "NaN" else: "a number")
  elif x != x: "NaN"
  elif x == float(int(x)): $int(x)
  else: formatFloat(x, ffDecimal, 3)

func follows*(k: int; words: string): bool =
  ## Whether an answer is the one of the rules.
  words in questions[k].rule.split(" or ")
