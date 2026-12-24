// Runs a script compiled by `nim js` in a headless Chromium (Playwright) and prints what it
// wrote to the console: how measure.sh times loops.nim and library.nim in a browser (the one of the post *Are smaller strides faster?*).
//   node browser.cjs loops_browser.js      (with no script: only the browser's version)
const { chromium } = require('playwright');
const { readFileSync } = require('node:fs');

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  page.on('console', message => console.log(message.text()));
  page.on('pageerror', error => { console.error(String(error)); process.exitCode = 1; });
  await page.goto('about:blank');
  console.log(JSON.stringify({ browser: 'Chromium ' + browser.version() }));
  if (process.argv[2]) await page.addScriptTag({ content: readFileSync(process.argv[2], 'utf8') });
  await browser.close();
})();
