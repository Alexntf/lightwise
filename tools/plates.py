"""Pistes d'icônes plates. usage : plates.py DOSSIER"""
import sys
from math import cos, sin, pi
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
N = 4096; C = N / 2; u = N / 1024
CREME, NOIR, SOLEIL, BRIQUE = (244, 238, 226), (28, 27, 26), (246, 168, 48), (222, 84, 48)
def toile(c):
    i = Image.new("RGB", (N, N), c); return i, ImageDraw.Draw(i)
def rond(d, x, y, r, c): d.ellipse([x - r * u, y - r * u, x + r * u, y + r * u], fill=c)

def lettre():
    # un D plein, avec le soleil dedans
    i, d = toile(CREME); g, h = 300 * u, 512 * u
    d.rounded_rectangle([g, C - 270 * u, g + 150 * u, C + 270 * u], 40 * u, fill=NOIR)
    d.rectangle([g + 80 * u, C - 270 * u, g + 156 * u, C + 270 * u], fill=NOIR)
    d.pieslice([g + 154 * u - 270 * u, C - 270 * u, g + 154 * u + 270 * u, C + 270 * u], -90, 90, fill=NOIR)
    rond(d, (g + 190 * u), C, 108, SOLEIL); return i
def ouvertures():
    # les ouvertures : grande, moyenne, petite
    i, d = toile(CREME); x = 150
    for r, c in ((165, SOLEIL), (105, BRIQUE), (58, NOIR)):
        x += r; rond(d, x * u, C, r, c); x += r + 34
    return i
def trou():
    # un disque noir percé d'une ouverture
    i, d = toile(SOLEIL); rond(d, C, C, 318, NOIR)
    p = [(C + 138 * u * cos(k * pi / 3 + .26), C + 138 * u * sin(k * pi / 3 + .26)) for k in range(6)]
    d.polygon(p, fill=CREME); d.line(p + p[:2], fill=CREME, width=int(44 * u), joint="curve")
    for a in p: d.ellipse([a[0] - 22 * u, a[1] - 22 * u, a[0] + 22 * u, a[1] + 22 * u], fill=CREME)
    return i
def effe():
    # le f des ouvertures : f/8
    i, d = toile(CREME); f = ImageFont.truetype("/System/Library/Fonts/Supplemental/Baskerville.ttc", int(820 * u), index=2)
    b = d.textbbox((0, 0), "f", font=f); d.text((C - (b[0] + b[2]) / 2 - 30 * u, C - (b[1] + b[3]) / 2), "f", font=f, fill=NOIR)
    rond(d, 690 * u, 660 * u, 62, BRIQUE); return i
out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True); ims = []
for f in (lettre, ouvertures, trou, effe):
    i = f().resize((1024, 1024), Image.LANCZOS); i.save(out / f"{f.__name__}-1024.png")
    o = Image.new("RGB", (900, 620), (120, 134, 150))
    for s, X, Y in ((460, 60, 80), (130, 640, 245)):
        m = Image.new("L", (s * 4, s * 4), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, s * 4, s * 4], s * .9, fill=255)
        o.paste(i.resize((s, s), Image.LANCZOS), (X, Y), m.resize((s, s), Image.LANCZOS))
    o.save(out / f"{f.__name__}.png"); ims.append(o)
s = Image.new("RGB", (1800, 1240)); [s.paste(o, (k % 2 * 900, k // 2 * 620)) for k, o in enumerate(ims)]
s.resize((1350, 930)).save(out / "tout.png")
