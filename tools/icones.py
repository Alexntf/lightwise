"""Pistes d'icônes. usage : icones.py DOSSIER"""
import sys
from math import cos, sin, pi, radians
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
K = 2; S = 1024 * K; C = S / 2
INK, AMBER = (17, 18, 21), (255, 190, 84)

def fond(haut=(30, 31, 36), bas=INK):
    g = Image.new("RGB", (1, 256))
    for y in range(256):
        g.putpixel((0, y), tuple(int(a + (b - a) * y / 255) for a, b in zip(haut, bas)))
    return g.resize((S, S), Image.BICUBIC)
def disque(r, cx=C, cy=C):
    m = Image.new("L", (S, S), 0); ImageDraw.Draw(m).ellipse([cx - r, cy - r, cx + r, cy + r], fill=255); return m
def flou(m, r, k=1.0):
    return m.resize((512, 512)).filter(ImageFilter.GaussianBlur(r)).resize((S, S), Image.BICUBIC).point(lambda v: int(v * k))
def degrade(c0, c1):
    return fond(c0, c1)

def gris18():
    # la charte grise du photographe, avec un point de lumière
    img = fond()
    m = Image.new("L", (S, S), 0); a = 212 * K
    ImageDraw.Draw(m).rounded_rectangle([a, a, S - a, S - a], 120 * K, fill=255)
    img.paste((0, 0, 0), (0, 0), flou(m, 22, .5)); img.paste(degrade((146, 146, 148), (108, 108, 111)), (0, 0), m)
    p = disque(62 * K, S - a - 128 * K, a + 128 * K)
    img.paste(AMBER, (0, 0), flou(p, 16, .6)); img.paste(AMBER, (0, 0), p); return img
def demijour():
    # le soleil à moitié dans l'ombre
    img = fond(); r = 292 * K; m = disque(r)
    haut = Image.new("L", (S, S), 0); haut.paste(m.crop((0, 0, S, int(C))), (0, 0))
    img.paste(AMBER, (0, 0), flou(haut, 36, .45))
    img.paste((62, 63, 69), (0, 0), m); img.paste(degrade((255, 214, 140), (250, 160, 60)), (0, 0), haut)
    return img
def aiguille():
    # le cadran d'une vieille cellule
    img = fond(); d = ImageDraw.Draw(img); cy = 690 * K; r = 400 * K
    for i in range(9):
        a = radians(212 + i * 14.5); w = 20 * K if i % 4 == 0 else 13 * K; l = (92 if i % 4 == 0 else 56) * K
        q = lambda t: (C + t * cos(a), cy + t * sin(a)); p0, p1 = q(r), q(r - l)
        col = (225, 225, 228) if i != 6 else AMBER
        d.line([p0, p1], fill=col, width=w)
        for p in (p0, p1): d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=col)
    a = radians(212 + 6 * 14.5); m = Image.new("L", (S, S), 0); e = ImageDraw.Draw(m)
    tip = (C + 285 * K * cos(a), cy + 285 * K * sin(a)); n = (-sin(a) * 17 * K, cos(a) * 17 * K)
    e.polygon([(C + n[0], cy + n[1]), (tip[0] + n[0] / 3, tip[1] + n[1] / 3), (tip[0] - n[0] / 3, tip[1] - n[1] / 3), (C - n[0], cy - n[1])], fill=255)
    e.ellipse([C - 52 * K, cy - 52 * K, C + 52 * K, cy + 52 * K], fill=255)
    img.paste(AMBER, (0, 0), flou(m, 14, .35)); img.paste(AMBER, (0, 0), m); return img
def zones():
    # du noir au blanc : la zone du milieu est la bonne
    img = fond(); n = 5; w = 104 * K; gap = 34 * K; x = C - (n * w + (n - 1) * gap) / 2; hs = [250, 370, 500, 370, 250]
    cols = [(52, 53, 58), (104, 105, 110), AMBER, (176, 177, 181), (240, 240, 242)]
    for i in range(n):
        m = Image.new("L", (S, S), 0); h = hs[i] * K / 2
        ImageDraw.Draw(m).rounded_rectangle([x, C - h, x + w, C + h], w / 2, fill=255)
        if i == 2: img.paste(AMBER, (0, 0), flou(m, 22, .4))
        img.paste(cols[i], (0, 0), m); x += w + gap
    return img
def lueur():
    # une lumière douce, sans dessin
    img = fond((22, 22, 26), (12, 12, 15)); 
    for r, k, c in [(330, .5, (190, 92, 30)), (235, .75, (245, 150, 55)), (135, .95, (255, 214, 140)), (60, 1, (255, 244, 220))]:
        img.paste(c, (0, 0), flou(disque(r * K), r / 7, k))
    return img
def planche(img):
    """Grande, et à la taille réelle de l'écran d'accueil."""
    o = Image.new("RGB", (900, 620), (228, 230, 234))
    for t, x, y in ((460, 60, 80), (130, 640, 245)):
        m = Image.new("L", (t * 4, t * 4), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, t * 4, t * 4], t * 4 * .225, fill=255)
        o.paste(img.resize((t, t), Image.LANCZOS), (x, y), m.resize((t, t), Image.LANCZOS))
    return o
out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True)
tout = {f.__name__: f() for f in (gris18, demijour, aiguille, zones, lueur)}
tout["actuelle"] = Image.open(Path(__file__).parent.parent / "Sources/Assets.xcassets/AppIcon.appiconset/icon.png").convert("RGB")
for n, i in tout.items():
    i.resize((1024, 1024), Image.LANCZOS).save(out / f"{n}-1024.png"); planche(i).save(out / f"{n}.png")
s = Image.new("RGB", (2700, 1240))
for k, n in enumerate(tout): s.paste(Image.open(out / f"{n}.png"), (k % 3 * 900, k // 3 * 620))
s.resize((1350, 620)).save(out / "tout.png")
