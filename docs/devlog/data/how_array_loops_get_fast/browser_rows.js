// What a row of numbers can be in a browser, for the post "How array loops get fast": the
// same sum of two rows on the plain JavaScript array that a seq of floats is in `nim js`, on
// a typed array, and in WebAssembly without and with SIMD; and what a new row costs. The
// placeholders WASM and WASM_SIMD are filled by measure.sh with kernels.c, compiled.
// Nanoseconds an item, the fastest of nine rounds of at least 10 ms.
(() => {
  const nsEach = (batch, body) => {
    let fastest = Infinity;
    for (let round = 0; round < 9; round++) {
      let reps = 0, elapsed = 0;
      const start = performance.now();
      while (elapsed < 10) {
        for (let again = 0; again < batch; again++) body();
        reps += batch;
        elapsed = performance.now() - start;
      }
      fastest = Math.min(fastest, elapsed * 1e6 / reps);
    }
    return fastest;
  };
  const load = text => new WebAssembly.Instance(new WebAssembly.Module(
    Uint8Array.from(atob(text), c => c.charCodeAt(0)))).exports;
  // each kind of row has a loop of its own, so that the engine never sees two kinds in one
  const addPlain = (z, x, y, n) => { for (let k = 0; k < n; k++) z[k] = x[k] + y[k]; };
  const addTyped = (z, x, y, n) => { for (let k = 0; k < n; k++) z[k] = x[k] + y[k]; };
  const addTypedBytes = (z, x, y, n) => { for (let k = 0; k < n; k++) z[k] = x[k] + y[k]; };
  const zeros = n => { const z = new Array(n); for (let i = 0; i < n; i++) z[i] = 0; return z; };
  const rows = [];
  for (const n of [1000, 100000, 1000000]) {
    const batch = Math.max(1, Math.floor(10000 / n));
    const fill = (z, first) => { for (let i = 0; i < n; i++) z[i] = first + i % 7; return z; };
    const row = { n };
    const put = (name, body) => { row[name] = Math.round(nsEach(batch, body) / n * 1000) / 1000; };
    const [a, b, c] = [fill(zeros(n), 1.5), fill(zeros(n), 2.25), fill(zeros(n), 0.5)];
    put('plain', () => addPlain(c, a, b, n));
    const [ta, tb, tc] = [fill(new Float64Array(n), 1.5), fill(new Float64Array(n), 2.25), new Float64Array(n)];
    put('typed', () => addTyped(tc, ta, tb, n));
    const [ba, bb, bc] = [fill(new Uint8Array(n), 1), fill(new Uint8Array(n), 2), new Uint8Array(n)];
    put('typed_bytes', () => addTypedBytes(bc, ba, bb, n));
    for (const [name, text] of [['wasm', 'WASM'], ['wasm_simd', 'WASM_SIMD']]) {
      const e = load(text);
      const base = 65536 * 2;
      e.memory.grow(Math.ceil(n * 24 / 65536) + 2);
      const [x, y, z] = [new Float64Array(e.memory.buffer, base, n), new Float64Array(e.memory.buffer, base + 8 * n, n),
                         new Float64Array(e.memory.buffer, base + 16 * n, n)];
      x.set(ta); y.set(tb);
      put(name, () => e.add(base + 16 * n, base, base + 8 * n, n));
      if (z[n - 1] !== tc[n - 1]) throw new Error('a check of the measurement failed');
      const [p, q, r] = [new Uint8Array(e.memory.buffer, base, n), new Uint8Array(e.memory.buffer, base + n, n),
                         new Uint8Array(e.memory.buffer, base + 2 * n, n)];
      p.set(ba); q.set(bb);
      put(name + '_bytes', () => e.addBytes(base + 2 * n, base, base + n, n));
      if (r[n - 1] !== bc[n - 1]) throw new Error('a check of the measurement failed');
    }
    // a new row for each answer: as nim js makes one (zeros, then the numbers), and typed
    let sink = 0;
    put('plain_new', () => { const z = zeros(n); addPlain(z, a, b, n); sink += z[n - 1]; });
    put('typed_new', () => { const z = new Float64Array(n); addTyped(z, ta, tb, n); sink += z[n - 1]; });
    // copying a typed row into the memory of WebAssembly and back, which borrowing it costs
    const td = new Float64Array(n);
    put('typed_copy', () => { td.set(ta); });
    if (c[n - 1] !== tc[n - 1] || sink === 0) throw new Error('a check of the measurement failed');
    rows.push(row);
  }
  console.log(JSON.stringify({ sizes: rows }));
})();
