## Internal: the functions of the standard for a GPU that has only 32 bits, as text in WGSL, WebGPU's language. They are in the program
## as they are here, and each kernel takes the ones it needs (`needed` in `kernels.nim`).
##
## From the post *A right answer in float32* (decision 0117): a GPU's own functions fail the judge of `tools/judge32.nim`, and these
## pass it on the machines that were asked. They use + - *, a division and a square root that may be a little wrong, whole
## numbers, and the bits of a number: bring x into a small range, a short polynomial there, and back.
const carefulText* = """
// ---- Bits

var<private> not_a_number: u32 = 0x7fc00000u;      // variables, since WGSL refuses these two as constants
var<private> infinite: u32 = 0x7f800000u;

fn bits(x: f32) -> u32 { return bitcast<u32>(x); }
fn num(b: u32) -> f32 { return bitcast<f32>(b); }
fn size_bits(x: f32) -> u32 { return bitcast<u32>(x) & 0x7fffffffu; }
fn size(x: f32) -> f32 { return bitcast<f32>(bitcast<u32>(x) & 0x7fffffffu); }
fn is_nan(x: f32) -> bool { return size_bits(x) > 0x7f800000u; }
fn is_inf(x: f32) -> bool { return size_bits(x) == 0x7f800000u; }
fn is_zero(x: f32) -> bool { return size_bits(x) == 0u; }
fn minus(x: f32) -> bool { return (bits(x) >> 31u) == 1u; }
fn sign_of(y: f32, x: f32) -> f32 { return num((bits(y) & 0x7fffffffu) | (bits(x) & 0x80000000u)); }
fn has_minus(x: f32) -> bool { return minus(x) && !is_nan(x); }        // of what is not a number the sign says nothing
fn c_copysign(x: f32, y: f32) -> f32 { return num(size_bits(x) | select(0u, 0x80000000u, has_minus(y))); }
fn nan() -> f32 { return num(not_a_number); }
fn inf() -> f32 { return num(infinite); }

// y times 2^k, for y neither 0 nor tiny: k is added to the exponent, in the bits. (Two multiplications by powers of two are not the
// same: a compiler may multiply the two powers first, and 2^64 times 2^64 is infinite. Apple's does.)
fn up(y: f32, k: i32) -> f32 {
  let e = i32(size_bits(y) >> 23u) + k;
  if (e >= 255) { return inf(); }
  if (e > 0) { return num(bits(y) + (bitcast<u32>(k) << 23u)); }
  if (e < -30) { return 0.0; }
  return num(bits(y) + (bitcast<u32>(k + 32) << 23u)) * 2.32830644e-10;
}

// x as a whole number of 24 bits times 2^e, also when it is below the smallest normal number
struct Whole { m: u32, e: i32 }
fn whole(x: f32) -> Whole {
  let b = size_bits(x);
  if (b >= 0x00800000u) { return Whole((b & 0x7fffffu) | 0x800000u, i32(b >> 23u) - 150); }
  let z = countLeadingZeros(b) - 8u;
  return Whole(b << z, -149 - i32(z));
}

// the product of two u32, whole: x is the upper half
fn wide(a: u32, b: u32) -> vec2u {
  let al = a & 0xffffu; let ah = a >> 16u;
  let bl = b & 0xffffu; let bh = b >> 16u;
  let ll = al * bl; let lh = al * bh; let hl = ah * bl;
  let mid = (ll >> 16u) + (lh & 0xffffu) + (hl & 0xffffu);
  return vec2u(ah * bh + (lh >> 16u) + (hl >> 16u) + (mid >> 16u), (mid << 16u) | (ll & 0xffffu));
}

// ---- Division and square root, to the last bit

// the bits of the float32 nearest to q / 2^24 * 2^e, for q of 25 bits; `more` says that something was left out. The answer stays a whole
// number until the last moment: as a float32, on DirectX a zero lost its sign on the way
fn packed(q0: u32, more0: bool, e: i32, sign: u32) -> u32 {
  var q = q0; var more = more0; var biased = e + 127;
  if (biased > 254) { return infinite | sign; }
  if (biased < 1) {
    let extra = u32(1 - biased);
    if (extra > 25u) { return sign; }
    more = more || (q & ((1u << extra) - 1u)) != 0u;
    q = q >> extra;
    biased = 1;
    let m = (q >> 1u) + select(0u, 1u, (q & 1u) == 1u && (more || (q & 2u) != 0u));
    return m | sign;
  }
  let m = (q >> 1u) + select(0u, 1u, (q & 1u) == 1u && (more || (q & 2u) != 0u));
  return ((u32(biased - 1) << 23u) + m) | sign;
}

fn divided(a: f32, b: f32) -> u32 {
  let sign = (bits(a) ^ bits(b)) & 0x80000000u;
  if (is_nan(a) || is_nan(b) || (is_inf(a) && is_inf(b)) || (is_zero(a) && is_zero(b))) { return not_a_number; }
  if (is_inf(a) || is_zero(b)) { return infinite | sign; }
  if (is_inf(b) || is_zero(a)) { return sign; }
  let x = whole(a); let y = whole(b);
  let less = x.m < y.m;
  let shift = select(24u, 25u, less);
  // the GPU's own division is a few units away: what it leaves over, in whole numbers, says how many
  var q = u32(f32(x.m) / f32(y.m) * select(16777216.0, 33554432.0, less));
  var left = i32((x.m << shift) - q * y.m);         // wraps around, and the difference is right
  let d = i32(y.m);
  for (var i = 0; i < 16 && left < 0; i++) { q -= 1u; left += d; }
  for (var i = 0; i < 16 && left >= d; i++) { q += 1u; left -= d; }
  return packed(q, left != 0, x.e - y.e - select(0, 1, less), sign);
}
fn c_divide(a: f32, b: f32) -> f32 { return num(divided(a, b)); }

fn c_sqrt(x: f32) -> f32 {
  if (is_nan(x) || is_zero(x)) { return x; }
  if (minus(x)) { return nan(); }
  if (is_inf(x)) { return x; }
  let w = whole(x);
  let odd = (w.e & 1) != 0;
  let m = select(w.m << 2u, w.m << 1u, odd);        // 25 or 26 bits, and an even power of two beside it
  let e = select(w.e - 2, w.e - 1, odd);
  var q = u32(sqrt(f32(m)) * 4096.0);
  var left = i32((m << 24u) - q * q);
  for (var i = 0; i < 16 && left < 0; i++) { q -= 1u; left += i32(2u * q + 1u); }
  for (var i = 0; i < 16 && left > i32(2u * q); i++) { left -= i32(2u * q + 1u); q += 1u; }
  return num(packed(q, left != 0, e / 2 + 12, 0u));
}

// ---- Exponentials

fn exp_poly(r: f32) -> f32 { return r + r * r * (0.5 + r * (0.166665183 + r * (0.0416662042 + r * (0.00836895371 + r * 0.00139506003)))); }

// e^x times 2^j
fn exp_up(x: f32, j: i32) -> f32 {
  if (is_nan(x)) { return x; }
  if (x > 90.0) { return inf(); }
  if (x < -105.0) { return 0.0; }
  let k = floor(x * 1.44269504 + 0.5);
  let r = (x - k * 0.693145752) - k * 1.42860677e-6;
  let n = i32(k) + j;
  if (n > 128) { return inf(); }
  return up(1.0 + exp_poly(r), n);
}
fn c_exp(x: f32) -> f32 { return exp_up(x, 0); }

fn c_expm1(x: f32) -> f32 {
  if (is_nan(x) || is_zero(x)) { return x; }
  if (x > 90.0) { return inf(); }
  if (x < -18.0) { return -1.0; }
  let k = floor(x * 1.44269504 + 0.5);
  let r = (x - k * 0.693145752) - k * 1.42860677e-6;
  let m = r + r * r * (0.5 + r * (0.166666668 + r * (0.0416663533 + r * (0.00833327392 + r * (0.00139411161 + r * 0.000199137065)))));
  let n = i32(k);
  if (n == 0) { return m; }
  if (n > 24) { return up(1.0 + m, n); }
  return up(m + (1.0 - up(1.0, -n)), n);
}

// ---- Logarithms

// log(1 + f), for 1 + f between 0.7 and 1.42
fn log_near(f: f32) -> f32 {
  let s = f / (2.0 + f);
  let z = s * s;
  let r = z * (0.666666656 + z * (0.400003456 + z * (0.285366028 + z * 0.235963342)));
  let h = 0.5 * f * f;
  return f - (h - s * (h + r));
}
// x is (1 + f) times 2^k
struct Split { f: f32, k: f32 }
fn split(x: f32) -> Split {
  let w = whole(x);
  let high = w.m >= 0xb504f3u;                       // above 1.414: half of it, and one more power
  let m = num((w.m & 0x7fffffu) | select(0x3f800000u, 0x3f000000u, high));
  return Split(m - 1.0, f32(w.e + 23 + select(0, 1, high)));
}
// what the logarithm of a number that has none is
fn log_odd(x: f32) -> bool { return size_bits(x) >= 0x7f800000u || bits(x) == 0u || minus(x); }
fn log_of_odd(x: f32) -> f32 {
  if (is_zero(x)) { return -inf(); }
  if (is_nan(x) || !minus(x)) { return x; }
  return nan();
}
// the logarithm of x times 2^j
fn log_up(x: f32, j: f32) -> f32 {
  let p = split(x);
  let k = p.k + j;
  return k * 0.693145752 + (log_near(p.f) + k * 1.42860677e-6);
}
fn c_log(x: f32) -> f32 {
  if (log_odd(x)) { return log_of_odd(x); }
  return log_up(x, 0.0);
}
fn c_log2(x: f32) -> f32 {
  if (log_odd(x)) { return log_of_odd(x); }
  let p = split(x);
  return p.k + log_near(p.f) * 1.44269504;
}
fn c_log10(x: f32) -> f32 {
  if (log_odd(x)) { return log_of_odd(x); }
  let p = split(x);
  return p.k * 0.301025391 + (p.k * 4.60503907e-6 + log_near(p.f) * 0.434294482);
}
fn c_log1p(x: f32) -> f32 {
  if (is_nan(x) || is_zero(x)) { return x; }
  if (x < -1.0) { return nan(); }
  if (x == -1.0) { return -inf(); }
  if (is_inf(x)) { return x; }
  if (x > -0.29 && x < 0.41) { return log_near(x); }
  let p = split(1.0 + x);
  if (p.k > 24.0) { return log_up(x, 0.0); }
  // 1 + x was rounded, and p.f with it: the same number from x itself loses nothing
  let one = up(1.0, -i32(p.k));
  let f = x * one + (one - 1.0);
  return p.k * 0.693145752 + (log_near(f) + p.k * 1.42860677e-6);
}
fn c_logaddexp(a: f32, b: f32) -> f32 {
  if (is_nan(a) || is_nan(b)) { return nan(); }
  if (bits(a) == bits(b)) { if (is_inf(a)) { return a; } return a + 0.693147181; }
  let hi = max(a, b); let lo = min(a, b);
  if (is_inf(hi) || is_inf(lo)) { return no_minus_zero(hi); }
  let d = lo - hi;
  if (d < -0.9) { return hi + c_log1p(c_exp(d)); }
  // log(1 + e^d) is log 2, half of d, and the logarithm of the cosine hyperbolic of that half: its series
  let z = d * d;
  return hi + (0.693147181 + (0.5 * d + z * (0.125 + z * (-0.00520833333 + z * (0.000347222222 + z * (-2.63516865e-05 + z * (2.13569224e-06 + z * -1.80322988e-07)))))));
}

// ---- Sine, cosine, tangent

// 2 / pi in binary, after 32 zeros
const two_over_pi = array<u32, 9>(0u, 0xa2f9836eu, 0x4e441529u, 0xfc2757d1u, 0xf534ddc0u, 0xdb629599u, 0x3c439041u, 0xfe5163abu, 0xdebbc561u);

// |x| is n quarter turns and r. In whole numbers: only the bits of 2 / pi that matter for this x are multiplied
struct Turned { n: u32, r: f32 }
fn turned(x: f32) -> Turned {
  let b = size_bits(x);
  if (b <= 0x3f490fdbu) { return Turned(0u, num(b)); }
  let m = (b & 0x7fffffu) | 0x800000u;
  let at = (b >> 23u) - 120u;
  var words = two_over_pi;
  let i = at >> 5u; let o = at & 31u;
  var w2 = words[i]; var w1 = words[i + 1u]; var w0 = words[i + 2u];
  if (o > 0u) {
    w2 = (w2 << o) | (w1 >> (32u - o));
    w1 = (w1 << o) | (w0 >> (32u - o));
    w0 = (w0 << o) | (words[i + 3u] >> (32u - o));
  }
  let p0 = wide(m, w0); let p1 = wide(m, w1);
  let r1 = p1.y + p0.x;
  let r2 = m * w2 + p1.x + select(0u, 1u, r1 < p0.x);
  let n = (r2 + 0x20000000u) >> 30u;
  var hi = r2 - (n << 30u); var lo = r1;
  let below = (hi >> 31u) == 1u;
  if (below) { lo = ~lo; hi = ~hi; }
  var z = countLeadingZeros(hi);
  var v = lo;
  if (z == 32u) { z = 32u + countLeadingZeros(lo); v = lo << (z - 32u); }
  else if (z > 0u) { v = (hi << z) | (lo >> (32u - z)); }
  else { v = hi; }
  let one = num((97u - z) << 23u);                   // 2^(-30 - z)
  // times half a turn's half, whose own error is given back in the second part
  let r = f32(v >> 8u) * (one * 402.123871) + (f32(v & 0xffu) * (one * 1.57079637) - f32(v >> 8u) * (one * 1.11901154e-5));
  return Turned(n & 3u, select(r, -r, below));
}
fn sin_near(r: f32) -> f32 { let z = r * r; return r + r * z * (-0.166666666 + z * (0.00833332937 + z * (-0.00019839331 + z * 2.7182744e-06))); }
fn cos_near(r: f32) -> f32 { let z = r * r; return 1.0 - (0.5 * z - z * z * (0.0416666666 + z * (-0.00138888837 + z * (2.47995159e-05 - z * 2.72098918e-07)))); }

fn c_sin(x: f32) -> f32 {
  if (size_bits(x) >= 0x7f800000u) { return nan(); }
  if (size_bits(x) < 0x39000000u) { return x; }
  let t = turned(x);
  let y = select(sin_near(t.r), cos_near(t.r), (t.n & 1u) == 1u);
  return select(y, -y, ((t.n & 2u) != 0u) != minus(x));
}
fn c_cos(x: f32) -> f32 {
  if (size_bits(x) >= 0x7f800000u) { return nan(); }
  let t = turned(x);
  let y = select(cos_near(t.r), sin_near(t.r), (t.n & 1u) == 1u);
  return select(y, -y, t.n == 1u || t.n == 2u);
}
fn c_tan(x: f32) -> f32 {
  if (size_bits(x) >= 0x7f800000u) { return nan(); }
  if (size_bits(x) < 0x39000000u) { return x; }
  let t = turned(x);
  let s = sin_near(t.r); let c = cos_near(t.r);
  let turned_over = (t.n & 1u) == 1u;
  let y = c_divide(select(s, -c, turned_over), select(c, s, turned_over));
  return select(y, -y, minus(x));
}

// ---- The way back from them

fn asin_near(x: f32, z: f32) -> f32 { return x + x * z * (0.166666599 + z * (0.0750051213 + z * (0.044515471 + z * (0.0318198193 + z * (0.0143938057 + z * 0.0375781568))))); }

fn c_asin(x: f32) -> f32 {
  let a = size(x);
  if (is_nan(x) || a > 1.0) { return nan(); }
  if (size_bits(x) < 0x39000000u) { return x; }
  if (a < 0.5) { return asin_near(x, x * x); }
  let z = 0.5 * (1.0 - a);
  let y = 1.57079637 - (2.0 * asin_near(sqrt(z), z) + 4.37113883e-8);
  return select(y, -y, minus(x));
}
fn c_acos(x: f32) -> f32 {
  let a = size(x);
  if (is_nan(x) || a > 1.0) { return nan(); }
  if (a < 0.5) { return 1.57079637 - (asin_near(x, x * x) + 4.37113883e-8); }
  let z = 0.5 * (1.0 - a);
  let y = 2.0 * asin_near(sqrt(z), z);
  return select(y, 3.14159274 - (y + 8.74227766e-8), minus(x));
}
fn atan_near(t: f32) -> f32 { let z = t * t; return t + t * z * (-0.333333154 + z * (0.19998484 + z * (-0.142437383 + z * (0.105951364 - z * 0.0608114829)))); }
fn atan_plus(a: f32) -> f32 {                        // for a >= 0
  if (a > 2.41421356) { return 1.57079637 - (atan_near(1.0 / a) + 4.37113883e-8); }
  if (a > 0.414213562) { return 0.785398185 + (atan_near((a - 1.0) / (a + 1.0)) - 2.18556941e-8); }
  return atan_near(a);
}
fn c_atan(x: f32) -> f32 {
  if (is_nan(x) || size_bits(x) < 0x39000000u) { return x; }
  if (size_bits(x) > 0x4c800000u) { return sign_of(1.57079637, x); }
  return sign_of(atan_plus(size(x)), x);
}
fn c_atan2(y: f32, x: f32) -> f32 {
  if (is_nan(x) || is_nan(y)) { return nan(); }
  let steep = size_bits(y) > size_bits(x);
  let hi = select(x, y, steep); let lo = select(y, x, steep);
  var t = 0.0;
  if (is_inf(lo)) { t = 0.785398185; }
  else if (!is_zero(lo) && !is_inf(hi)) {
    // near the ends of what a float32 can hold, both are moved to the middle first
    let p = whole(lo); let q = whole(hi);
    let apart = p.e - q.e;
    if (apart > -60) { t = atan_plus(up(f32(p.m) / f32(q.m), apart)); }
    else if (!steep && !minus(x)) { t = up(f32(p.m) / f32(q.m), max(apart, -200)); }
  }
  if (steep) { t = select(1.57079637 - (t + 4.37113883e-8), 1.57079637 + (t - 4.37113883e-8), minus(x)); }
  else if (minus(x)) { t = 3.14159274 - (t + 8.74227766e-8); }
  return sign_of(t, y);
}

// ---- The hyperbolic ones

fn c_sinh(x: f32) -> f32 {
  if (is_nan(x) || size_bits(x) < 0x39000000u) { return x; }
  let a = size(x);
  if (a < 1.0) { let z = x * x; return x + x * z * (0.166666665 + z * (0.0083333506 + z * (0.000198360662 + z * 2.81743965e-06))); }
  var t = exp_up(a, -1);
  if (a <= 12.0) { t -= 0.25 / t; }
  return select(t, -t, x < 0.0);
}
fn c_cosh(x: f32) -> f32 {
  if (is_nan(x)) { return x; }
  let a = size(x);
  let t = exp_up(a, -1);
  if (a > 12.0) { return t; }
  return t + 0.25 / t;
}
fn c_tanh(x: f32) -> f32 {
  if (is_nan(x) || size_bits(x) < 0x39000000u) { return x; }
  let a = size(x);
  if (a > 10.0) { return sign_of(1.0, x); }
  if (a > 0.55) { return sign_of(1.0 - 2.0 / (exp_up(2.0 * a, 0) + 1.0), x); }
  let z = x * x;
  return x + x * z * (-0.333333327 + z * (0.133332946 + z * (-0.0539597822 + z * (0.0217836926 + z * (-0.00841654297 + z * 0.00239869192)))));
}
fn c_asinh(x: f32) -> f32 {
  if (size_bits(x) >= 0x7f800000u || size_bits(x) < 0x39000000u) { return x; }
  let a = size(x);
  if (a < 0.5) { let z = x * x; return x + x * z * (-0.166666666 + z * (0.0749999145 + z * (-0.0446398159 + z * (0.0303302549 + z * (-0.0218948134 + z * (0.0148492582 - z * 0.0065890406)))))); }
  // above 4096 it is the logarithm of 2a: that of a, and of 2
  let far = a > 4096.0;
  let b = select(a, 1.0, far);
  let y = c_log1p(select(b + b * b / (1.0 + sqrt(1.0 + b * b)), a - 1.0, far)) + select(0.0, 0.693147181, far);
  return select(y, -y, x < 0.0);
}
fn c_acosh(x: f32) -> f32 {
  if (is_nan(x) || x < 1.0) { return nan(); }
  if (is_inf(x)) { return x; }
  if (x > 4096.0) { return log_up(x, 1.0); }
  let t = x - 1.0;
  return c_log1p(t + sqrt(2.0 * t + t * t));
}
fn c_atanh(x: f32) -> f32 {
  let a = size(x);
  if (is_nan(x) || a > 1.0) { return nan(); }
  if (size_bits(x) < 0x39000000u) { return x; }
  if (a == 1.0) { return sign_of(inf(), x); }
  if (a < 0.5) { let z = x * x; return x + x * z * (0.333333331 + z * (0.20000029 + z * (0.142844674 + z * (0.11136861 + z * (0.087996577 + z * (0.095771537 + z * (-0.00148891919 + z * 0.178984888))))))); }
  let y = 0.5 * c_log1p(2.0 * a / (1.0 - a));
  return select(y, -y, x < 0.0);           // not sign_of: through wgpu on Mesa's llvmpipe the answer is then nonsense
}

// ---- A power

// log2(1 + f) / f, in whole numbers: f in units of 2^-31, the answer in units of 2^-30
fn high(a: i32, b: i32) -> i32 {                     // the upper half of a signed product
  let p = wide(u32(abs(a)), u32(abs(b)));
  return select(i32(p.x), -i32(p.x), (a < 0) != (b < 0));
}
const log2_terms = array<i32, 16>(1549082005, -774541002, 516360668, -387270500, 309816415, -258180462, 221296634, -193628740, 172140021, -155081468, 140645860, -126632033, 118391061, -127494087, 125721079, -63485752);
fn log2_poly(f: i32) -> i32 {
  var terms = log2_terms;
  var p = terms[15];
  for (var i = 14; i >= 0; i--) { p = terms[i] + (high(p, f) << 1u); }
  return p;
}

// |x|^y, for x neither zero nor infinite nor 1: the logarithm needs 32 bits, since y makes its error as many times larger
fn power(x: f32, y: f32) -> f32 {
  let w = whole(x);
  let above = w.m >= 0xb504f3u;
  let k = w.e + 23 + select(0, 1, above);
  let f = select(i32(w.m - 0x800000u) << 8u, (i32(w.m) - 0x1000000) << 7u, above);
  var p = wide(u32(abs(f)), u32(log2_poly(f)));      // f times the polynomial, in units of 2^-61
  var down = f < 0;                                  // whether the logarithm is negative
  var e = -61;
  if (k != 0) {
    let part = vec2u(p.x >> 29u, (p.x << 3u) | (p.y >> 29u));
    let opposite = (k < 0) != down;
    let n = u32(abs(k));
    if (opposite) { p = vec2u(n - part.x - select(0u, 1u, part.y > 0u), 0u - part.y); }
    else { p = vec2u(n + part.x, part.y); }
    down = k < 0;
    e = -32;
  }
  // the logarithm is a times 2^e, with a of 32 bits
  var z = countLeadingZeros(p.x);
  var a = p.x;
  if (z == 32u) { z += countLeadingZeros(p.y); a = p.y << (z - 32u); }
  else if (z > 0u) { a = (p.x << z) | (p.y >> (32u - z)); }
  e += 32 - i32(z);
  // times y, as a whole number and a fraction
  let v = whole(y);
  let q = wide(a, v.m);
  let t = e + v.e;
  let less = down != minus(y);                       // whether the answer is below 1
  if (t > -46) { if (less) { return 0.0; } return inf(); }
  let s = u32(-t - 32);
  if (s >= 64u) { return 1.0; }
  var n = 0; var part = 0u;
  if (s >= 32u) { part = q.x >> (s - 32u); }
  else { n = i32(q.x >> s); part = (q.y >> s) | (q.x << (32u - s)); }
  if (part >= 0x80000000u) { n += 1; }
  var r = f32(bitcast<i32>(part)) * 2.32830644e-10;
  if (less) { n = -n; r = -r; }
  if (n > 128) { return inf(); }
  if (n < -151) { return 0.0; }
  return up(1.0 + r * (0.693147181 + r * (0.240226511 + r * (0.0555041096 + r * (0.00961803691 + r * (0.00133334308 + r * (0.000154671103 + r * 1.53149469e-05)))))), n);
}

fn c_pow(x: f32, y: f32) -> f32 {
  if (is_zero(y) || bits(x) == 0x3f800000u) { return 1.0; }
  if (is_nan(x) || is_nan(y)) { return nan(); }
  // whether y is a whole number, and an odd one
  let b = size_bits(y);
  let e = i32(b >> 23u) - 127;
  var is_whole = e >= 23; var odd = false;
  if (e >= 0 && e < 23) {
    is_whole = (b & (0x7fffffu >> u32(e))) == 0u;
    odd = is_whole && (((b | 0x800000u) >> u32(23 - e)) & 1u) == 1u;
  } else if (e == 23) { odd = (b & 1u) == 1u; }
  let one = size_bits(x) == 0x3f800000u;
  if (is_inf(y)) {
    if (one) { return 1.0; }
    if ((size_bits(x) > 0x3f800000u) != minus(y)) { return inf(); }
    return 0.0;
  }
  let below = minus(x) && odd;
  var r = 1.0;
  if (is_zero(x) || is_inf(x)) { r = select(0.0, inf(), is_inf(x) != minus(y)); }
  else if (minus(x) && !is_whole) { return nan(); }
  else if (!one) { r = power(x, y); }
  return num(size_bits(r) | select(0u, 0x80000000u, below));
}

// ---- Two numbers

fn c_hypot(x: f32, y: f32) -> f32 {
  if (is_inf(x) || is_inf(y)) { return inf(); }
  if (is_nan(x) || is_nan(y)) { return nan(); }
  let steep = size_bits(y) > size_bits(x);
  let hi = select(x, y, steep); let lo = select(y, x, steep);
  if (is_zero(hi)) { return 0.0; }
  let p = whole(hi); let q = whole(lo);
  if (is_zero(lo) || p.e - q.e > 13) { return size(hi); }
  let a = f32(p.m) * 1.1920929e-07;                  // between 1 and 2
  let b = up(f32(q.m) * 1.1920929e-07, q.e - p.e);
  let s = sqrt(a * a + b * b);
  if (p.e + 23 > 127) { return up(s, p.e + 23); }
  return up(s, p.e + 23);
}

// what is left of |a| after taking |b| away as often as it goes, in units of the last bit of b: exact. For |a| >= |b|
fn left_over(x: Whole, y: Whole) -> u32 {
  var r = x.m % y.m;
  var d = x.e - y.e;
  for (var i = 0; i < 40 && d > 0; i++) { let s = min(d, 8); r = (r << u32(s)) % y.m; d -= s; }
  return r;
}
fn remains(a: f32, b: f32) -> u32 {                  // its bits
  let zero = bits(b) & 0x80000000u;                  // Python's remainder has the sign of b
  if (is_nan(a) || is_nan(b) || is_inf(a) || is_zero(b)) { return not_a_number; }
  if (is_zero(a)) { return zero; }
  if (is_inf(b)) { return select(bits(b), bits(a), minus(a) == minus(b)); }
  if (size_bits(a) < size_bits(b)) { return select(bits(a), bits(a + b), minus(a) != minus(b)); }
  let y = whole(b);
  var r = left_over(whole(a), y);
  if (r == 0u) { return zero; }
  if (minus(a) != minus(b)) { r = y.m - r; }
  let z = countLeadingZeros(r) - 7u;                 // 25 bits, for `packed`
  return packed(r << z, false, y.e + 24 - i32(z), zero);
}
fn c_remainder(a: f32, b: f32) -> f32 { return num(remains(a, b)); }

// The whole part of a / b, with the steps of NumPy: what is left over goes first, then the division, and then to the nearest whole number
fn c_floor_divide(a: f32, b: f32) -> f32 {
  if (is_nan(a) || is_nan(b) || is_zero(b)) { return c_divide(a, b); }
  if (is_inf(a)) { return nan(); }
  let below = (minus(a) != minus(b)) && !is_zero(a);
  if (is_inf(b) || size_bits(a) < size_bits(b)) { if (below) { return -1.0; } return num((bits(a) ^ bits(b)) & 0x80000000u); }
  let y = whole(b);
  let r = left_over(whole(a), y);
  var rest = 0.0;
  if (r != 0u) { let z = countLeadingZeros(r) - 7u; rest = num(packed(r << z, false, y.e + 24 - i32(z), bits(a) & 0x80000000u)); }
  var q = c_divide(a - rest, b);
  if (r != 0u && below) { q -= 1.0; }
  if (is_zero(q)) { return num((bits(a) ^ bits(b)) & 0x80000000u); }
  let f = floor(q);
  if (q - f > 0.5) { return f + 1.0; }
  return f;
}
fn c_nextafter(x: f32, y: f32) -> f32 {
  if (is_nan(x) || is_nan(y)) { return nan(); }
  if (bits(x) == bits(y) || (is_zero(x) && is_zero(y))) { return y; }
  if (is_zero(x)) { return num((bits(y) & 0x80000000u) | 1u); }
  let away = rank(y) > rank(x);
  if (away != minus(x)) { return num(bits(x) + 1u); }
  return num(bits(x) - 1u);
}

// ---- Which is larger: the bits, put in the order of the numbers

fn rank(x: f32) -> i32 { let b = bitcast<i32>(x); return select(b, i32(0x80000000u) - b, b < 0); }
fn c_equal(a: f32, b: f32) -> bool { return !is_nan(a) && !is_nan(b) && rank(a) == rank(b); }
fn c_less(a: f32, b: f32) -> bool { return !is_nan(a) && !is_nan(b) && rank(a) < rank(b); }
fn c_less_equal(a: f32, b: f32) -> bool { return !is_nan(a) && !is_nan(b) && rank(a) <= rank(b); }
fn c_maximum(a: f32, b: f32) -> f32 { if (is_nan(a)) { return a; } if (is_nan(b)) { return b; } return select(a, b, rank(b) >= rank(a)); }
fn c_minimum(a: f32, b: f32) -> f32 { if (is_nan(a)) { return a; } if (is_nan(b)) { return b; } return select(a, b, rank(b) <= rank(a)); }
fn no_minus_zero(x: f32) -> f32 { if (is_zero(x)) { return 0.0; } return x; }        // a sum starts from 0
// A GPU may take a number below 1.2e-38 for 0, and what is a little below 0 is then not -1
fn is_tiny(x: f32) -> bool { return size_bits(x) != 0u && size_bits(x) < 0x00800000u; }
fn c_floor(x: f32) -> f32 { return select(floor(x), -1.0, minus(x) && is_tiny(x)); }
fn c_ceil(x: f32) -> f32 { return select(ceil(x), 1.0, !minus(x) && is_tiny(x)); }
fn c_sign(x: f32) -> f32 { if (is_nan(x)) { return x; } if (is_zero(x)) { return 0.0; } return sign_of(1.0, x); }

// ---- Whole numbers, as narry's kernels have them: a division by zero is 0, it rounds down, and a shift by too much pushes every bit out

fn i_floor_divide(a: i32, b: i32) -> i32 {
  if (b == 0) { return 0; }
  if (b == -1) { return 0 - a; }
  let q = a / b; let left = a - q * b;
  return select(q, q - 1, left != 0 && ((a < 0) != (b < 0)));
}
fn i_remainder(a: i32, b: i32) -> i32 {
  if (b == 0 || b == -1) { return 0; }
  let left = a - (a / b) * b;
  return select(left, left + b, left != 0 && ((left < 0) != (b < 0)));
}
fn u_floor_divide(a: u32, b: u32) -> u32 { if (b == 0u) { return 0u; } return a / b; }
fn u_remainder(a: u32, b: u32) -> u32 { if (b == 0u) { return 0u; } return a % b; }
fn i_left(a: i32, b: i32) -> i32 { if (b < 0 || b >= 32) { return 0; } return a << u32(b); }
fn i_right(a: i32, b: i32) -> i32 { if (b < 0 || b >= 32) { return select(0, -1, a < 0); } return a >> u32(b); }
fn u_left(a: u32, b: u32) -> u32 { if (b >= 32u) { return 0u; } return a << b; }
fn u_right(a: u32, b: u32) -> u32 { if (b >= 32u) { return 0u; } return a >> b; }
fn u_pow(a: u32, b: u32) -> u32 {
  var r = 1u; var square = a; var left = b;
  while (left > 0u) { if ((left & 1u) == 1u) { r *= square; } square *= square; left = left >> 1u; }
  return r;
}

// ---- A float as a whole number: without its fraction, or the nearest end of what there is. What is not a number is 0

fn to_i32(x: f32) -> i32 {
  if (is_nan(x)) { return 0; }
  if (x >= 2147483648.0) { return 2147483647; }
  if (x <= -2147483648.0) { return i32(0x80000000u); }
  return i32(x);
}
fn to_u32(x: f32) -> u32 {
  if (is_nan(x) || x < 1.0) { return 0u; }
  if (x >= 4294967296.0) { return 0xffffffffu; }
  return u32(x);
}
"""
