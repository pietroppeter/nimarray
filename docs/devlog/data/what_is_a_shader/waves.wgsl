// The same waves for a GPU, in WGSL. Here x and y are one number each, the place of one pixel, and so is the answer.
fn waves(x: f32, y: f32, time: f32, many: f32) -> f32 {
  var total = 0.0;
  for (var k = 0.0; k < many; k += 1.0) {
    let angle = 3.141592653589793 * k / many;
    total = total + cos(x * cos(angle) + y * sin(angle) + time);
  }
  return total / many;
}
