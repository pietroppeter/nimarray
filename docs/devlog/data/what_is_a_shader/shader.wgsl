// What stands around a formula to make it a shader. The page puts the line that you choose in place of FORMULA.
struct Frame {
  size: vec2f,      // the picture's width and height, in pixels
  time: f32,        // seconds since the start
  many: f32,        // how many waves
  low: vec4f,       // the colours of -1, 0 and 1
  middle: vec4f,
  high: vec4f,
}
@group(0) @binding(0) var<uniform> frame: Frame;

fn value(x: f32, y: f32, time: f32, many: f32) -> f32 {
  return FORMULA;
}

fn at(place: vec2f) -> f32 {
  let x = (2.0 * place.x - frame.size.x) / frame.size.y;
  let y = (frame.size.y - 2.0 * place.y) / frame.size.y;
  return value(x, y, frame.time, frame.many);
}

// A shader for a picture: the GPU calls it once for each pixel, with the pixel's place, and paints what it returns.
@fragment fn pixel(@builtin(position) place: vec4f) -> @location(0) vec4f {
  let v = clamp(at(place.xy), -1.0, 1.0);
  return mix(frame.middle, select(frame.low, frame.high, v > 0.0), abs(v));
}

// The GPU paints triangles, so somebody has to say where one is: this one is larger than the picture and covers it all.
@vertex fn corner(@builtin(vertex_index) i: u32) -> @builtin(position) vec4f {
  return vec4f(f32(i & 1u) * 4.0 - 1.0, f32(i >> 1u) * 4.0 - 1.0, 0.0, 1.0);
}
