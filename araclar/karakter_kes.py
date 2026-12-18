"""Referans gorselden kadin ve erkek karakteri keser (tamamen yerelde).

Adimlar: kirp -> Real-ESRGAN (anime x4) ile buyut -> rembg (isnet-anime) ile arka plani sil
-> en buyuk parcayi tut (yapisan konfetiyi at) -> kenar renklerini iceriden doldur (mor hale yok)
-> 2x boyuta indir -> oyun/varliklar/gorsel/{kiz,erkek}.png

Kullanim:
  python araclar/karakter_kes.py --esrgan <realesrgan-ncnn-vulkan.exe> [--gecici <klasor>]
Gereken: rembg, pillow, numpy, scipy (rembg modeli ilk calismada U2NET_HOME klasorune iner).
"""
import argparse
import os
import subprocess
import tempfile

import numpy as np
from PIL import Image
from scipy import ndimage

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REFERANS = os.path.join(os.path.dirname(KOK), "Rumeysa", "referans_2_kahoot_enerjik_2d.png")
if not os.path.exists(REFERANS):
    REFERANS = os.path.join(KOK, "referans_2_kahoot_enerjik_2d.png")
HEDEF = os.path.join(KOK, "oyun", "varliklar", "gorsel")

# (sol, ust, sag, alt) referans pikselleri; alt kenar ayirici cizginin ustu (y=378)
KUTULAR = {
    "kiz": (372, 92, 672, 378),
    "erkek": (726, 74, 992, 378),
}
OLCEK_UST = 4   # ESRGAN carpani
OLCEK_SON = 2   # oyuna giden dosyanin referansa gore carpani


def esrgan(exe, giris, cikis):
    model_dir = os.path.join(os.path.dirname(exe), "models")
    subprocess.run([exe, "-i", giris, "-o", cikis, "-n", "realesrgan-x4plus-anime", "-s", "4", "-m", model_dir],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def zemin_modeli(kutu, w, h):
    """Oyundaki zemin shader'inin (zemin.gdshader) ayni formulu: referans arka plan rengi."""
    x0, y0, _, _ = kutu
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    x = x0 + (xx + 0.5) / OLCEK_UST
    y = y0 + (yy + 0.5) / OLCEK_UST
    g = np.exp(-(((x - 672.0) / 291.7) ** 2 + ((y - 333.7) / 283.5) ** 2))[..., None]
    def mx(c0, c1):
        return np.array(c0, np.float32) + (np.array(c1, np.float32) - np.array(c0, np.float32)) * g
    b1, b2, b3 = mx((83, 45, 152), (226, 61, 254)), mx((107, 60, 170), (167, 71, 213)), mx((133, 88, 183), (170, 90, 210))
    d = np.hypot(x - 672.0, y - 334.0)[..., None]
    renk = np.where(d < 425.0, b2, b1)
    bulut = ((((x - 399) / 83) ** 2 + ((y - 312) / 114) ** 2) < 1) | (np.hypot(x - 672, y - 351) < 246) \
        | (np.hypot(x - 871, y - 296) < 155) | ((x > 330) & (x < 1012) & (y > 300))
    return np.where(bulut[..., None], b3, renk)


def temizle(rgba, zemin=None):
    a = rgba[..., 3].astype(np.float32) / 255.0
    if zemin is not None:
        # referans zemin rengiyle neredeyse ayni pikseller (kol arasi bosluk vb.) saydam olsun
        fark = np.abs(rgba[..., :3].astype(np.float32) - zemin).sum(axis=2)
        zemin_gibi = ndimage.binary_opening(fark < 30.0, iterations=2)
        a = np.where(zemin_gibi, 0.0, a)
    sert = a > 0.5
    etiket, n = ndimage.label(sert)
    if n > 1:
        boy = ndimage.sum(sert, etiket, range(1, n + 1))
        tut = 1 + int(np.argmax(boy))
        ana = etiket == tut
        # ana parcaya bagli yari saydam kenarlari koru, kopuk olanlari sil
        yakin = ndimage.binary_dilation(ana, iterations=3)
        a = np.where(yakin, a, 0.0)
    # govde icindeki yari saydam bolgeleri (or. kot pantolon) tam opak yap; kenarlar yumusak kalir
    govde = ndimage.binary_erosion(a > 0.55, iterations=3)
    a = np.maximum(a, govde.astype(np.float32))
    a = np.where(a > 0.96, 1.0, a)
    # kenar dekontaminasyonu: opak ic piksellerin rengini disari dogru yay
    ic = a > 0.97
    _, (iy, ix) = ndimage.distance_transform_edt(~ic, return_indices=True)
    rgb = rgba[..., :3].copy()
    kenar = (a > 0) & ~ic
    rgb[kenar] = rgba[..., :3][iy[kenar], ix[kenar]]
    out = np.dstack([rgb, (np.clip(a, 0, 1) * 255).astype(np.uint8)])
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--esrgan", required=True)
    ap.add_argument("--gecici", default=tempfile.mkdtemp())
    args = ap.parse_args()
    from rembg import new_session, remove

    oturum = new_session("isnet-anime")
    ref = Image.open(REFERANS).convert("RGB")
    os.makedirs(HEDEF, exist_ok=True)
    for ad, kutu in KUTULAR.items():
        kirp = ref.crop(kutu)
        g = os.path.join(args.gecici, ad + "_kirp.png")
        c = os.path.join(args.gecici, ad + "_x4.png")
        kirp.save(g)
        esrgan(args.esrgan, g, c)
        buyuk = Image.open(c).convert("RGB")
        maske = remove(buyuk, session=oturum, only_mask=True, post_process_mask=False)
        rgba = np.dstack([np.array(buyuk), np.array(maske)])
        # erkekte kol ile govde arasi bosluk zemin rengini tasiyor; kizin kartindaki mor kare
        # zemin rengine cok yakin oldugu icin bu adim yalniz erkege uygulanir
        zemin = zemin_modeli(kutu, buyuk.size[0], buyuk.size[1]) if ad == "erkek" else None
        rgba = temizle(rgba, zemin)
        img = Image.fromarray(rgba, "RGBA")
        w, h = kirp.size
        img = img.resize((w * OLCEK_SON, h * OLCEK_SON), Image.LANCZOS)
        img.save(os.path.join(HEDEF, ad + ".png"))
        print(ad, kutu, "->", img.size)


if __name__ == "__main__":
    main()
