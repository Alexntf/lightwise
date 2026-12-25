"""Icônes de Lightwise, entre les trois ronds et le trou. usage : lightwise.py DOSSIER"""
import sys
from math import cos, sin, pi
from pathlib import Path
from PIL import Image, ImageDraw
N = 4096; u = N / 1024
CREME, NOIR, SOLEIL, BRIQUE = (244, 238, 226), (28, 27, 26), (246, 168, 48), (222, 84, 48)
def toile(c):
    i = Image.new("RGB", (N, N), c); return i, ImageDraw.Draw(i)
def rond(d, x, y, r, c): d.ellipse([(x - r) * u, (y - r) * u, (x + r) * u, (y + r) * u], fill=c)
def hexa(d, x, y, r, c, a=.26):
    """Ouverture à 6 côtés, coins arrondis, rayon hors tout r."""
    k = r * .16; p = [((x + (r - k) * cos(i * pi / 3 + a)) * u, (y + (r - k) * sin(i * pi / 3 + a)) * u) for i in range(6)]
    d.polygon(p, fill=c); d.line(p + p[:2], fill=c, width=int(2 * k * u))
    for q in p: d.ellipse([q[0] - k * u, q[1] - k * u, q[0] + k * u, q[1] + k * u], fill=c)
def chouette():
    i, d = toile(SOLEIL)
    rond(d, 334, 480, 196, NOIR); rond(d, 690, 480, 196, NOIR)
    hexa(d, 334, 480, 124, CREME); hexa(d, 690, 480, 62, CREME)
    p = [(462, 640), (562, 640), (512, 742)]; q = [(a * u, b * u) for a, b in p]
    d.polygon(q, fill=BRIQUE); d.line(q + q[:2], fill=BRIQUE, width=int(28 * u))
    for a, b in p: rond(d, a, b, 14, BRIQUE)
    return i
def oeil():
    i, d = toile(CREME); rond(d, 512, 512, 330, NOIR); hexa(d, 512, 512, 208, SOLEIL); rond(d, 512, 512, 84, NOIR); return i
def trois():
    i, d = toile(SOLEIL); x = 142
    for r, c in ((166, CREME), (106, BRIQUE), (62, NOIR)): x += r; rond(d, x, 512, r, c); x += r + 36
    return i
def fermeture():
    i, d = toile(CREME); x = 126
    for r, c in ((170, SOLEIL), (112, BRIQUE), (68, NOIR)): x += r; hexa(d, x, 512, r, c); x += r + 36
    return i
def emboites():
    i, d = toile(CREME); b = 842
    for r, c in ((330, SOLEIL), (214, BRIQUE), (108, NOIR)): rond(d, 512, b - r, r, c)
    return i
def el():
    i, d = toile(SOLEIL)
    d.rounded_rectangle([300 * u, 232 * u, 440 * u, 792 * u], 36 * u, fill=NOIR); d.rounded_rectangle([300 * u, 652 * u, 740 * u, 792 * u], 36 * u, fill=NOIR)
    hexa(d, 610, 470, 116, CREME); return i
out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True); ims = []
for f in (chouette, oeil, trois, fermeture, emboites, el):
    i = f().resize((1024, 1024), Image.LANCZOS); i.save(out / f"{f.__name__}-1024.png")
    o = Image.new("RGB", (900, 620), (120, 134, 150))
    for s, X, Y in ((460, 60, 80), (130, 640, 245)):
        m = Image.new("L", (s * 4, s * 4), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, s * 4, s * 4], s * .9, fill=255)
        o.paste(i.resize((s, s), Image.LANCZOS), (X, Y), m.resize((s, s), Image.LANCZOS))
    o.save(out / f"{f.__name__}.png"); ims.append(o)
s = Image.new("RGB", (2700, 1240)); [s.paste(o, (k % 3 * 900, k // 3 * 620)) for k, o in enumerate(ims)]
s.resize((1350, 620)).save(out / "tout.png")
