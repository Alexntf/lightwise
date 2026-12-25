"""Images du README et du dépôt. usage : presentation.py CAPTURES
CAPTURES contient sen-1.png à sen-3.png et sfr-1.png à sfr-3.png (1170 x 2532).
Le viseur montre des photos de docs/photos : le simulateur n'a pas de caméra."""
import subprocess, sys, tempfile
from pathlib import Path
import numpy as np
from main_levee import trait
RACINE = Path(__file__).parent.parent; IMG = RACINE / "docs/images"; CAP = Path(sys.argv[1]).resolve()
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
TONS = ["#3a3068", "#7a3e7a", "#c45068", "#ee764e", "#fcaa50", "#ffe08c"]

def ronds(style=""):
    g = np.random.default_rng(5); o = ""
    for k, c in enumerate(TONS):   # mêmes formes que l'icône
        s = k / 5; r = .74 * (1 - s) + .10 * s; d = .74 * (.74 - r) / np.sqrt(2); x, y, _ = trait(d, d, r, 0, g, 0)
        o += f'<path fill="{c}" d="M' + "L".join(f"{a * 500:.1f} {b * 500:.1f}" for a, b in zip(x[::10], y[::10])) + 'Z"/>'
    return f'<svg viewBox="-400 -400 800 800" style="{style}">{o}</svg>'
PHOTOS = RACINE / "docs/photos"
SCENES = {1: ("fin-de-journee", "47% 50%"), 2: ("plein-soleil", "22% 50%"), 3: ("nuit", "70% 50%")}
def scene(n):
    f, pos = SCENES[n]
    return f'<img src="file://{PHOTOS}/{f}.jpg" style="position:absolute;width:100%;height:100%;object-fit:cover;object-position:{pos}">'
def tel(l, n, larg, style=""):
    k = larg / 1170
    return f'''<div class="tel" style="width:{larg}px;height:{2532 * k}px;border-radius:{170 * k}px;border-width:{26 * k}px;{style}">
      <div style="position:absolute;left:{33 * k}px;top:{510 * k}px;width:{1104 * k}px;height:{1275 * k}px;border-radius:{104 * k}px;overflow:hidden">{scene(n)}
      <div style="position:absolute;inset:0;background:linear-gradient(#0007,#0000 18%,#0000 72%,#000a)"></div></div>
      <img src="file://{CAP}/s{l}-{n}.png" style="width:100%;mix-blend-mode:screen;position:absolute;left:0;top:0"></div>'''
CSS = """@font-face{font-family:R;src:url(file:///System/Library/Fonts/SFNSRounded.ttf);font-weight:100 900}*{margin:0;box-sizing:border-box}body{font-family:R,sans-serif;color:#fff;overflow:hidden;background:transparent}
.c{position:relative;overflow:hidden;background:#181a34}.tel{position:absolute;background:#000;border-style:solid;border-color:#0b0c18;box-sizing:content-box;overflow:hidden;isolation:isolate;box-shadow:0 30px 70px #0009}
svg{position:absolute;display:block;width:100%;height:100%}h1{font-weight:800;letter-spacing:-.03em;line-height:1}p{line-height:1.25}"""
def rendu(nom, l, h, corps):
    with tempfile.TemporaryDirectory() as t:
        f = Path(t) / "p.html"; f.write_text(f'<meta charset="utf-8"><style>{CSS}</style>{corps}')
        subprocess.run([CHROME, "--headless=new", f"--user-data-dir={t}/u", "--no-first-run", "--hide-scrollbars", "--allow-file-access-from-files", "--default-background-color=00000000",
                        f"--window-size={l},{h}", "--force-device-scale-factor=" + ("1" if nom == "depot" else "1.5"), f"--screenshot={IMG}/{nom}.png", f"file://{f}"], check=True, capture_output=True, timeout=60)
TXT = {"en": ("Choose your photo,<br>not the numbers.", "A light meter for film cameras, on iPhone", [("Blurry backdrop", "f/1.8"), ("Much sharper", "f/16")]),
       "fr": ("Choisissez votre photo,<br>pas des chiffres.", "Un posemètre pour l'argentique, sur iPhone", [("Fond flou", "f/1,8"), ("Bien plus net", "f/16")])}
def tout(l):
    gros, petit, deux = TXT[l]
    rendu(f"banniere-{l}", 1280, 640, f'''<div class="c" style="width:1280px;height:640px;border-radius:36px">{ronds("width:1180px;height:1180px;left:420px;top:-330px")}
      <div style="position:absolute;left:72px;top:150px;width:560px"><div style="display:flex;align-items:center;gap:18px"><img src="file://{IMG}/icon.png" width="84" style="border-radius:20px;box-shadow:0 0 0 2px #ffffff2e"><h1 style="font-size:52px">Lightwise</h1></div>
      <h1 style="font-size:{54 if l == "en" else 47}px;margin-top:40px;line-height:1.08">{gros}</h1><p style="font-size:24px;margin-top:24px;color:#d9d3ee">{petit}</p></div>
      {tel(l, 2, 236, "left:660px;top:112px;transform:rotate(-8deg)")}{tel(l, 3, 236, "left:1022px;top:112px;transform:rotate(8deg)")}{tel(l, 1, 268, "left:836px;top:36px")}</div>''')
    cartes = "".join(f'''<div style="width:622px;height:560px;border-radius:32px;overflow:hidden;position:relative;background:#181a34"><img src="file://{PHOTOS}/piments-{n}.jpg" style="display:block;width:100%;height:470px;object-fit:cover;object-position:50% 28%">
      <div style="display:flex;justify-content:space-between;align-items:center;height:90px;padding:0 32px;font-weight:700"><span style="font-size:30px">{t}</span><span style="font-size:36px;color:#ffc062">{f}</span></div></div>''' for n, (t, f) in zip(("f1.8", "f16"), deux))
    rendu(f"deux-{l}", 1280, 560, f'<div style="display:flex;justify-content:space-between;width:1280px">{cartes}</div>')
if __name__ == "__main__":
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(3) as e:
        a = [e.submit(tout, l) for l in ("en", "fr")]
        a.append(e.submit(rendu, "depot", 1280, 640, f'''<div class="c" style="width:1280px;height:640px">{ronds("width:640px;height:640px;left:610px;top:10px")}
          <div style="position:absolute;left:90px;top:190px"><h1 style="font-size:104px">Lightwise</h1><p style="font-size:38px;margin-top:26px;font-weight:600">Choose your photo,<br>not the numbers.</p><p style="font-size:25px;margin-top:22px;color:#cfc8e8">A light meter for film cameras, on iPhone</p></div></div>'''))
        [x.result() for x in a]
