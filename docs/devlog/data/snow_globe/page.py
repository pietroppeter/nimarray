# Puts the globe on a page of its own, with the look of the site: python3 page.py app.js OUT.html
import re, sys
from pathlib import Path
here = Path(__file__).resolve().parent
site = here.parents[2] / "assets" / "site.css"
app, out = sys.argv[1:3]
css = site.read_text()
def font(m):
    import base64
    p = site.parent / m[1]
    return "url(data:font/woff2;base64," + base64.b64encode(p.read_bytes()).decode() + ")" if p.exists() else m[0]
css = re.sub(r'url\("?([^")]+\.woff2)"?\)', font, css)
mix = lambda a, n, b: f"color-mix(in oklab, var({a}) {n}%, var({b}))"
probes = {"sky": mix("--photo-dark", 82, "--secondary"), "ice": mix("--photo-light", 88, "--secondary"),
          "up": "var(--warning)", "down": "var(--secondary)", "glass": "var(--neutral-5)"}
html = f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>A snow globe that rings</title><meta name="claude:search" content="A snow globe to play with: a text you write grows a snow crystal, the globe can be shaken or stirred with a finger, and each crystal rings like a bell when tapped. A dark round globe with white snow, computed live in the page by the narry array library."><style>{css}
body {{ margin: 0; }} main.globe {{ max-width: 30rem; margin: 0 auto; padding: 1rem; }}
#globe {{ display: block; width: 100%; aspect-ratio: 1; margin: .8rem 0 .2rem; touch-action: none; cursor: pointer; }}
main.globe h1 {{ margin: .2rem 0 .4rem; font: 600 1.5rem/1.2 var(--display); }} main.globe p {{ margin: .4rem 0; }}
</style></head><body><main class="globe"><div class="app" id="globe-app">
<h1>A snow globe that rings</h1>
<p class="app-note">Write a name and its crystal grows. Then shake the globe, stir the air with a finger, or tap a crystal to hear it. Small crystals ring higher.</p>
<form class="app-buttons"><input class="app-name" type="text" maxlength="24" placeholder="your name, or anything" aria-label="Your name, or any text" autocomplete="off" enterkeyhint="go"><button type="submit">❄ grow</button></form>
<canvas id="globe" role="img" aria-label="A snow globe with the crystals you have grown"></canvas>
<div class="app-buttons"><button type="button" data-part="shake">shake</button><button type="button" data-part="phone" hidden>shake with the phone</button><button type="button" data-part="ring" hidden>ring them all</button></div>
<p class="app-note" data-part="hint" aria-live="polite">The crystal of narry is growing.</p>
<div hidden>{"".join(f'<i data-part="{k}" style="color:{v}"></i>' for k, v in probes.items())}</div>
</div><p class="app-note">All of it is computed in this page by narry: the air by Fourier transforms (<code>rfftn</code>), the bells by linear algebra (<code>eigh</code>). Gold and blue tiles swing opposite ways, 320 times slower than they do.</p>
</main><script>{Path(app).read_text().replace("</script", "<\\/script")}</script></body></html>"""
Path(out).write_text(html)
print(len(html) // 1000, "kB")
