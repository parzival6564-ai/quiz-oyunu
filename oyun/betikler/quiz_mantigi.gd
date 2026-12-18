class_name QuizMantigi
extends RefCounted
## Oyunun saf mantigi (gorselden bagimsiz, basziz testle denenir).

var sorular: Array = []
var sure := 30
var puan_basi := 250
var indeks := 0
var skor := 0
var dogru_sayisi := 0
var yanlis_sayisi := 0
## Bir soruya cevap verildi / sure doldu; bir sonraki soruya gecilene kadar yeni cevap kabul edilmez.
var kilitli := false


static func dosyadan(yol := "res://veri/sorular.json") -> QuizMantigi:
	var q := QuizMantigi.new()
	var f := FileAccess.open(yol, FileAccess.READ)
	if f == null:
		push_error("Soru dosyasi acilamadi: %s" % yol)
		return q
	var veri: Variant = JSON.parse_string(f.get_as_text())
	if typeof(veri) != TYPE_DICTIONARY:
		push_error("Soru dosyasi bozuk: %s" % yol)
		return q
	q.sure = int(veri.get("soru_suresi", 30))
	q.puan_basi = int(veri.get("dogru_puani", 250))
	q.sorular = veri.get("sorular", [])
	return q


func sifirla() -> void:
	indeks = 0
	skor = 0
	dogru_sayisi = 0
	yanlis_sayisi = 0
	kilitli = false


func soru_sayisi() -> int:
	return sorular.size()


func bitti_mi() -> bool:
	return indeks >= sorular.size()


func mevcut() -> Dictionary:
	if bitti_mi():
		return {}
	return sorular[indeks]


## Secilen sikki degerlendirir. Kilitliyse (ikinci dokunus) bos sozluk doner ve puan degismez.
func cevapla(secim: int) -> Dictionary:
	if kilitli or bitti_mi():
		return {}
	kilitli = true
	var dogru := int(mevcut()["dogru"])
	var dogru_mu := secim == dogru
	if dogru_mu:
		skor += puan_basi
		dogru_sayisi += 1
	else:
		yanlis_sayisi += 1
	return {"dogru_mu": dogru_mu, "secim": secim, "dogru": dogru, "sure_doldu": false}


## Sure bitti: soru yanlis sayilir.
func sure_doldu() -> Dictionary:
	if kilitli or bitti_mi():
		return {}
	kilitli = true
	yanlis_sayisi += 1
	return {"dogru_mu": false, "secim": -1, "dogru": int(mevcut()["dogru"]), "sure_doldu": true}


## Sonraki soruya gecer; soru kaldiysa true.
func sonraki() -> bool:
	if not bitti_mi():
		indeks += 1
	kilitli = false
	return not bitti_mi()
