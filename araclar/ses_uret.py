"""Oyunun ses efektlerini sentezler (indirilen ses yok).

Kullanim:  python araclar/ses_uret.py
Cikti:     oyun/varliklar/ses/{dokunma,dogru,yanlis,tik,sonuc}.wav  (44.1 kHz, 16 bit, mono)
Gereken:   numpy
"""
import os
import wave

import numpy as np

SR = 44100
KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
HEDEF = os.path.join(KOK, "oyun", "varliklar", "ses")


def zarf(n, atak=0.004, sonum=6.0):
    t = np.arange(n) / SR
    a = np.minimum(1.0, t / max(atak, 1e-6))
    return a * np.exp(-sonum * t)


def nota(frekans, sure, hacim=0.5, sonum=6.0, harmonik=(1.0, 0.35, 0.12), atak=0.004):
    n = int(SR * sure)
    t = np.arange(n) / SR
    s = np.zeros(n)
    for i, g in enumerate(harmonik):
        s += g * np.sin(2 * np.pi * frekans * (i + 1) * t)
    return hacim * s * zarf(n, atak, sonum)


def karistir(parcalar, toplam):
    out = np.zeros(int(SR * toplam))
    for bas, ses in parcalar:
        i = int(SR * bas)
        j = min(len(out), i + len(ses))
        out[i:j] += ses[: j - i]
    return out


def yaz(ad, s):
    s = s / max(1e-9, np.max(np.abs(s))) * 0.85
    # yumusak bitis (tik/pat sesini onle)
    kuyruk = min(len(s), int(SR * 0.01))
    s[-kuyruk:] *= np.linspace(1, 0, kuyruk)
    veri = (s * 32767).astype(np.int16)
    with wave.open(os.path.join(HEDEF, ad + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(veri.tobytes())


def main():
    os.makedirs(HEDEF, exist_ok=True)
    # dokunma: kisa, yumusak "pop"
    n = int(SR * 0.07)
    t = np.arange(n) / SR
    f = 900 * np.exp(-t * 30) + 420
    faz = 2 * np.pi * np.cumsum(f) / SR
    yaz("dokunma", np.sin(faz) * zarf(n, 0.002, 45))

    # dogru: yukselen parlak arpej (C6-E6-G6)
    yaz("dogru", karistir([
        (0.00, nota(1046.5, 0.35, 0.5, 9)),
        (0.08, nota(1318.5, 0.35, 0.5, 9)),
        (0.16, nota(1568.0, 0.55, 0.6, 6)),
    ], 0.75))

    # yanlis: alcalan iki ton, yumusak kare dalga
    def bas_ton(fr, sure):
        n = int(SR * sure)
        t = np.arange(n) / SR
        s = np.sin(2 * np.pi * fr * t) + 0.3 * np.sin(2 * np.pi * fr * 3 * t) / 3 + 0.15 * np.sin(2 * np.pi * fr * 5 * t) / 5
        return 0.5 * s * zarf(n, 0.006, 5)
    yaz("yanlis", karistir([(0.0, bas_ton(311.1, 0.22)), (0.16, bas_ton(233.1, 0.42))], 0.62))

    # tik: tahta blok benzeri kisa tik (son 5 saniye)
    n = int(SR * 0.06)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * 1850 * t) * np.exp(-t * 90) + 0.4 * np.sin(2 * np.pi * 3700 * t) * np.exp(-t * 140)
    yaz("tik", s)

    # sonuc: kisa kutlama jingle'i
    yaz("sonuc", karistir([
        (0.00, nota(784.0, 0.3, 0.45, 8)),
        (0.12, nota(988.0, 0.3, 0.45, 8)),
        (0.24, nota(1174.7, 0.3, 0.45, 8)),
        (0.36, nota(1568.0, 0.8, 0.55, 4)),
        (0.36, nota(1174.7, 0.8, 0.25, 4)),
    ], 1.2))
    print("sesler yazildi:", HEDEF)


if __name__ == "__main__":
    main()
