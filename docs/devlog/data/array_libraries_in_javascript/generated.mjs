// Prints the code ndarray writes while a program runs: the class of a float64 view with two axes
// (its constructor, `get` and `transpose`), and the loop cwise compiles for `a += b` on two such
// views. Run with `node generated.mjs` beside the libraries of package.json; generated.txt keeps the output.
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const ndarray = require('ndarray');
const cwise = require('cwise');

const a = ndarray(new Float64Array(6), [2, 3]);
console.log('// the class of a float64 view with two axes');
console.log(a.constructor.toString());
console.log('get = ' + a.get.toString());
console.log('transpose = ' + a.transpose.toString());

console.log('\n// the loop for a += b, compiled at the first call with two float64 views in row order');
const log = console.log;
let printed = '';
console.log = (...parts) => { printed += parts.join(' ') + '\n'; };
const addeq = cwise({ args: ['array', 'array'], body: function (x, y) { x += y; }, printCode: true });
addeq(a, ndarray(new Float64Array(6), [2, 3]));
console.log = log;
console.log(printed.trim());
