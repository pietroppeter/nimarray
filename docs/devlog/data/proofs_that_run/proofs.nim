## The proofs of "Notation as a Tool of Thought" (Kenneth Iverson, the Turing lecture of 1979),
## each as a chain of lines that must all give the same array. A procedure per proof, that is given what
## the proof starts from: a step has the line in APL as the printed lecture has it (in small letters), the reason
## the lecture gives, and the array the line makes in nimarray. chains.nim runs them on random arrays.
import nimarray
import ../iversons_examples_run_again/iverson
export iverson

type
  Step* = object
    apl*: string      ## the line of the lecture
    why*: string      ## the reason it gives for the step from the line before, "" for the first
    value*: Array     ## what the line answers in nimarray
  Chain* = seq[Step]

proc add*(chain: var Chain; value: Array; apl: string; why = "") =
  chain.add Step(apl: apl, why: why, value: value)

# ---- APL's words that nimarray spells another way

proc outer*(a, b: Array): Array {.raises: ArrayError.} =
  ## `a∘.×b`: every item of `a` times every item of `b`.
  tensordot(a, b, axes = 0)

proc under*(first: int; m: Array): Array {.raises: ArrayError.} =
  ## `first,[1]m`: a row of one number above the rows of `m`.
  concat([full(@[1, m.shape[1]], first, m.dtype), m], 0)

proc timesPower*(v, m: Array): Array {.raises: ArrayError.} =
  ## `v×.*m`: for each column of `m`, the product of `v` to those powers.
  prod(v[_, newaxis] ^ m, 0)

proc `&`*(a, b: Array): Array {.raises: ArrayError.} =
  ## `a,b`: one after the other, along the last axis; a single number is a list of one.
  let x = if a.ndim == 0: a.reshape(@[1]) else: a
  let y = if b.ndim == 0: b.reshape(@[1]) else: b
  concat([x, y], -1)

proc transposeBy*(k: seq[int]; a: Array): Array {.raises: ArrayError.} =
  ## `k⍉a`, the dyadic transpose: axis `i` of `a` becomes axis `k[i]` of the answer, counted from
  ## one. Two axes sent to the same place are walked together, along their diagonal.
  var order, places: seq[int] = @[]
  for place in 1 .. k.len:
    for axis in 0 ..< k.len:
      if k[axis] == place:
        order.add axis
        places.add place
  result = permuteDims(a, order)
  var i = places.len - 1
  while i > 0:
    if places[i] == places[i - 1]:            # two axes, n by n: one of n * n, and its items 0, n + 1, ...
      let n = result.shape[i]
      var shape = result.shape
      shape.delete(i)
      shape[i - 1] = n * n
      result = take(result.reshape(shape), arange(n) * (n + 1), i - 1)
    dec i

proc summarize*(v: Array): Array {.raises: ArrayError.} =
  ## `S v`: a row for each different item of `v`, with a 1 wherever it stands.
  astype(nub(v)[_, newaxis] == v, dtInt64)

proc ordered*(v: Array): Array {.raises: ArrayError.} =
  ## `OS v`: the same, the different items from the smallest.
  astype(uniqueValues(v)[_, newaxis] == v, dtInt64)

proc planes*(b: Array): Array {.raises: ArrayError.} =
  ## `DS b`: a square table cut in its diagonals, one to a plane: the main one, the one above it, ...
  let j = arange(b.shape[0])
  astype(j[_, newaxis, newaxis] == j - j[_, newaxis], b.dtype) * b

proc divided*(a, y: Array): Array {.raises: ArrayError.} =
  ## `a÷y`, that stays whole for whole numbers.
  if isdtype(a.dtype, "integral"): a // y else: a / y

# ---- Section 1.5: how a proof is written

proc sumOfTheFirst*(n: int): Chain {.raises: ArrayError.} =
  result = @[]
  let i = oneTo(n)
  result.add sum(i), "+/⍳n"
  result.add sum(flip(i)), "+/⌽⍳n", "+ is associative and commutative"
  result.add (sum(i) + sum(flip(i))) // 2, "((+/⍳n)+(+/⌽⍳n))÷2", "(x+x)÷2 ←→ x"
  result.add sum(i + flip(i)) // 2, "(+/((⍳n)+(⌽⍳n)))÷2", "+ is associative and commutative"
  result.add sum(full(@[n + 1], n)) // 2, "(+/((n+1)⍴n))÷2", "Lemma"
  result.add asarray((n + 1) * n) // 2, "((n+1)×n)÷2", "Definition of ×"

proc rowOfPascal*(n: int): Array {.raises: ArrayError.} =
  ## `bc n`, the program A.3, that calls itself in the lecture.
  result = ones(1, dtInt64)
  for _ in 1 .. n: result = nextRow(result)

proc sumOfBinomials*(n: int): Chain {.raises: ArrayError.} =
  result = @[]
  let zero = zeros(1, dtInt64)
  let x = rowOfPascal(n)
  let two = asarray(2)
  result.add sum(rowOfPascal(n + 1)), "+/bc n+1"
  result.add sum((x & zero) + (zero & x)), "+/(x,0)+(0,x←bc n)", "A.3"
  result.add sum(x & zero) + sum(zero & x), "(+/x,0)+(+/0,x)", "+ is associative and commutative"
  result.add sum(x) + sum(x), "(+/x)+(+/x)", "0+y ←→ y"
  result.add 2 * sum(x), "2×+/x", "y+y ←→ 2×y"
  result.add 2 * sum(rowOfPascal(n)), "2×+/bc n", "Definition of x"
  result.add 2 * two ^ n, "2×2*n", "Induction hypothesis"
  result.add two ^ (n + 1), "2*n+1", "Property of Power (*)"

proc deMorgan*(v: Array): Chain {.raises: ArrayError.} =
  ## `v` holds bools, one or more.
  result = @[]
  let first = v[0]
  let rest = v[1 .. _]
  result.add all(v), "∧/v"
  result.add first and all(rest), "(v[1])∧(∧/1↓v)", "A.6"
  result.add not (not first or not all(rest)), "~(~v[1])∨(~∧/1↓v)", "A.4"
  result.add not (not first or not not any(not rest)), "~(~v[1])∨(~~∨/~1↓v)", "A.5"
  result.add not (not first or any(not rest)), "~(~v[1])∨(∨/~1↓v)", "~~x ←→ x"
  result.add not any((not first) & (not rest)), "~∨/(~v[1]),(~1↓v)", "A.7"
  result.add not any(not (first & rest)), "~∨/~(v[1],1↓v)", "∨ distributes over ,"
  result.add not any(not v), "~∨/~v", "Definition of , (catenation)"

# ---- Sections 4.1 to 4.3: identities stated without a proof, a chain of two lines each

proc dualities*(a, b, c, m, n: Array): seq[Chain] {.raises: ArrayError.} =
  ## `a`, `b` and `c` are tables of bools, `c` of the shape of `a`; `m` and `n` are tables of numbers.
  result = @[]
  let (x, y) = (a[_, _, newaxis], b[newaxis, _, _])       # every row of a beside every column of b
  let (p, q) = (m[_, _, newaxis], n[newaxis, _, _])
  result.add @[Step(apl: "a∨.∧b", value: any(x and y, 1)),
               Step(apl: "~(~a)∧.∨(~b)", why: "Duality", value: not all(not x or not y, 1))]
  result.add @[Step(apl: "a∧.=b", value: all(x == y, 1)),
               Step(apl: "~(~a)∨.≠(~b)", why: "Duality", value: not any((not x) != (not y), 1))]
  result.add @[Step(apl: "a⌊.+b", value: min(p + q, 1)),
               Step(apl: "-(-a)⌈.+(-b)", why: "Duality", value: -max(-p + -q, 1))]
  result.add @[Step(apl: "a∧(~b)", value: a and not c),
               Step(apl: "a>b", why: "Table of cases", value: a > c)]
  result.add @[Step(apl: "(~a)∧b", value: not a and c),
               Step(apl: "a<b", why: "Table of cases", value: a < c)]
  result.add @[Step(apl: "(~a)∧(~b)", value: not a and not c),
               Step(apl: "a⍱b", why: "Table of cases", value: not (a or c))]

proc partitions*(v, w, m, a, u: Array; k, i, j: int): seq[Chain] {.raises: ArrayError.} =
  ## `v` is a list, `m` a table and `a` has three axes; `u` is a list of bools, as long as `v`.
  result = @[]
  let n = v.size
  result.add @[Step(apl: "×/v", value: prod(v)),
               Step(apl: "(×/k↑v)×(×/k↓v)", why: "Partition", value: prod(v[0 ..< k]) * prod(v[k ..< n]))]
  result.add @[Step(apl: "+/v,w", value: sum(v & w)),
               Step(apl: "(+/v)+(+/w)", why: "Partition", value: sum(v) + sum(w))]
  result.add @[Step(apl: "+/v", value: sum(v)),
               Step(apl: "(+/u/v)+(+/(~u)/v)", why: "Partition", value: sum(v[u]) + sum(v[not u]))]
  result.add @[Step(apl: "v+.×m", value: v ∙ m),
               Step(apl: "((k↑v)+.×(k,1↓⍴m)↑m)+(k↓v)+.×(k,0)↓m", why: "D.1",
                    value: (v[0 ..< k] ∙ m[0 ..< k, _]) + (v[k ..< n] ∙ m[k ..< n, _]))]
  result.add @[Step(apl: "(i,j)↓a+.×v", value: (a ∙ v)[i .. _, j .. _]),
               Step(apl: "((i,j,0)↓a)+.×v", why: "D.2", value: a[i .. _, j .. _, _] ∙ v)]

proc costly(v: Array): Array {.raises: ArrayError.} = v * v * v - 7 * v + 1

proc distributions*(v: Array; n: int): seq[Chain] {.raises: ArrayError.} =
  result = @[]
  result.add @[Step(apl: "f v", value: costly(v)),
               Step(apl: "(f N v)+.×S v", why: "D.5", value: costly(nub(v)) ∙ summarize(v)),
               Step(apl: "(f ON v)+.×OS v", why: "D.8", value: costly(uniqueValues(v)) ∙ ordered(v))]
  result.add @[Step(apl: "+/S+⌿T n", value: sum(summarize(sum(subsets(n), 0)), 1)),
               Step(apl: "(0,⍳n)!n", why: "Subsets", value: rowOfPascal(n))]

# ---- Section 4.4: × distributes over +, for any number of brackets

proc distributivity*(x, v, y, w: Array): Chain {.raises: ArrayError.} =
  ## `v` and `w` are lists of the same length, `x` and `y` one number each.
  result = @[]
  let c = x & v
  let d = y & w
  let t = subsets(w.size)
  let q = subsets(d.size)
  let z = under(0, t)
  let u = under(1, t)
  let one = y ^ 0
  result.add sum(timesPower(c, 1 - q) * timesPower(d, q)), "+/((c←x,v)×.*~q)×d×.*q←T⍴(d←y,w)"
  result.add sum(timesPower(c, 1 - (z & u)) * timesPower(d, z & u)), "+/(c×.*~z,u)×d×.*(z←0,[1] t),u←1,[1] t←T⍴w", "D.10"
  result.add sum((timesPower(c, 1 - z) & timesPower(c, 1 - u)) * (timesPower(d, z) & timesPower(d, u))),
    "+/((c×.*~z),c×.*~u)×(d×.*z),d×.*u", "Note 1"
  result.add sum((timesPower(c, 1 - z) & timesPower(c, 1 - u)) * ((one * timesPower(w, t)) & (y ^ 1 * timesPower(w, t)))),
    "+/((c×.*~z),c×.*~u)×((y*0)×w×.*t),(y*1)×w×.*t", "Note 2"
  result.add sum((timesPower(c, 1 - z) & timesPower(c, 1 - u)) * (timesPower(w, t) & (y * timesPower(w, t)))),
    "+/((c×.*~z),c×.*~u)×(w×.*t),y×w×.*t", "y*0 1 ←→ 1,y"
  result.add sum(((x * timesPower(v, 1 - t)) & timesPower(v, 1 - t)) * (timesPower(w, t) & (y * timesPower(w, t)))),
    "+/((x×v×.*~t),v×.*~t)×(w×.*t),y×w×.*t", "Note 2"
  result.add sum((x * (timesPower(v, 1 - t) * timesPower(w, t))) & (y * (timesPower(v, 1 - t) * timesPower(w, t)))),
    "+/(x×(v×.*~t)×w×.*t),(y×(v×.*~t)×w×.*t)", "Note 3"
  result.add sum((x * prod(v + w)) & (y * prod(v + w))), "+/(x××/v+w),(y××/v+w)", "Induction hypothesis"
  result.add sum((x & y) * prod(v + w)), "+/(x,y)××/v+w", "(x×s),(y×s) ←→ (x,y)×s"
  result.add prod((x + y) & (v + w)), "×/(x+y),(v+w)", "Definition of ×/"
  result.add prod((x & v) + (y & w)), "×/(x,v)+(y,w)", "+ distributes over ,"

# ---- Section 4.5: from the roots of a polynomial to its coefficients

proc newton*(x, r: Array): Chain {.raises: ArrayError.} =
  ## `x` is one number, `r` the roots.
  result = @[]
  let t = subsets(r.size)
  let p = timesPower(-r, t)
  let s = sum(1 - t, 0)
  let one = x.reshape(@[1])                              # the polynomial program takes a list
  result.add prod(x - r), "×/x-r"
  result.add prod(x + (-r)), "×/x+(-r)"
  result.add sum(prod(x ^ (1 - t), 0) * timesPower(-r, t)), "+/(x×.*~t)×(-r)×.*t←T⍴r", "D.9"
  result.add prod(x ^ (1 - t), 0) ∙ p, "(x×.*~t)+.×p←(-r)×.*t", "Def of +.×"
  result.add x ^ s ∙ p, "(x*s←+⌿~t)+.×p", "Note 1"
  result.add (x ^ uniqueValues(s) ∙ ordered(s)) ∙ p, "((x*ON s)+.×OS s)+.×p", "D.8"
  result.add x ^ uniqueValues(s) ∙ (ordered(s) ∙ p), "(x*ON s)+.×((OS s)+.×p)", "+.× is associative"
  result.add x ^ arange(r.size + 1) ∙ (ordered(s) ∙ p), "(x*0,⍳⍴r)+.×((OS s)+.×p)", "Note 2"
  result.add polynomials(ordered(s) ∙ p, one)[0], "((OS s)+.×p)P x", "B.1 (polynomial)"
  result.add polynomials(ordered(sum(1 - t, 0)) ∙ timesPower(-r, subsets(r.size)), one)[0],
    "((OS +⌿~t)+.×((-r)×.*t←T⍴r))P x", "Defs of s and p"

# ---- Sections 4.6 and 4.7: the matrix product

proc twoTransposes*(a: Array): Chain {.raises: ArrayError.} =
  ## `a` has three axes, the last two as long as each other.
  result = @[]
  let j = @[2, 1]
  let k = @[1, 2, 2]
  result.add transposeBy(j, transposeBy(k, a)), "j⍉k⍉a"
  result.add transposeBy(@[2, 1, 1], a), "(j[k])⍉a", "D.12"

proc productOverSum*(m, n, p: Array): Chain {.raises: ArrayError.} =
  result = @[]
  let j = @[1, 3, 3, 2]
  result.add m ∙ (n + p), "m+.×(n+p)"
  result.add sum(transposeBy(j, outer(m, n + p)), -1), "+/(j←1 3 3 2)⍉m∘.×n+p", "D.13"
  result.add sum(transposeBy(j, outer(m, n) + outer(m, p)), -1), "+/j⍉(m∘.×n)+(m∘.×p)", "× distributes over +"
  result.add sum(transposeBy(j, outer(m, n)) + transposeBy(j, outer(m, p)), -1), "+/(j⍉m∘.×n)+(j⍉m∘.×p)", "⍉ distributes over +"
  result.add sum(transposeBy(j, outer(m, n)), -1) + sum(transposeBy(j, outer(m, p)), -1),
    "(+/j⍉m∘.×n)+(+/j⍉m∘.×p)", "+ is associative and commutative"
  result.add (m ∙ n) + (m ∙ p), "(m+.×n)+(m+.×p)", "D.13"

proc productOfThree*(m, n, p: Array): Chain {.raises: ArrayError.} =
  ## Down from `m+.×(n+.×p)` to a sum over one table with six axes, and up again to `(m+.×n)+.×p`:
  ## the lecture goes down twice, and leaves the reasons of the second to the reader.
  result = @[]
  let j = @[1, 3, 3, 2]
  result.add m ∙ (n ∙ p), "m+.×(n+.×p)"
  result.add m ∙ sum(transposeBy(j, outer(n, p)), -1), "m+.×+/1 3 3 2⍉n∘.×p", "D.13"
  result.add sum(transposeBy(j, outer(m, sum(transposeBy(j, outer(n, p)), -1))), -1), "+/1 3 3 2⍉m∘.×+/1 3 3 2⍉n∘.×p", "D.13"
  result.add sum(transposeBy(j, sum(outer(m, transposeBy(j, outer(n, p))), -1)), -1),
    "+/1 3 3 2⍉+/m∘.×1 3 3 2⍉n∘.×p", "× distributes over +"
  result.add sum(transposeBy(j, sum(transposeBy(@[1, 2, 3, 5, 5, 4], outer(m, outer(n, p))), -1)), -1),
    "+/1 3 3 2⍉+/1 2 3 5 5 4⍉m∘.×n∘.×p", "Note 1"
  result.add sum(sum(transposeBy(@[1, 3, 3, 2, 4], transposeBy(@[1, 2, 3, 5, 5, 4], outer(m, outer(n, p)))), -1), -1),
    "+/+/1 3 3 2 4⍉1 2 3 5 5 4⍉m∘.×n∘.×p", "Note 2"
  result.add sum(sum(transposeBy(@[1, 3, 3, 4, 4, 2], outer(m, outer(n, p))), -1), -1), "+/+/1 3 3 4 4 2⍉m∘.×n∘.×p", "D.12"
  result.add sum(sum(transposeBy(@[1, 3, 3, 4, 4, 2], outer(outer(m, n), p)), -1), -1),
    "+/+/1 3 3 4 4 2⍉(m∘.×n)∘.×p", "× is associative"
  result.add sum(sum(transposeBy(@[1, 4, 4, 3, 3, 2], outer(outer(m, n), p)), -1), -1),
    "+/+/1 4 4 3 3 2⍉(m∘.×n)∘.×p", "+ is associative and commutative"
  result.add sum(sum(transposeBy(@[1, 3, 3, 2, 4], transposeBy(@[1, 5, 5, 2, 3, 4], outer(outer(m, n), p))), -1), -1),
    "+/+/1 3 3 2 4⍉1 5 5 2 3 4⍉(m∘.×n)∘.×p", "D.12"
  result.add sum(transposeBy(j, sum(transposeBy(@[1, 5, 5, 2, 3, 4], outer(outer(m, n), p)), -1)), -1),
    "+/1 3 3 2⍉+/1 5 5 2 3 4⍉(m∘.×n)∘.×p", "Note 2"
  result.add sum(transposeBy(j, outer(sum(transposeBy(j, outer(m, n)), -1), p)), -1), "+/1 3 3 2⍉(+/1 3 3 2⍉m∘.×n)∘.×p", "× distributes over +"
  result.add sum(transposeBy(j, outer(m, n)), -1) ∙ p, "(+/1 3 3 2⍉m∘.×n)+.×p", "D.13"
  result.add (m ∙ n) ∙ p, "(m+.×n)+.×p", "D.13"

# ---- Section 4.8: the product of two polynomials

proc productOfPolynomials*(b, c, x: Array): Chain {.raises: ArrayError.} =
  ## `x` is one number.
  result = @[]
  let one = x.reshape(@[1])
  let e = arange(b.size)
  let f = arange(c.size)
  result.add (polynomials(b, one) * polynomials(c, one))[0], "(b P x)×(c P x)"
  result.add sum(b * x ^ e) * sum(c * x ^ f), "(+/b×x*e←¯1+⍳⍴b)×(+/c×x*f←¯1+⍳⍴c)", "B.1"
  result.add sum(sum(outer(b * x ^ e, c * x ^ f), -1), -1), "+/+/(b×x*e)∘.×(c×x*f)", "Note 1"
  result.add sum(sum(outer(b, c) * outer(x ^ e, x ^ f), -1), -1), "+/+/(b∘.×c)×((x*e)∘.×(x*f))", "Note 2"
  result.add sum(sum(outer(b, c) * x ^ (e[_, newaxis] + f), -1), -1), "+/+/(b∘.×c)×(x*(e∘.+f))", "Note 3"

# ---- Section 4.9: the slope between two points of a polynomial

proc secant*(c, x, y: Array): Chain {.raises: ArrayError.} =
  ## The slope between `x` and `x+y`, for a list of `x` and one number `y` that is not zero.
  result = @[]
  let n = c.size
  let j = arange(n)
  let a = planes(binomials(n))                           # n planes of n by n
  let m = a ∙ c                                          # a row per power of y, a column per power of x
  let zero = (0 * y) ^ j                                 # 1 0 0 0: 0 to the power 0 is 1
  let rest = j[1 .. _]
  result.add divided(polynomials(c, x + y) - polynomials(c, x), y), "((c P x+y)-(c P x))÷y"
  result.add divided(polynomials(c, x + y) - polynomials(c, x + 0), y), "((c P x+y)-(c P x+0))÷y"
  result.add divided(polynomials(c, x + y) - polynomials(zero ∙ (a ∙ c), x), y),
    "((c P x+y)-((0*j)+.×(a←ds j∘.!j←¯1+⍳⍴c)+.×c) P x)÷y", "B.6"
  result.add divided(polynomials(y ^ j ∙ m, x) - polynomials(zero ∙ m, x), y), "((((y*j)+.×m) P x)-((0*j)+.×m←a+.×c) P x)÷y", "B.6"
  result.add divided(polynomials((y ^ j ∙ m) - (zero ∙ m), x), y), "((((y*j)+.×m)-(0*j)+.×m) P x)÷y", "P distributes over -"
  result.add divided(polynomials((y ^ j - zero) ∙ m, x), y), "((((y*j)-0*j)+.×m) P x)÷y", "+.× distributes over -"
  result.add divided(polynomials((0 * y & y ^ rest) ∙ m, x), y), "(((0,y*1↓j)+.×m) P x)÷y", "Note 1"
  result.add divided(polynomials(y ^ rest ∙ m[1 .. _, _], x), y), "(((y*1↓j)+.×1 0↓m) P x)÷y", "D.1"
  result.add divided(polynomials(y ^ rest ∙ (a[1 .. _, _, _] ∙ c), x), y), "(((y*1↓j)+.×(1 0 0↓a)+.×c) P x)÷y", "D.2"
  result.add polynomials(y ^ (rest - 1) ∙ (a[1 .. _, _, _] ∙ c), x), "((y*1↓j-1)+.×(1 0 0↓a)+.×c) P x", "(y*a)÷y ←→ y*a-1"
  result.add polynomials(y ^ arange(n - 1) ∙ (a[1 .. _, _, _] ∙ c), x), "((y*¯1+⍳¯1+⍴c)+.×(1 0 0↓a)+.×c) P x", "Def of j"
  result.add polynomials(tensordot(y ^ arange(n - 1), a[1 .. _, _, _], axes = 1) ∙ c, x), "(((y*¯1+⍳¯1+⍴c)+.×1 0 0↓a)+.×c) P x", "D.15"
