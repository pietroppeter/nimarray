## The kernel that narry writes for `tanh(a * b) + 0.01 * a`, as text. `sh tools/gpu.sh r docs/devlog/data/one_kernel_for_a_whole_formula/text.nim`
import narry/[dtypes, ops]
import narry/backends/gpu/kernels

proc read(k: int): Arg = Arg(kind: akRead, at: k)
proc step(k: int): Arg = Arg(kind: akStep, at: k)

proc one(what: int; text: string; args: seq[Arg]): Step = Step(what: what, text: text, args: args, source: dtFloat32, answer: dtFloat32)

let recipe = Recipe(
  rooms: @[dtFloat32, dtFloat32],      # a and b
  reads: @[0, 1],
  told: @[dtFloat32],                  # 0.01
  steps: @[
    one(64 + ord(bMultiply), formula(bMultiply, dtFloat32), @[read(0), read(1)]),
    one(ord(uTanh), formula(uTanh, dtFloat32), @[step(0)]),
    one(64 + ord(bMultiply), formula(bMultiply, dtFloat32), @[Arg(kind: akTold, at: 0), read(0)]),
    one(64 + ord(bAdd), formula(bAdd, dtFloat32), @[step(1), step(2)])])
echo "name: ", nameOf(recipe, "i1.3")
echo itemKernel(recipe, dtFloat32, flat = true, over = false)
