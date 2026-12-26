// Two answers of numpy-ts 1.8.0 on views, each beside the same call on a copy of the view:
//   NODE_PATH=<folder>/node_modules node views.mjs
import { createRequire } from 'node:module';
const np = createRequire(import.meta.url)('numpy-ts');
const show = (what, x) => console.log(what.padEnd(36) + x.toString().replace(/\s+/g, ' '));
const a = np.arange(8);
const second = a.slice('::2');
show('every second item', second);
show("  .astype('int32')", second.astype('int32'));
show("  .copy().astype('int32')", second.copy().astype('int32'));
const row = np.array([[1, 2, 3]]), column = np.array([[1], [2], [3]]);
const back = np.flip(row, 1);
show('a row, backwards', back);
show('  matmul with [[1], [2], [3]]', np.matmul(back, column));
show('  the same, from a copy', np.matmul(back.copy(), column));
