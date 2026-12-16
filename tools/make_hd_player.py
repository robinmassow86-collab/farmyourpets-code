"""Spielfigur in doppelter Auflösung (Scale2x/EPX): weichere Kanten, mehr Detail, keine neuen Farben
(damit Umfärben für Haare, Kleidung und Rüstung weiter funktioniert)."""
import glob, os, sys
import numpy as np
from PIL import Image

def epx(a):
    h, w, _ = a.shape
    p = np.pad(a, ((1, 1), (1, 1), (0, 0)), mode="edge")
    P = p[1:-1, 1:-1]
    A = p[:-2, 1:-1]; B = p[1:-1, 2:]; C = p[1:-1, :-2]; D = p[2:, 1:-1]
    eq = lambda x, y: np.all(x == y, axis=2)
    ab, ac, bd, cd = eq(A, B), eq(A, C), eq(B, D), eq(C, D)
    o1 = np.where((ac & ~cd & ~ab)[..., None], A, P)
    o2 = np.where((ab & ~ac & ~bd)[..., None], B, P)
    o3 = np.where((cd & ~bd & ~ac)[..., None], C, P)
    o4 = np.where((bd & ~ab & ~cd)[..., None], D, P)
    out = np.zeros((h * 2, w * 2, 4), dtype=a.dtype)
    out[0::2, 0::2] = o1; out[0::2, 1::2] = o2; out[1::2, 0::2] = o3; out[1::2, 1::2] = o4
    return out

root = sys.argv[1] if len(sys.argv) > 1 else "."
src = os.path.join(root, "assets/sunnyside")
dst = os.path.join(src, "hd")
os.makedirs(dst, exist_ok=True)
n = 0
for f in sorted(glob.glob(os.path.join(src, "player_*.png"))):
    a = np.array(Image.open(f).convert("RGBA"))
    # durchsichtige Pixel vereinheitlichen, damit EPX Kanten sauber erkennt
    a[a[..., 3] == 0] = 0
    Image.fromarray(epx(a)).save(os.path.join(dst, os.path.basename(f)))
    n += 1
print("HD-Spielerbilder:", n)
