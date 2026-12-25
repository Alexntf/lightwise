"""Icônes en lignes fines : la lumière naît là où les lignes se serrent. usage : lignes.py DOSSIER"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
N = 2048; T = np.linspace(0, 2 * np.pi, 721)
NUIT, GLACE, AMBRE = np.array((5, 7, 13.)), np.array((205, 224, 246.)), np.array((255, 196, 112.))

def rendu(courbes, teinte=GLACE, w=10, force=.88, teintes=None):
    """Additionne les lignes : deux lignes qui se croisent brillent plus."""
    acc = np.zeros((N, N, 3), np.float32)
    for k, (x, y) in enumerate(courbes):
        m = Image.new("L", (N, N), 0)
        ImageDraw.Draw(m).line([(N / 2 * (1 + 1.1 * a), N / 2 * (1 + 1.1 * b)) for a, b in zip(x, y)], fill=255, width=w, joint="curve")
        acc += (np.asarray(m, np.float32) / 255 * force)[..., None] * (teintes[k] if teintes is not None else teinte)
    net = np.clip(acc, 0, 330)
    g = Image.fromarray(np.clip(net, 0, 255).astype(np.uint8)).resize((512, 512), Image.LANCZOS).filter(ImageFilter.GaussianBlur(7)).resize((N, N), Image.BICUBIC)
    return Image.fromarray(np.clip(NUIT + net + np.asarray(g, np.float32) * .6, 0, 255).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS)
def poly(n, t):
    """Rayon d'un polygone régulier (rayon extérieur 1)."""
    a = np.pi / n; return np.cos(a) / np.cos((t + a) % (2 * a) - a)
def iris(teintes=False):
    # un cercle qui tourne et se referme en ouverture à 6 côtés
    c, col, n = [], [], 17
    for k in range(n):
        s = k / (n - 1); r = .74 * (1 - s) + .2 * s; f = min(1, s * 1.5)
        q = r * ((1 - f) + f * poly(6, T)); a = T + s * 1.25
        c.append((q * np.cos(a), q * np.sin(a))); col.append(GLACE * (1 - s) + AMBRE * s)
    return rendu(c, teintes=col if teintes else None)
def iris_chaud(): return iris(True)
def lames():
    # des droites qui frôlent toutes la même ouverture
    c, n, r, R = [], 36, .25, .74
    for k in range(n):
        a = 2 * np.pi * k / n; l = np.sqrt(R * R - r * r); t = np.array([0, l])
        c.append((r * np.cos(a) - t * np.sin(a), r * np.sin(a) + t * np.cos(a)))
    c.append((r * np.cos(T), r * np.sin(T)))
    return rendu(c, w=11)
def rosace():
    # des ovales qui tournent autour d'un trou de lumière
    c, n = [], 16
    for k in range(n):
        a = np.pi * k / n; x, y = .74 * np.cos(T), .27 * np.sin(T)
        c.append((x * np.cos(a) - y * np.sin(a), x * np.sin(a) + y * np.cos(a)))
    return rendu(c, w=9, force=.75)
def aube(n=15, w=10):
    # les ouvertures, de la plus grande à la plus petite, posées sur le même point
    c, col = [], []
    for k in range(n):
        s = k / (n - 1); r = .74 * (1 - s) + .07 * s; d = (.74 - r) / np.sqrt(2)
        c.append((d + r * np.cos(T), d + r * np.sin(T))); col.append(GLACE * (1 - s) + AMBRE * s)
    return rendu(c, teintes=col, w=w)
def aube9(): return aube(9, 13)
def aube7(): return aube(7, 15)
def aube5(): return aube(5, 18)
def torsion():
    # deux ouvertures reliées par des fils : la lumière passe au milieu
    c, n = [], 40
    for k in range(n):
        a = 2 * np.pi * k / n; p = (.74 * np.cos(a), .74 * np.sin(a)); e = a + 2.05
        c.append((np.array([p[0], .74 * np.cos(e)]), np.array([p[1], .74 * np.sin(e)])))
    return rendu(c, w=9, force=.75)
if __name__ == "__main__":
    out = Path(sys.argv[1]); out.mkdir(parents=True, exist_ok=True); ims = []
    for f in (iris, iris_chaud, lames, rosace, aube, torsion, aube9, aube7, aube5):
        i = f(); i.save(out / f"{f.__name__}-1024.png"); o = Image.new("RGB", (900, 620), (120, 134, 150))
        for s, X, Y in ((460, 60, 80), (130, 640, 245)):
            m = Image.new("L", (s * 4, s * 4), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, s * 4, s * 4], s * .9, fill=255)
            o.paste(i.resize((s, s), Image.LANCZOS), (X, Y), m.resize((s, s), Image.LANCZOS))
        o.save(out / f"{f.__name__}.png"); ims.append(o)
    s = Image.new("RGB", (2700, 1860)); [s.paste(o, (k % 3 * 900, k // 3 * 620)) for k, o in enumerate(ims)]
    s.resize((1800, 1240), Image.LANCZOS).save(out / "tout.png")
