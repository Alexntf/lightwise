"""Pistes de diaphragmes pour l'icône. usage : diaphragmes.py DOSSIER"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
N = 2048
y, x = np.mgrid[0:N, 0:N].astype(np.float32); x = (x - N / 2 + .5) / (N / 2); y = (y - N / 2 + .5) / (N / 2)
rho = np.hypot(x, y); th = np.arctan2(y, x)
px = 2 / N
lisse = lambda d, w=1.5: np.clip(.5 - d / (w * px), 0, 1)      # bord net, anticrénelé
mix = lambda a, b, t: a + (np.asarray(b, np.float32) - a) * t[..., None]
h = lambda s: np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.float32)

def iris(n, a, tourne=0.0):
    """Distance signée au trou, lame de chaque pixel, et place dans la lame (0 = sous la voisine)."""
    phi = np.arange(n) * 2 * np.pi / n + tourne
    trou = np.max([x * np.cos(p) + y * np.sin(p) for p in phi], axis=0) - a
    u = (th - np.arccos(np.clip(a / np.maximum(rho, a), -1, 1)) - tourne) % (2 * np.pi) / (2 * np.pi / n)
    lame = np.floor(u).astype(int) % n
    d = u - np.floor(u)
    return trou, lame, d
def fond(c0, c1):
    return h(c0) + (h(c1) - h(c0)) * ((y + 1) / 2)[..., None]
def lumiere(img, trou, a, c0, c1, k):
    halo = np.exp(-np.maximum(trou, 0) / .13) * k
    img = mix(img, h(c1), halo)
    coeur = h(c0) + (h(c1) - h(c0)) * np.clip(rho / (a * 1.12), 0, 1)[..., None] ** 1.4
    return mix(img, 0, np.zeros_like(rho)) * (1 - lisse(trou))[..., None] + coeur * lisse(trou)[..., None]

def velours():
    # plein cadre : des lames mates, la lumière passe au centre
    a = .27; t, l, d = iris(7, a, .2)
    c = h("1b1c21") + (h("5d5f69") - h("1b1c21")) * (d ** 1.5)[..., None]
    c = c * (1.02 - .25 * np.clip(rho, 0, 1.3))[..., None]
    return lumiere(c, t, a, "fff1cf", "ffb54a", .5)
def aurore():
    # chaque lame prend une couleur du lever de soleil
    a = .25; n = 8; t, l, d = iris(n, a, .1)
    pal = np.array([h(c) for c in ("ffd27a", "ffb04f", "ff8a45", "f0633f", "c9443f", "f0633f", "ff8a45", "ffb04f")])
    c = pal[l] * (.62 + .42 * d ** .9)[..., None]
    img = mix(c, h("15151a"), lisse(t))
    return img
def anneau():
    # l'iris posé sur le noir, bord arrondi, lumière chaude
    a = .2; R = .74; t, l, d = iris(6, a, .25)
    c = h("2a2b31") + (h("8b8d97") - h("2a2b31")) * (d ** 1.3)[..., None]
    c = c * (1.05 - .3 * (y + 1) / 2)[..., None]
    c = lumiere(c, t, a, "fff1cf", "ffb54a", .55)
    b = fond("24252b", "101114"); m = lisse(rho - R)
    ombre = np.clip(1 - np.maximum(rho - R, 0) / .16, 0, 1) ** 2 * .55
    return mix(mix(b, h("000000"), ombre), 0, np.zeros_like(rho)) * (1 - m)[..., None] + c * m[..., None]
def trait():
    # juste des traits fins, et la lumière
    a = .23; R = .7; n = 6; t, l, d = iris(n, a, .25)
    img = fond("222329", "101114")
    lignes = np.min([np.where((-x * np.sin(p) + y * np.cos(p)) > 0, np.abs(x * np.cos(p) + y * np.sin(p) - a), 9) for p in np.arange(n) * 2 * np.pi / n + .25], axis=0)
    trait_ = np.maximum(lisse(lignes - .013) * lisse(rho - R), lisse(np.abs(rho - R) - .016)) * (t > -.013)
    img = mix(img, h("d9dade"), trait_)
    return lumiere(img, t + .03, a, "fff1cf", "ffb54a", .28)

out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True); ims = []
for f in (velours, aurore, anneau, trait):
    i = Image.fromarray(np.clip(f(), 0, 255).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS)
    i.save(out / f"{f.__name__}-1024.png")
    o = Image.new("RGB", (900, 620), (228, 230, 234))
    for s, X, Y in ((460, 60, 80), (130, 640, 245)):
        m = Image.new("L", (s * 4, s * 4), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, s * 4, s * 4], s * .9, fill=255)
        o.paste(i.resize((s, s), Image.LANCZOS), (X, Y), m.resize((s, s), Image.LANCZOS))
    o.save(out / f"{f.__name__}.png"); ims.append(o)
s = Image.new("RGB", (1800, 1240)); [s.paste(o, (k % 2 * 900, k // 2 * 620)) for k, o in enumerate(ims)]
s.resize((1350, 930)).save(out / "tout.png")
