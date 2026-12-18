extends Node
## Basziz mantik testi:  godot --headless --path oyun res://testler/MantikTesti.tscn

var hata := 0


func _ready() -> void:
	Ses.acik = false
	_test_bes_dogru()
	_test_bes_yanlis()
	_test_sure_doldu()
	_test_cift_dokunus()
	await _test_ekran_cift_dokunus()
	_test_metin_sigiyor()
	print("SONUC: ", "BASARILI" if hata == 0 else "%d HATA" % hata)
	get_tree().quit(1 if hata else 0)


func _esit(ad: String, gercek, beklenen) -> void:
	if gercek == beklenen:
		print("  ok   ", ad, " = ", gercek)
	else:
		hata += 1
		print("  HATA ", ad, ": ", gercek, " (beklenen ", beklenen, ")")


func _test_bes_dogru() -> void:
	print("5 dogru:")
	var q := QuizMantigi.dosyadan()
	_esit("soru sayisi", q.soru_sayisi(), 5)
	_esit("sure", q.sure, 30)
	_esit("cevap anahtari", q.sorular.map(func(s): return int(s["dogru"])), [0, 1, 2, 3, 0])
	for i in 5:
		q.cevapla(int(q.mevcut()["dogru"]))
		q.sonraki()
	_esit("skor", q.skor, 1250)
	_esit("dogru/yanlis", [q.dogru_sayisi, q.yanlis_sayisi], [5, 0])
	_esit("bitti", q.bitti_mi(), true)


func _test_bes_yanlis() -> void:
	print("5 yanlis:")
	var q := QuizMantigi.dosyadan()
	for i in 5:
		q.cevapla((int(q.mevcut()["dogru"]) + 1) % 4)
		q.sonraki()
	_esit("skor", q.skor, 0)
	_esit("dogru/yanlis", [q.dogru_sayisi, q.yanlis_sayisi], [0, 5])


func _test_sure_doldu() -> void:
	print("sure doldu:")
	var q := QuizMantigi.dosyadan()
	var s := q.sure_doldu()
	_esit("sure_doldu bayragi", s.get("sure_doldu"), true)
	_esit("yanlis sayildi", [q.skor, q.dogru_sayisi, q.yanlis_sayisi], [0, 0, 1])
	_esit("sonra cevap kabul edilmez", q.cevapla(0).is_empty(), true)
	_esit("skor degismedi", q.skor, 0)


func _test_cift_dokunus() -> void:
	print("cift dokunus (mantik):")
	var q := QuizMantigi.dosyadan()
	q.cevapla(0)
	var ikinci := q.cevapla(0)
	_esit("ikinci dokunus yok sayildi", ikinci.is_empty(), true)
	_esit("skor bir kez", q.skor, 250)
	_esit("sure dolsa da degismez", q.sure_doldu().is_empty(), true)
	_esit("dogru/yanlis", [q.dogru_sayisi, q.yanlis_sayisi], [1, 0])


func _test_ekran_cift_dokunus() -> void:
	print("cift dokunus (soru ekrani):")
	var q := QuizMantigi.dosyadan()
	var ekran = load("res://sahneler/SoruEkrani.tscn").instantiate()
	add_child(ekran)
	ekran.quiz = q
	ekran.kur(q.mevcut(), 1, 5, 0, q.sure, false)
	var devam_sayisi := [0]
	ekran.devam.connect(func(): devam_sayisi[0] += 1)
	ekran.dugmeler[0].secildi.emit(0)
	ekran.dugmeler[0].secildi.emit(0)
	ekran.dugmeler[1].secildi.emit(1)
	_esit("skor", q.skor, 250)
	_esit("dogru/yanlis", [q.dogru_sayisi, q.yanlis_sayisi], [1, 0])
	_esit("skor hapi", ekran.hap_skor.metin, "Skor: 250")
	await get_tree().create_timer(2.3).timeout
	_esit("devam bir kez", devam_sayisi[0], 1)
	ekran.queue_free()


func _test_metin_sigiyor() -> void:
	print("uzun metinler sigiyor:")
	var q := QuizMantigi.dosyadan()
	for s in q.sorular:
		var k := Cizim.paragraf(String(s["soru"]), 1068.0 - 90.0, 35, 20, 2, HORIZONTAL_ALIGNMENT_CENTER)
		var kp: TextParagraph = k["p"]
		_esit("soru <=2 satir: " + String(s["soru"]).left(24), kp.get_line_count() <= 2, true)
		for m in s["siklar"]:
			var d := CevapDugmesi.new()
			d.size = Vector2(521, 86)
			d.metin = String(m)
			var r: Dictionary = d._par
			d.free()
			var p: TextParagraph = r["p"]
			var genis := 0.0
			for i in p.get_line_count():
				genis = maxf(genis, Cizim.satir_genisligi(p, String(m), i, r["boyut"]))
			var ok: bool = p.get_line_count() <= 3 and r["boyut"] >= 22 and genis <= CevapDugmesi.YAZI_SAG - CevapDugmesi.YAZI_X + 0.5
			_esit("sik (%d px, %d satir) %s" % [r["boyut"], p.get_line_count(), String(m).left(28)], ok, true)
