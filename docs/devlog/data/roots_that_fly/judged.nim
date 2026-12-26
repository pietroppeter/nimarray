## What the library's own judge of decompositions says of `eig` on the companion table of the roots 1 to 20, without balancing: it passes,
## though eighteen of the twenty eigenvalues are zero. For the post *Roots that fly*.
import nimarray
import roots
import ../../../../tools/[referee, decompositions]

proc toRef(label: string; a: Array): RefArg =
  let v = values(a)
  part(label, RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u))

proc judgedUnbalanced*(): Finding =
  ## The judge looks at what an answer must satisfy, so the answer itself says which parts, and of what shape, there should be.
  let table = companion(coefficients(arange(1, 21) * 1.0))
  let e = eig(table)
  let got = @[toRef("eigenvalues", e.eigenvalues), toRef("eigenvectors", e.eigenvectors)]
  judge(RefCase(function: "eig", label: "the roots 1 to 20", args: @[toRef("x", table)], answers: got), got)
