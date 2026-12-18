# Kegel Bilgi Yarışması

5 soruluk, yatay ekranlı Android bilgi yarışması (Godot 4.7, GDScript). Görünüm `referans_2_kahoot_enerjik_2d.png` görselinin birebir aynısı.

## Telefonda denemek
`build/KegelBilgiYarismasi.apk` dosyasını telefona at, aç, "bilinmeyen kaynaklardan yükleme" iznini ver ve kur.

## Klasörler
| Klasör | İçerik |
|---|---|
| `oyun/` | Godot projesi (`project.godot`, `export_presets.cfg`) |
| `oyun/sahneler/` | Ana, GirisEkrani, SoruEkrani, SonucEkrani |
| `oyun/betikler/` | Ekran akışı, quiz mantığı, zemin shader'ı, konfeti, sayaç, düğmeler, ses |
| `oyun/veri/sorular.json` | 5 soru, şıklar, cevap anahtarı, süre (30 sn), puan (250) |
| `oyun/varliklar/` | `gorsel/` (karakterler, ikon), `font/` (Inter + OFL lisansı), `ses/` |
| `oyun/testler/` | Başsız mantık testi (APK'ya girmez) |
| `araclar/` | Karakter kesme, ses üretme, ikon üretme, referans karşılaştırma betikleri |
| `ekran_goruntuleri/` | Oyunun kendi ürettiği denetim kareleri (16:9, 18:9, 20:9) |
| `build/` | APK |

## Açmak
Godot 4.7.2 (.NET sürümü, bu bilgisayarda `C:\Users\hp\Godot\Godot_v4.7.2-stable_mono_win64`) ile `oyun/project.godot` dosyasını aç. Kod yalnız GDScript.

Soruları değiştirmek için yalnız `oyun/veri/sorular.json` dosyasını düzenlemek yeterli (`dogru`: 0=A, 1=B, 2=C, 3=D).

## Derlemek (APK)
```
cd oyun
Godot_v4.7.2-stable_mono_win64_console.exe --headless --export-debug "Android" ../build/KegelBilgiYarismasi.apk
```
Gerekenler: Android SDK, Java (Android Studio jbr), Godot editör ayarlarında tanımlı debug anahtarı. APK debug imzalıdır (paket `com.rumeysa.kegelquiz`, arm64-v8a + armeabi-v7a).

## Test ve denetim
```
cd oyun
Godot_..._console.exe --headless res://testler/MantikTesti.tscn     # mantık testi
Godot_..._console.exe -- --ekran-goruntusu                          # ekran_goruntuleri/ karelerini üretir
python ../araclar/karsilastir.py                                    # referansla yan yana / fark
```

## Varlıkları yeniden üretmek
- Sesler: `python araclar/ses_uret.py` (numpy; sentez, indirilen ses yok)
- İkon: `python araclar/ikon_uret.py` (Pillow)
- Karakterler: `python araclar/karakter_kes.py --esrgan <realesrgan-ncnn-vulkan.exe>` (rembg isnet-anime + Real-ESRGAN, tamamen yerelde)
