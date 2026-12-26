// The same formula as a kernel: called once for each item of an array, it writes a number where the shader returned a colour.
@group(0) @binding(1) var<storage, read_write> answer: array<f32>;

@compute @workgroup_size(64) fn item(@builtin(global_invocation_id) id: vec3u) {
  let i = id.x;
  if (i >= arrayLength(&answer)) { return; }
  let columns = u32(frame.size.x);
  answer[i] = at(vec2f(f32(i % columns), f32(i / columns)) + 0.5);
}
