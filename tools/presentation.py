"""Images du README et du dépôt. usage : presentation.py CAPTURES
CAPTURES contient sen-1.png à sen-3.png et sfr-1.png à sfr-3.png (1170 x 2532).
Les scènes du viseur sont des dessins : le simulateur n'a pas de caméra."""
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
def scene(n):
    if n == 1: c = """<rect width="1104" height="1276" fill="#7a3e7a"/><rect y="250" width="1104" height="500" fill="#c45068"/><rect y="450" width="1104" height="400" fill="#ee764e"/>
      <circle cx="690" cy="690" r="250" fill="#f8954f"/><circle cx="690" cy="690" r="150" fill="#ffe08c"/>
      <path fill="#8d3f6c" d="M0 760Q180 600 380 740T760 700T1104 730V1276H0Z"/><path fill="#5a3570" d="M0 890Q260 760 560 880T1104 830V1276H0Z"/><path fill="#2f2856" d="M0 1040Q330 900 640 1010T1104 960V1276H0Z"/>
      <g fill="#181a34"><circle cx="352" cy="800" r="33"/><path d="M316 850Q352 826 388 850L400 960L380 962L376 1080H330L326 962L304 960Z"/></g>"""
    if n == 2: c = """<rect width="1104" height="1276" fill="#8fc3dd"/><circle cx="880" cy="230" r="95" fill="#fff0b8"/>
      <path fill="#fff" opacity=".85" d="M90 330q40-80 120-50q60-80 150-10q90-10 90 60zM600 460q30-60 90-38q50-60 115-8q70-8 70 46z"/>
      <path fill="#5f8fb4" d="M0 720L260 480L430 640L640 430L900 690L1104 560V1276H0Z"/><path fill="#fff" d="M640 430L570 501L625 520L662 492L712 502Z"/>
      <path fill="#3f7d78" d="M0 800Q300 690 600 800T1104 770V1276H0Z"/><path fill="#e8a04c" d="M0 970Q300 880 620 960T1104 930V1276H0Z"/>
      <g fill="#c8453c"><path d="M610 800L740 690L870 800V950H610Z"/></g><path fill="#7c2a30" d="M588 806L740 676L892 806L872 826L740 712L608 826Z"/><rect x="700" y="850" width="80" height="100" fill="#ffe9c0"/>"""
    if n == 3: c = """<rect width="1104" height="1276" fill="#12142b"/><path fill="#20234a" d="M0 180L330 380V1276H0Z"/><path fill="#1a1d3e" d="M1104 90L760 360V1276H1104Z"/>
      <path fill="#2b2f5c" d="M0 1276L400 830H700L1104 1276Z"/><path fill="#454a80" d="M190 1276L455 830H640L900 1276Z"/>
      <circle cx="560" cy="520" r="230" fill="#ffb04a" opacity=".22"/><circle cx="560" cy="520" r="130" fill="#ffc062" opacity=".38"/><path fill="#ffc062" opacity=".20" d="M560 520L300 1060H820Z"/>
      <path fill="#0a0b1a" d="M716 470H728V960H716ZM560 470H728V482H560Z"/><path fill="#ffe6a6" d="M530 482H590L606 535H514Z"/>
      <g fill="#ee9a4a"><rect x="80" y="520" width="80" height="120"/><rect x="200" y="570" width="60" height="100"/><rect x="900" y="470" width="90" height="140" opacity=".8"/></g>
      <g fill="#e9ecff">""" + "".join(f'<circle cx="{x}" cy="{y}" r="{r}"/>' for x, y, r in np.random.default_rng(2).integers((20, 30, 3), (1090, 1250, 9), (70, 3))) + "</g>"
    return f'<svg viewBox="0 0 1104 1276" preserveAspectRatio="xMidYMid slice">{c}</svg>'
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
TXT = {"en": ("Choose your photo,<br>not the numbers.", "A light meter for film cameras, on iPhone", [("Soft backdrop", "f/2.8"), ("In between", "f/8"), ("All sharp", "f/16")]),
       "fr": ("Choisissez votre photo,<br>pas des chiffres.", "Un posemètre pour l'argentique, sur iPhone", [("Fond flou", "f/2,8"), ("Entre les deux", "f/8"), ("Tout net", "f/16")])}
def portrait(flou):
    return f'''<svg viewBox="0 0 400 300" preserveAspectRatio="xMidYMid slice"><defs><filter id="f{flou}" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="{flou}"/></filter></defs>
    <rect width="400" height="300" fill="#ee764e"/><g filter="url(#f{flou})"><rect x="-40" y="-40" width="480" height="150" fill="#c45068"/><circle cx="290" cy="120" r="46" fill="#ffe08c"/><path fill="#7a3e7a" d="M-40 200L60 110L130 170L215 90L320 190L440 130V340H-40Z"/>
    <g fill="#ffe08c"><rect x="38" y="190" width="14" height="18"/><rect x="66" y="184" width="14" height="24"/><rect x="330" y="196" width="14" height="18"/><rect x="358" y="188" width="14" height="22"/></g><path fill="#3a3068" d="M-40 230Q100 195 220 225T440 215V340H-40Z"/></g>
    <g><path fill="#181a34" d="M110 300Q114 226 175 220H195Q256 226 260 300Z"/><circle cx="185" cy="170" r="45" fill="#ffd0a0"/><path fill="#181a34" d="M137 172Q132 116 186 116Q240 116 233 172Q222 142 185 144Q150 142 137 172Z"/><circle cx="169" cy="174" r="5" fill="#181a34"/><circle cx="201" cy="174" r="5" fill="#181a34"/><path d="M171 192Q185 204 199 192" fill="none" stroke="#181a34" stroke-width="5" stroke-linecap="round"/></g></svg>'''
def tout(l):
    gros, petit, trois = TXT[l]
    rendu(f"banniere-{l}", 1280, 640, f'''<div class="c" style="width:1280px;height:640px;border-radius:36px">{ronds("width:1180px;height:1180px;left:420px;top:-330px")}
      <div style="position:absolute;left:72px;top:150px;width:560px"><div style="display:flex;align-items:center;gap:18px"><img src="file://{IMG}/icon.png" width="84" style="border-radius:20px;box-shadow:0 0 0 2px #ffffff2e"><h1 style="font-size:52px">Lightwise</h1></div>
      <h1 style="font-size:{54 if l == "en" else 47}px;margin-top:40px;line-height:1.08">{gros}</h1><p style="font-size:24px;margin-top:24px;color:#d9d3ee">{petit}</p></div>
      {tel(l, 2, 236, "left:660px;top:112px;transform:rotate(-8deg)")}{tel(l, 3, 236, "left:1022px;top:112px;transform:rotate(8deg)")}{tel(l, 1, 268, "left:836px;top:36px")}</div>''')
    cartes = "".join(f'''<div style="width:400px;height:330px;border-radius:28px;overflow:hidden;position:relative;background:#181a34"><div style="position:relative;height:240px">{portrait(b)}</div>
      <div style="display:flex;justify-content:space-between;align-items:center;height:90px;padding:0 26px;font-weight:700"><span style="font-size:26px">{t}</span><span style="font-size:30px;color:#ffc062">{f}</span></div></div>''' for b, (t, f) in zip((9, 3, 0), trois))
    rendu(f"trois-{l}", 1280, 330, f'<div style="display:flex;justify-content:space-between;width:1280px">{cartes}</div>')
if __name__ == "__main__":
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(3) as e:
        a = [e.submit(tout, l) for l in ("en", "fr")]
        a.append(e.submit(rendu, "depot", 1280, 640, f'''<div class="c" style="width:1280px;height:640px">{ronds("width:640px;height:640px;left:610px;top:10px")}
          <div style="position:absolute;left:90px;top:190px"><h1 style="font-size:104px">Lightwise</h1><p style="font-size:38px;margin-top:26px;font-weight:600">Choose your photo,<br>not the numbers.</p><p style="font-size:25px;margin-top:22px;color:#cfc8e8">A light meter for film cameras, on iPhone</p></div></div>'''))
        [x.result() for x in a]
