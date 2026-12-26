// Runs in_a_browser.js in Chromium, whose stand-in for a GPU is SwiftShader: node chrome.js in_a_browser.js > chrome.txt
const { chromium } = require('playwright');
const fs = require('fs');
(async () => {
  const b = await chromium.launch({ args: ['--enable-unsafe-webgpu', '--use-webgpu-adapter=swiftshader', '--enable-features=Vulkan'] });
  const p = await b.newPage();
  await p.route('**/*', r => r.fulfill({ body: '<html></html>', contentType: 'text/html' }));
  await p.goto('http://localhost/');
  const over = new Promise(done => p.on('console', m => { if (m.text() === 'over') done(); else console.log(m.text()); }));
  p.on('pageerror', e => { console.log('ERROR ' + e.message); process.exit(1); });
  await p.addScriptTag({ content: fs.readFileSync(process.argv[2], 'utf8') });
  await over;
  await b.close();
})();
