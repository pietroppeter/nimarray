// Runs a program built with `nim js` in Chromium, a new page for each line of arguments on the standard input, with
// numpy-ts and narry's WebAssembly file loaded first as a page would load them, and prints what the program prints:
//   node browser.mjs PROGRAM.js NUMPY-TS-FOLDER NARRY.wasm < lines
import { createServer } from 'node:http';
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
const { chromium } = createRequire(import.meta.url)('playwright');
const [program, library, wasm] = process.argv.slice(2);
const page = (words) => `<!doctype html><title>bench</title><script type="module">
import * as numpyts from '/numpy-ts.browser.js';
globalThis.numpyts = numpyts;
const from = performance.now();
globalThis.narryModule = await WebAssembly.compileStreaming(fetch('/narry.wasm'));
globalThis.narryCompiled = performance.now() - from;
globalThis.benchArguments = ${JSON.stringify(words)};
const s = document.createElement('script'); s.src = '/program.js'; document.body.append(s);
s.onload = () => console.log('done');
</script><body></body>`;
const server = createServer((request, response) => {
  const url = new URL(request.url, 'http://localhost');
  const file = { '/program.js': program, '/numpy-ts.browser.js': library + '/dist/numpy-ts.browser.js', '/narry.wasm': wasm }[url.pathname];
  response.setHeader('content-type', file === wasm ? 'application/wasm' : file ? 'text/javascript' : 'text/html');
  response.end(file ? readFileSync(file) : page((url.searchParams.get('words') || '').split(' ')));
}).listen(0);
const browser = await chromium.launch();
console.log('# browser | Chromium ' + browser.version());
for (const line of readFileSync(0, 'utf8').trim().split('\n')) {
  const context = await browser.newContext();
  const tab = await context.newPage();
  await new Promise((done) => {
    tab.on('console', (m) => { if (m.text() === 'done') done(); else if (m.type() === 'log') console.log(m.text().trimEnd()); });
    tab.on('pageerror', (e) => { console.log('ERROR ' + e.message); done(); });
    tab.goto(`http://localhost:${server.address().port}/?words=${encodeURIComponent(line)}`).catch(() => {});      // a program is done before the page says that it has loaded
  });
  await context.close();
}
const tab = await (await browser.newContext()).newPage();
await tab.goto(`http://localhost:${server.address().port}/?words=nothing+0+cpu`);
await tab.waitForFunction(() => globalThis.narryCompiled);
console.log('# compiled in | ' + (await tab.evaluate(() => globalThis.narryCompiled)).toFixed(0) + ' ms');
await browser.close();
server.close();
