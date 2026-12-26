// Times one library on one case: `node bench.mjs LIBRARY CASE SIZE [ROUNDS]`, and prints
// `library | case | size | nanoseconds an item | a number that sums up the answer`.
// The cases are a + b, a * b + c, exp(a), sum(a) on SIZE float64 items, and the product of
// two tables with a side of SIZE. Every library gets the same numbers (bench_nimarray.nim
// makes them the same way) and makes a new array for each answer. One process for each
// library and case: in one process the engine's guesses about the first spoil the next.
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);

const [library, which, sizeText, roundsText] = process.argv.slice(2);
const size = Number(sizeText);
const rounds = Number(roundsText || 5);

function numbers(n, seed) {
  // 0.5 to 2, the same on every target: the fraction of a multiple of the golden ratio
  const out = new Float64Array(n);
  for (let i = 0; i < n; i++) {
    const x = (i + 1) * 0.6180339887498949 + seed * 0.31;
    out[i] = 0.5 + 1.5 * (x - Math.floor(x));
  }
  return out;
}

function clock(items, body) {
  // the fastest round, in nanoseconds an item; a round repeats the work for at least 10 ms
  const batch = items >= 10000 ? 1 : Math.floor(10000 / items);
  let fastest = Infinity;
  let kept = 0;
  for (let round = 0; round < rounds; round++) {
    let runs = 0;
    let elapsed = 0n;
    const start = process.hrtime.bigint();
    while (elapsed < 10000000n) {
      for (let again = 0; again < batch; again++) kept += body();
      runs += batch;
      elapsed = process.hrtime.bigint() - start;
    }
    const each = Number(elapsed) / runs;
    if (each < fastest) fastest = each;
  }
  return [fastest / items, kept];
}

// what a library must say: make(data, shape), the five cases, total(answer) to sum an answer
// up, and done(answer) for the ones whose memory nobody else frees
const libraries = {
  async loop() {
    // no library: loops written by hand over Float64Array, the floor for plain JavaScript
    const total = (r) => { let s = 0; for (let i = 0; i < r.length; i++) s += r[i]; return s; };
    return {
      make: (data) => data,
      add(a, b) { const r = new Float64Array(a.length); for (let i = 0; i < r.length; i++) r[i] = a[i] + b[i]; return r; },
      formula(a, b, c) { const r = new Float64Array(a.length); for (let i = 0; i < r.length; i++) r[i] = a[i] * b[i] + c[i]; return r; },
      exp(a) { const r = new Float64Array(a.length); for (let i = 0; i < r.length; i++) r[i] = Math.exp(a[i]); return r; },
      sum: total,
      matmul(a, b, n) {
        const r = new Float64Array(n * n);
        for (let i = 0; i < n; i++) for (let k = 0; k < n; k++) {
          const x = a[i * n + k];
          for (let j = 0; j < n; j++) r[i * n + j] += x * b[k * n + j];
        }
        return r;
      },
      total,
    };
  },
  async 'loop-array'() {
    // the same loops over an ordinary Array of numbers, which is what a seq of Nim is in JavaScript
    const total = (r) => { let s = 0; for (let i = 0; i < r.length; i++) s += r[i]; return s; };
    return {
      make: (data) => Array.from(data),
      add(a, b) { const r = new Array(a.length); for (let i = 0; i < r.length; i++) r[i] = a[i] + b[i]; return r; },
      formula(a, b, c) { const r = new Array(a.length); for (let i = 0; i < r.length; i++) r[i] = a[i] * b[i] + c[i]; return r; },
      exp(a) { const r = new Array(a.length); for (let i = 0; i < r.length; i++) r[i] = Math.exp(a[i]); return r; },
      sum: total,
      matmul(a, b, n) {
        const r = new Array(n * n).fill(0);
        for (let i = 0; i < n; i++) for (let k = 0; k < n; k++) {
          const x = a[i * n + k];
          for (let j = 0; j < n; j++) r[i * n + j] += x * b[k * n + j];
        }
        return r;
      },
      total,
    };
  },
  async ndarray() {
    const ndarray = require('ndarray'), ops = require('ndarray-ops'), gemm = require('ndarray-gemm');
    const fresh = (a) => ndarray(new Float64Array(a.size), a.shape);
    return {
      make: (data, shape) => ndarray(data, shape),
      add(a, b) { const r = fresh(a); ops.add(r, a, b); return r; },
      formula(a, b, c) { const r = fresh(a); ops.mul(r, a, b); ops.addeq(r, c); return r; },
      exp(a) { const r = fresh(a); ops.exp(r, a); return r; },
      sum: (a) => ops.sum(a),
      matmul(a, b) { const r = fresh(a); gemm(r, a, b); return r; },
      total: (r) => ops.sum(r),
    };
  },
  async numjs() {
    const nj = require('@d4c/numjs').default;
    return {
      make: (data, shape) => nj.array(data).reshape(...shape),
      add: (a, b) => a.add(b),
      formula: (a, b, c) => a.multiply(b).add(c, false),
      exp: (a) => nj.exp(a),
      sum: (a) => a.sum(),
      matmul: (a, b) => a.dot(b),
      total: (r) => r.sum(),
    };
  },
  async 'numpy-ts'() {
    const np = await import('numpy-ts');
    return {
      make: (data, shape) => np.array(data).reshape(shape),
      add: (a, b) => np.add(a, b),
      formula(a, b, c) { const t = np.multiply(a, b); const r = np.add(t, c); t.dispose(); return r; },
      exp: (a) => np.exp(a),
      sum: (a) => np.sum(a),
      matmul: (a, b) => np.matmul(a, b),
      total: (r) => np.sum(r),
      done: (r) => r.dispose(),
    };
  },
  async stdlib() {
    const ndarray = require('@stdlib/ndarray/ctor'), binary = require('@stdlib/ndarray/base/binary');
    const unary = require('@stdlib/ndarray/base/unary'), strides = require('@stdlib/ndarray/base/shape2strides');
    const add = require('@stdlib/number/float64/base/add'), mul = require('@stdlib/number/float64/base/mul');
    const exp = require('@stdlib/math/base/special/exp'), sum = require('@stdlib/blas/ext/sum');
    const dgemm = require('@stdlib/blas/base/dgemm');
    const make = (data, shape) => ndarray('float64', data, shape, strides(shape, 'row-major'), 0, 'row-major');
    const fresh = (a) => make(new Float64Array(a.length), a.shape);
    return {
      make,
      add(a, b) { const r = fresh(a); binary([a, b, r], add); return r; },
      formula(a, b, c) { const r = fresh(a); binary([a, b, r], mul); binary([r, c, r], add); return r; },
      exp(a) { const r = fresh(a); unary([a, r], exp); return r; },
      sum: (a) => sum(a).get(),
      matmul(a, b, n) {
        const r = fresh(a);
        dgemm('row-major', 'no-transpose', 'no-transpose', n, n, n, 1.0, a.data, n, b.data, n, 0.0, r.data, n);
        return r;
      },
      total: (r) => sum(r).get(),
    };
  },
  async mathjs() {
    const math = await import('mathjs');
    return {
      make(data, shape) {
        const flat = Array.from(data);
        if (shape.length === 1) return math.matrix(flat);
        const rows = [];
        for (let i = 0; i < shape[0]; i++) rows.push(flat.slice(i * shape[1], (i + 1) * shape[1]));
        return math.matrix(rows);
      },
      add: (a, b) => math.add(a, b),
      formula: (a, b, c) => math.add(math.dotMultiply(a, b), c),
      exp: (a) => math.map(a, Math.exp),
      sum: (a) => math.sum(a),
      matmul: (a, b) => math.multiply(a, b),
      total: (r) => math.sum(r),
    };
  },
  async 'ml-matrix'() {
    // tables only: a list of numbers is a table with one row
    const { Matrix } = await import('ml-matrix');
    return {
      make: (data, shape) => shape.length === 1 ? Matrix.from1DArray(1, shape[0], data) : Matrix.from1DArray(shape[0], shape[1], data),
      add: (a, b) => Matrix.add(a, b),
      formula: (a, b, c) => Matrix.multiply(a, b).add(c),
      exp: (a) => Matrix.exp(a),
      sum: (a) => a.sum(),
      matmul: (a, b) => a.mmul(b),
      total: (r) => r.sum(),
    };
  },
  'tfjs-cpu': () => tensorflow('cpu'),
  'tfjs-wasm': () => tensorflow('wasm'),
  async 'jax-js'() {
    // on its WebAssembly backend; an answer is computed when it is read, so every case reads it
    const jax = await import('@jax-js/jax');
    await jax.init();
    const np = jax.numpy;
    const read = (r) => { r.ref.dataSync(); return r; };
    return {
      make: (data, shape) => np.array(data).reshape(shape),
      add: (a, b) => read(np.add(a.ref, b.ref)),
      formula: (a, b, c) => read(np.add(np.multiply(a.ref, b.ref), c.ref)),
      exp: (a) => read(np.exp(a.ref)),
      sum: (a) => np.sum(a.ref).item(),
      matmul: (a, b) => read(np.matmul(a.ref, b.ref)),
      total: (r) => np.sum(r.ref).item(),
      done: (r) => r.dispose(),
    };
  },
};

async function tensorflow(backend) {
  // float32 only: TensorFlow.js has no float64
  const tf = await import('@tensorflow/tfjs');
  if (backend === 'wasm') await import('@tensorflow/tfjs-backend-wasm');
  await tf.setBackend(backend);
  await tf.ready();
  const number = (t) => { const x = t.dataSync()[0]; t.dispose(); return x; };
  return {
    make: (data, shape) => tf.tensor(Float32Array.from(data), shape),
    add: (a, b) => tf.add(a, b),
    formula: (a, b, c) => tf.tidy(() => tf.add(tf.mul(a, b), c)),
    exp: (a) => tf.exp(a),
    sum: (a) => number(tf.sum(a)),
    matmul: (a, b) => tf.matMul(a, b),
    total: (r) => number(tf.sum(r)),
    done: (r) => r.dispose(),
  };
}

const lib = await libraries[library]();
const done = lib.done || (() => {});
const product = which === 'matmul';
const shape = product ? [size, size] : [size];
const items = product ? size * size : size;
const a = lib.make(numbers(items, 1), shape);
const b = lib.make(numbers(items, 2), shape);
const c = lib.make(numbers(items, 3), shape);

let run, answer;
if (which === 'sum') {
  run = () => lib.sum(a);
  answer = lib.sum(a);
} else {
  const work = { add: () => lib.add(a, b), formula: () => lib.formula(a, b, c), exp: () => lib.exp(a), matmul: () => lib.matmul(a, b, size) }[which];
  run = () => { done(work()); return 1; };
  const r = work();
  answer = lib.total(r);
  done(r);
}
const [each] = clock(product ? size * size * size : items, run);
console.log(`${library} | ${which} | ${size} | ${each.toFixed(3)} | ${answer}`);
