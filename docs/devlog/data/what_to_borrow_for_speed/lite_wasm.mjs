// Times NumPy's own LAPACK (lapack_lite) in WebAssembly, in Node. The table is copied in and the answer out, as a program in a
// browser would have to. `node lite_wasm.mjs lite.wasm 10 50` prints a line `what side milliseconds` for each question. Run by measure.sh.
import fs from "node:fs";
const env = {log: Math.log, logf: Math.log, pow: Math.pow, exp: Math.exp, sin: Math.sin, cos: Math.cos, atan2: Math.atan2, log10: Math.log10};
const lapack = new WebAssembly.Instance(new WebAssembly.Module(fs.readFileSync(process.argv[2])), {env}).exports;
const memory = lapack.memory;

for (const n of process.argv.slice(3).map(Number)) {
  const size = n * n, room = 12 * size + 200 * n + 1000;
  // where each piece starts, counted in floats: a, b, values, left, right, work, places
  let end = Math.ceil(lapack.__heap_base.value / 16) * 2;
  const [a, b, values, left, right, work, places] = [size, size, n, size, size, room, 50 * n + 100].map(s => (end += s) - s);
  const missing = end * 8 - memory.buffer.byteLength;
  if (missing > 0) memory.grow(Math.ceil(missing / 65536));

  let seed = 42;
  const next = () => (seed = seed * 16807 % 2147483647) / 2147483647 * 2 - 1;
  const symmetric = new Array(size), any = new Array(size);
  for (let r = 0; r < n; r++) for (let c = 0; c <= r; c++) symmetric[r * n + c] = symmetric[c * n + r] = next();
  for (let i = 0; i < size; i++) any[i] = next();

  ["product", "eigh", "svd"].forEach((what, question) => {
    let fastest = Infinity, total = 0;
    for (let run = 0; run < 3 || (total < 300 && run < 1000); run++) {
      const start = performance.now(), floats = new Float64Array(memory.buffer);
      floats.set(what == "eigh" ? symmetric : any, a);
      if (what == "product") floats.set(any, b);
      if (lapack.run(question, n, 8 * a, 8 * b, 8 * values, 8 * left, 8 * right, 8 * work, room, 8 * places)) throw new Error(what);
      const from = what == "eigh" ? a : left;
      Array.from(floats.subarray(from, from + size));
      const took = performance.now() - start;
      total += took;
      fastest = Math.min(fastest, took);
    }
    console.log(what, n, fastest.toFixed(5));
  });
}
