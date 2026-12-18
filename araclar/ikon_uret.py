"""Uygulama ikonunu oyunun kendi ogelerinden uretir: mor halkali zemin + renkli geri sayim halkasi + "?".

Kullanim:  python araclar/ikon_uret.py
Cikti:     oyun/varliklar/gorsel/ikon.png (512), ikon_on.png / ikon_arka.png (432, Android uyarlanabilir ikon)
"""
import math
import os

from PIL import Image, ImageDraw, ImageFont

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HEDEF = os.path.join(KOK, "oyun", "varliklar", "gorsel")
FONT = os.path.join(KOK, "oyun", "varliklar", "font", "Inter-ExtraBold.ttf")
SS = 4  # supersampling

DILIMLER = [(-2, 89, "#f75a66"), (89, 181, "#8a4cd2"), (181, 226, "#3889e4"),
            (226, 270, "#3caaa6"), (270, 312, "#66ba5c"), (312, 358, "#f8a32a")]


def arka(boyut):
    s = boyut * SS
    im = Image.new("RGB", (s, s), "#43228b")
    d = ImageDraw.Draw(im)
    m = (s / 2, s * 0.62)
    for r, renk in ((0.95, "#5a2f9e"), (0.74, "#733eb0"), (0.52, "#8e57be"), (0.34, "#a358cf")):
        rr = r * s
        d.ellipse((m[0] - rr, m[1] - rr, m[0] + rr, m[1] + rr), fill=renk)
    return im


def on(boyut, olcek):
    s = boyut * SS
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = s / 2
    R = s * 0.40 * olcek
    for i in range(6):  # yumusak golge
        rr = R + (6 - i) * SS * olcek
        d.ellipse((c - rr, c - rr + 10 * SS * olcek, c + rr, c + rr + 10 * SS * olcek), fill=(30, 8, 70, 18))
    d.ellipse((c - R, c - R, c + R, c + R), fill="white")
    ro, ri = R * 0.87, R * 0.70
    for a0, a1, renk in DILIMLER:
        d.pieslice((c - ro, c - ro, c + ro, c + ro), a0 - 90, a1 - 90 + 0.8, fill=renk)
    d.ellipse((c - ri, c - ri, c + ri, c + ri), fill="white")
    f = ImageFont.truetype(FONT, int(R * 1.05))
    b = d.textbbox((0, 0), "?", font=f)
    d.text((c - (b[0] + b[2]) / 2, c - (b[1] + b[3]) / 2), "?", font=f, fill="#2e1860")
    return im


def kucult(im, boyut):
    return im.resize((boyut, boyut), Image.LANCZOS)


def main():
    os.makedirs(HEDEF, exist_ok=True)
    ana = arka(512).convert("RGBA")
    ana.alpha_composite(on(512, 1.0))
    maske = Image.new("L", ana.size, 0)
    ImageDraw.Draw(maske).rounded_rectangle((0, 0, ana.size[0] - 1, ana.size[1] - 1), radius=ana.size[0] * 0.22, fill=255)
    ana.putalpha(maske)
    kucult(ana, 512).save(os.path.join(HEDEF, "ikon.png"))
    kucult(arka(432), 432).save(os.path.join(HEDEF, "ikon_arka.png"))
    kucult(on(432, 0.72), 432).save(os.path.join(HEDEF, "ikon_on.png"))
    tam = arka(192).convert("RGBA")
    tam.alpha_composite(on(192, 1.0))
    kucult(tam, 192).save(os.path.join(HEDEF, "ikon_192.png"))
    print("ikonlar yazildi:", HEDEF)


if __name__ == "__main__":
    main()
