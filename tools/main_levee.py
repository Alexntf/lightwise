"""Icônes à plat, cercles tracés à la main. usage : main_levee.py DOSSIER"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
N = 2048
NUIT, CREME, ENCRE = (16, 18, 28), (246, 239, 225), (30, 28, 30)
BLANC, SOLEIL, ORANGE = (240, 243, 248), (255, 178, 72), (232, 98, 42)
def melange(a, b, s): return tuple(int(x * (1 - s) + y * s) for x, y in zip(a, b))

def trait(cx, cy, r, w, g, ouvert=True):
    """Un cercle à main levée : rayon et épaisseur qui flottent, bouts qui se croisent."""
    a0 = g.uniform(0, 2 * np.pi); tour = 2 * np.pi + (g.uniform(.45, .6) if ouvert else 0)
    u = np.linspace(0, 1, 1500); a = a0 + tour * u
    p = g.uniform(0, 2 * np.pi, 4)
    f = 1 + .020 * np.cos(2 * a + p[0]) + .011 * np.cos(3 * a + p[1]) + .005 * np.cos(5 * a + p[2])
    if ouvert: f = f + ouvert * (u - .5) / r       # le trait dépasse son départ, comme au feutre
    e = w * (1 + .16 * np.sin(a + p[3]) + .06 * np.sin(3 * a + p[1]))
    return cx + r * f * np.cos(a), cy + r * f * np.sin(a), e
def dessine(fond, cercles, plein=False):
    im = Image.new("RGB", (N, N), fond); d = ImageDraw.Draw(im)
    for (x, y, e), col in cercles:
        X, Y = (1 + x) * N / 2, (1 + y) * N / 2
        if plein: d.polygon(list(zip(X, Y)), fill=col)
        else:
            for q, t, w in zip(X, Y, e): d.ellipse([q - w / 2, t - w / 2, q + w / 2, t + w / 2], fill=col)
    return im.resize((1024, 1024), Image.LANCZOS)
def anneaux(fond, c1, c2, n, w, graine, serre=.80, coeur=False, plein=False, ouvert=0, etapes=None):
    g = np.random.default_rng(graine); o = []
    for k in range(n):
        s = k / (n - 1); r = .74 * (1 - s) + .10 * s; d = serre * (.74 - r) / np.sqrt(2)
        o.append((trait(d, d, r, w, g, ouvert), etapes[k] if etapes else melange(c1, c2, s)))
    im = dessine(fond, o[:-1] if coeur else o, plein)
    if coeur:
        x, y, _ = o[-1][0]; d = ImageDraw.Draw(im); d.polygon([((1 + a) * 512, (1 + b) * 512) for a, b in zip(x, y)], fill=o[-1][1])
    return im
CHAUD = [(240, 243, 248), (255, 226, 170), (255, 196, 96), (255, 160, 64), (244, 112, 52)]
def nuit7(): return anneaux(NUIT, BLANC, SOLEIL, 7, 44, 3, serre=.62)
def nuit5(): return anneaux(NUIT, 0, 0, 5, 80, 8, serre=.56, coeur=True, etapes=CHAUD)
def feutre5(): return anneaux(NUIT, 0, 0, 5, 58, 21, serre=.50, coeur=True, etapes=CHAUD, ouvert=.10)
def papier5(): return anneaux(CREME, 0, 0, 5, 80, 8, serre=.56, coeur=True, etapes=[ENCRE] * 4 + [ORANGE])
def soleil(): return anneaux((24, 26, 52), 0, 0, 6, 0, 5, serre=.74, plein=True, etapes=[(58, 48, 104), (122, 62, 122), (196, 80, 104), (238, 118, 78), (252, 170, 80), (255, 224, 140)])
if __name__ == "__main__":
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True); ims = []
    for f in (nuit7, nuit5, feutre5, papier5, soleil):
        i = f(); i.save(out / f"{f.__name__}-1024.png"); o = Image.new("RGB", (900, 620), (120, 134, 150))
        for s, X, Y in ((460, 60, 80), (130, 640, 245)):
            m = Image.new("L", (s * 4, s * 4), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, s * 4, s * 4], s * .9, fill=255)
            o.paste(i.resize((s, s), Image.LANCZOS), (X, Y), m.resize((s, s), Image.LANCZOS))
        o.save(out / f"{f.__name__}.png"); ims.append(o)
    s = Image.new("RGB", (2700, 1240)); [s.paste(o, (k % 3 * 900, k // 3 * 620)) for k, o in enumerate(ims)]
    s.resize((1800, 827), Image.LANCZOS).save(out / "tout.png")
