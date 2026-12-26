// How long does numpy-ts's memory last when nobody calls `dispose`? NODE_PATH must reach numpy-ts:
//   node memory.mjs HOW ITEMS TURNS     HOW: sync (one long loop), breathe (back to the event loop after each answer), dispose
// prints: how | items | turns | the first answer that did not fit | the least free memory, in MB | ns an item at the end
import { createRequire } from 'node:module';
const np = createRequire(import.meta.url)('numpy-ts');
const [how, items, turns] = [process.argv[2], +process.argv[3], +process.argv[4]];
const a = np.ones([items]), b = np.ones([items]);
let first = -1, least = Infinity;
const times = [];
for (let i = 0; i < turns; i++) {
  const start = performance.now();
  const c = np.add(a, b);
  times.push(performance.now() - start);
  least = Math.min(least, np.wasmFreeBytes());
  if (first < 0 && !c.storage.isWasmBacked) first = i + 1;
  if (how === 'dispose') c.dispose();
  if (how === 'breathe') await new Promise((go) => setTimeout(go, 0));
}
const last = times.slice(-50).sort((p, q) => p - q)[25];
console.log([how, items, turns, first < 0 ? 'never' : first, (least / 2 ** 20).toFixed(0), (last / items * 1e6).toFixed(2)].join(' | '));
