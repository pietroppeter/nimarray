// Presses the figures in a headless Chromium, whose stand-in for a GPU is SwiftShader, and writes what they say:
//   nim js -d:release -o:/tmp/app.js app.nim && node browser.js /tmp/app.js > browser.txt
const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({ args: ['--enable-unsafe-webgpu', '--use-webgpu-adapter=swiftshader', '--enable-features=Vulkan',
    '--use-vulkan=swiftshader', '--use-angle=vulkan', '--disable-vulkan-surface'] });
  const p = await b.newPage({ viewport: { width: 390, height: 800 } });
  p.on('pageerror', e => console.log('ERROR ' + e.message));
  await p.route('**/*', r => r.fulfill({ contentType: 'text/html', body: `<style>canvas { display: block; width: 100%; aspect-ratio: 3 / 2 } [hidden] { display: none }</style>
    <body><style>html { --secondary: #0E6E9E; --primary: #8E3A93; --photo-light: #fff }</style><div class="app" data-app="line"></div><div class="app" data-app="twice"></div>` }));
  // this Chromium cannot show a canvas that a GPU paints (one filled with a single colour stays empty too), so the shader paints a
  // texture of the same size, which `shown` reads back and puts on the canvas
  await p.addInitScript(() => {
    const plain = HTMLCanvasElement.prototype.getContext;
    HTMLCanvasElement.prototype.getContext = function (kind, ...more) {
      if (kind !== 'webgpu') return plain.call(this, kind, ...more);
      const canvas = this;
      return { configure(c) { canvas.set = c; }, getCurrentTexture() {
        if (canvas.last) canvas.last.destroy();
        return canvas.last = canvas.set.device.createTexture({ size: [canvas.width, canvas.height], format: canvas.set.format, usage: 17 });
      } };
    };
    window.shown = async canvas => {
      const d = canvas.set.device, w = canvas.width, h = canvas.height, row = Math.ceil(w / 64) * 256;
      const to = d.createBuffer({ size: row * h, usage: 9 }), e = d.createCommandEncoder();
      e.copyTextureToBuffer({ texture: canvas.last }, { buffer: to, bytesPerRow: row }, [w, h]);
      d.queue.submit([e.finish()]);
      await to.mapAsync(1);
      const from = new Uint8Array(to.getMappedRange()), image = new ImageData(w, h), turned = canvas.set.format.startsWith('bgra');
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) for (let b = 0; b < 4; b++)
        image.data[4 * (y * w + x) + b] = from[y * row + 4 * x + (turned && b < 3 ? 2 - b : b)];
      plain.call(canvas, '2d').putImageData(image, 0, 0);
      return image.data;
    };
  });
  await p.goto('http://localhost/');
  await p.addScriptTag({ path: process.argv[2] });
  const line = p.locator('[data-app=line]'), twice = p.locator('[data-app=twice]');
  await line.locator('textarea').fill('sin(9.0 * z)');
  await p.waitForFunction(() => /compiler says/.test(document.querySelector('[data-note]').textContent));
  console.log('sin(9.0 * z) | ' + await line.locator('[data-note]').textContent());
  await twice.scrollIntoViewIfNeeded();
  await p.waitForTimeout(1000);
  await twice.locator('[data-play]').click();
  await twice.locator('[data-draw=narry]').click();
  await p.waitForTimeout(500);
  // the pixels of the shader itself, copied in the turn in which they are painted, beside the pixels of narry at the same moment
  const pixels = await p.evaluate(() => new Promise(done => {
    const root = document.querySelector('[data-app=twice]'), n = root.querySelector('[data-by=narry]'), g = root.querySelector('[data-by=gpu]');
    const mine = n.getContext('2d').getImageData(0, 0, n.width, n.height).data;
    root.querySelector('[data-draw=gpu]').click();
    const look = async () => {
      const d = await shown(g);
      let far = 0, sum = 0;
      for (let i = 0; i < d.length; i++) { far = Math.max(far, Math.abs(d[i] - mine[i])); sum += i % 4 === 3 ? 0 : d[i]; }
      done({ far, sum });
    };
    requestAnimationFrame(look);
  }));
  console.log(`the painted pixels | at most ${pixels.far} of 255 from narry's${pixels.sum ? '' : ', AND THE PICTURE IS EMPTY'}`);
  await twice.locator('[data-compare]').click();
  await p.waitForFunction(() => /Compiling/.test(document.querySelector('[data-answer]').textContent), null, { timeout: 60000 });
  for (const l of await twice.locator('[data-answer] li').allTextContents()) console.log('compare | ' + l);
  await b.close();
})();
