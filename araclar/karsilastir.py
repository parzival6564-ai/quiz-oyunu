"""Oyunun urettigi karsilastirma karesini referansla yan yana ve ust uste koyar.

Kullanim:  python araclar/karsilastir.py
Girdi:     ekran_goruntuleri/karsilastirma.png (oyun: --ekran-goruntusu)
Cikti:     ekran_goruntuleri/karsilastirma_yanyana.png, karsilastirma_fark.png
"""
import os

import numpy as np
from PIL import Image, ImageDraw

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REF = os.path.join(KOK, "referans_2_kahoot_enerjik_2d.png")
EG = os.path.join(KOK, "ekran_goruntuleri")


def main():
    ref = Image.open(REF).convert("RGB")
    oyun = Image.open(os.path.join(EG, "karsilastirma.png")).convert("RGB").resize(ref.size)
    w, h = ref.size
    yy = Image.new("RGB", (w * 2 + 12, h + 40), (20, 12, 40))
    yy.paste(ref, (0, 40))
    yy.paste(oyun, (w + 12, 40))
    d = ImageDraw.Draw(yy)
    d.text((10, 12), "REFERANS", fill="white")
    d.text((w + 22, 12), "OYUN", fill="white")
    yy.save(os.path.join(EG, "karsilastirma_yanyana.png"))
    a = np.asarray(ref).astype(int)
    b = np.asarray(oyun).astype(int)
    fark = np.abs(a - b).sum(axis=2)
    print("ortalama piksel farki (0-765):", round(float(fark.mean()), 2))
    for ad, (x0, y0, x1, y1) in {
        "zemin ust": (0, 0, 1344, 378), "alt alan": (0, 378, 1344, 756),
        "soru karti": (138, 415, 1206, 506), "siklar": (138, 530, 1206, 721),
        "sayac": (600, 30, 744, 170), "haplar": (30, 30, 1315, 106),
    }.items():
        print(f"  {ad:<11} {fark[y0:y1, x0:x1].mean():6.2f}")
    vurgu = np.clip(fark * 2, 0, 255).astype(np.uint8)
    Image.fromarray(vurgu).save(os.path.join(EG, "karsilastirma_fark.png"))
    karisim = Image.blend(ref, oyun, 0.5)
    karisim.save(os.path.join(EG, "karsilastirma_ustuste.png"))


if __name__ == "__main__":
    main()
