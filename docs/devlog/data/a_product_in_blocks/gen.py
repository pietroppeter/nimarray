"""Writes the kernels tried for a matrix product, all for two tables of float32 that lie row after row, with nothing between them.
told: rows, middle, columns. python3 gen.py FOLDER"""
import sys, os
out = sys.argv[1]
vec = lambda v: f"vec4<f32>" if v else "f32"
def heads(v, more=""):
    return f"""{more}@group(0) @binding(0) var<storage, read> xs: array<{vec(v)}>;
@group(0) @binding(1) var<storage, read> ys: array<{vec(v)}>;
@group(0) @binding(2) var<storage, read_write> zs: array<{vec(v)}>;
@group(0) @binding(3) var<storage, read> told: array<i32>;
"""
K = {}
# groups: how many workers along (columns, rows) the program asks for, as "columns rows" of the answer that a group makes
K["plain"] = ("8 8", heads(0) + """@compute @workgroup_size(8, 8)
fn main(@builtin(global_invocation_id) id: vec3u) {
  let row = i32(id.y); let col = i32(id.x);
  if (row >= told[0] || col >= told[2]) { return; }
  var s = 0f;
  for (var k = 0; k < told[1]; k++) { s += xs[row * told[1] + k] * ys[k * told[2] + col]; }
  zs[row * told[2] + col] = s;
}
""")
def fours(rows, wx, wy):
    r = range(rows)
    return (f"{4*wx} {rows*wy}", heads(1) + f"""@compute @workgroup_size({wx}, {wy})
fn main(@builtin(global_invocation_id) id: vec3u) {{
  let row = i32(id.y) * {rows}; let col = i32(id.x);
  let ka = told[1] / 4; let nb = told[2] / 4;
""" + "".join(f"  var s{i} = vec4f();\n" for i in r) + """  for (var k = 0; k < ka; k++) {
    let y0 = ys[(4 * k) * nb + col]; let y1 = ys[(4 * k + 1) * nb + col]; let y2 = ys[(4 * k + 2) * nb + col]; let y3 = ys[(4 * k + 3) * nb + col];
""" + "".join(f"    let x{i} = xs[(row + {i}) * ka + k]; s{i} += x{i}.x * y0; s{i} += x{i}.y * y1; s{i} += x{i}.z * y2; s{i} += x{i}.w * y3;\n" for i in r) +
    "  }\n" + "".join(f"  if (col < nb && row + {i} < told[0]) {{ zs[(row + {i}) * nb + col] = s{i}; }}\n" for i in r) + "}\n")
K["block4x4"] = fours(4, 8, 8)
K["block8x4"] = fours(8, 8, 4)
def loose(rows, cols, wx, wy):
    """The same blocks from numbers read one at a time, with a stride along each axis, as narry's arrays lie."""
    r, q = range(rows), range(cols // 4)
    ks = range(4)
    y = "".join(f"    let y{k}{j} = vec4f(" + ", ".join(f"ys[b{k} + {4*j+c} * told[6]]" for c in range(4)) + ");\n" for k in ks for j in q)
    return (f"{cols*wx} {rows*wy}", heads(0) + f"""@compute @workgroup_size({wx}, {wy})
fn main(@builtin(global_invocation_id) id: vec3u) {{
  let row = i32(id.y) * {rows}; let col = i32(id.x) * {cols};
  if (row >= told[0] || col >= told[2]) {{ return; }}
""" + "".join(f"  var s{i}{j} = vec4f();\n" for i in r for j in q) + "".join(f"  var a{i} = (row + {i}) * told[3];\n" for i in r) + """  var b0 = col * told[6];
  for (var k = 0; k < told[1]; k += 4) {
    let b1 = b0 + told[5]; let b2 = b1 + told[5]; let b3 = b2 + told[5];
""" + y + "".join(f"    let x{i} = vec4f(xs[a{i}], xs[a{i} + told[4]], xs[a{i} + 2 * told[4]], xs[a{i} + 3 * told[4]]); a{i} += 4 * told[4];\n" for i in r) +
    "".join(f"    s{i}{j} += x{i}.x * y0{j}; s{i}{j} += x{i}.y * y1{j}; s{i}{j} += x{i}.z * y2{j}; s{i}{j} += x{i}.w * y3{j};\n" for i in r for j in q) +
    "    b0 = b3 + told[5];\n  }\n" + "".join(f"  if (row + {i} < told[0] && col + {4*j+c} < told[2]) {{ zs[(row + {i}) * told[2] + col + {4*j+c}] = s{i}{j}[{c}]; }}\n" for i in r for j in q for c in range(4)) + "}\n")
K["loose4x4"] = loose(4, 4, 8, 8)
K["loose8x4"] = loose(8, 4, 8, 8)
K["loose4x8"] = loose(4, 8, 8, 8)
K["loose8x8"] = loose(8, 8, 8, 8)
def tiles(rows, bn, depth, wx, wy):
    """A group makes `rows` of the answer by `bn` columns; the two tiles it reads are in its own memory."""
    per = rows // wy
    r = range(per)
    return (f"{bn} {rows}", heads(1) + f"""var<workgroup> xt: array<vec4f, {rows * depth // 4}>;
var<workgroup> yt: array<vec4f, {depth * bn // 4}>;
@compute @workgroup_size({wx}, {wy})
fn main(@builtin(workgroup_id) g: vec3u, @builtin(local_invocation_index) me: u32, @builtin(local_invocation_id) l: vec3u) {{
  let ka = told[1] / 4; let nb = told[2] / 4;
  let row = i32(g.y) * {rows}; let col = i32(g.x) * {bn // 4};
  let mine = i32(l.y) * {per}; let c = i32(l.x);
""" + "".join(f"  var s{i} = vec4f();\n" for i in r) + f"""  for (var k = 0; k < ka; k += {depth // 4}) {{
    for (var j = i32(me); j < {rows * depth // 4}; j += {wx * wy}) {{ xt[j] = xs[(row + j / {depth // 4}) * ka + k + j % {depth // 4}]; }}
    for (var j = i32(me); j < {depth * bn // 4}; j += {wx * wy}) {{ yt[j] = ys[(4 * k + j / {bn // 4}) * nb + col + j % {bn // 4}]; }}
    workgroupBarrier();
    for (var j = 0; j < {depth // 4}; j++) {{
      let y0 = yt[(4 * j) * {bn // 4} + c]; let y1 = yt[(4 * j + 1) * {bn // 4} + c]; let y2 = yt[(4 * j + 2) * {bn // 4} + c]; let y3 = yt[(4 * j + 3) * {bn // 4} + c];
""" + "".join(f"      let x{i} = xt[(mine + {i}) * {depth // 4} + j]; s{i} += x{i}.x * y0; s{i} += x{i}.y * y1; s{i} += x{i}.z * y2; s{i} += x{i}.w * y3;\n" for i in r) +
    "    }\n    workgroupBarrier();\n  }\n" + "".join(f"  if (col + c < nb && row + mine + {i} < told[0]) {{ zs[(row + mine + {i}) * nb + col + c] = s{i}; }}\n" for i in r) + "}\n")
K["tiles32"] = tiles(32, 32, 32, 8, 8)
K["tiles64"] = tiles(64, 64, 16, 16, 16)
def coop(rows, cols, groups, far):
    """The GPU's own product of 8 by 8. `far`: read from the GPU's memory; else the tiles are first in the group's memory (one group of 32 workers)."""
    R, C = range(rows // 8), range(cols // 8)
    s = heads(0, "enable wgpu_cooperative_matrix;\n")
    if not far: s += f"var<workgroup> xt: array<f32, {rows * 16}>;\nvar<workgroup> yt: array<f32, {cols * 16}>;\n"
    s += f"""@compute @workgroup_size(32)
fn main(@builtin(workgroup_id) g: vec3u, @builtin(local_invocation_index) me: u32) {{
  let ka = u32(told[1]); let nb = u32(told[2]);
  let row = g.y * {rows}u; let col = g.x * {cols}u;
""" + "".join(f"  var s{i}{j}: coop_mat8x8<f32, C>;\n" for i in R for j in C)
    if far:
        s += "  for (var k = 0u; k < ka; k += 8u) {\n"
        s += "".join(f"    let x{i} = coopLoad<coop_mat8x8<f32, A>>(&xs[(row + {8*i}u) * ka + k], ka);\n" for i in R)
        s += "".join(f"    let y{j} = coopLoad<coop_mat8x8<f32, B>>(&ys[k * nb + col + {8*j}u], nb);\n" for j in C)
        s += "".join(f"    s{i}{j} = coopMultiplyAdd(x{i}, y{j}, s{i}{j});\n" for i in R for j in C) + "  }\n"
    else:
        s += f"""  for (var k = 0u; k < ka; k += 16u) {{
    for (var j = me; j < {rows * 16}u; j += 32u) {{ xt[j] = xs[(row + j / 16u) * ka + k + j % 16u]; }}
    for (var j = me; j < {cols * 16}u; j += 32u) {{ yt[j] = ys[(k + j / {cols}u) * nb + col + j % {cols}u]; }}
    workgroupBarrier();
"""
        for q in (0, 1):
            s += "    {\n" + "".join(f"    let x{i} = coopLoad<coop_mat8x8<f32, A>>(&xt[{i*8*16 + 8*q}], 16u);\n" for i in R)
            s += "".join(f"    let y{j} = coopLoad<coop_mat8x8<f32, B>>(&yt[{8*q*cols + 8*j}], {cols}u);\n" for j in C)
            s += "".join(f"    s{i}{j} = coopMultiplyAdd(x{i}, y{j}, s{i}{j});\n" for i in R for j in C) + "    }\n"
        s += "    workgroupBarrier();\n  }\n"
    s += "".join(f"  coopStore(s{i}{j}, &zs[(row + {8*i}u) * nb + col + {8*j}u], nb);\n" for i in R for j in C) + "}\n"
    return (f"{cols} {rows}", s)
K["coop8"] = coop(8, 8, 1, True)
K["coop16"] = coop(16, 16, 1, True)
K["coop32"] = coop(32, 32, 1, True)
K["coop32x8"] = coop(32, 8, 1, True)
K["coop32near"] = coop(32, 32, 1, False)
os.makedirs(out, exist_ok=True)
for name, (groups, text) in K.items(): open(f"{out}/{name}.wgsl", "w").write(f"// {groups}\n{text}")
