extends Control
## Soru ekrani: referans gorselin birebir yerlesimi.

signal devam # geri bildirim suresi bitti, sonraki adima gecilebilir

const RENKLER := [
	[Color("fe4a4d"), Color("cf343c")], # A kirmizi
	[Color("2667ff"), Color("1d50c8")], # B mavi
	[Color("fe9d00"), Color("ce7c08")], # C turuncu
	[Color("04c455"), Color("0b9650")], # D yesil
]
const KONUM := [Vector2(138, 530), Vector2(685, 530), Vector2(138, 634), Vector2(685, 634)]
const HARFLER := ["A", "B", "C", "D"]
const GERI_BILDIRIM_SURESI := 2.0
const HAP_SOL_X := 35.0
const HAP_SAG_X := 1116.0

var quiz: QuizMantigi
var hap_soru: Hap
var hap_skor: Hap
var sayac: Sayac
var kart: SoruKarti
var dugmeler: Array[CevapDugmesi] = []

var toplam_sure := 30.0
var kalan := 30.0
var calisiyor := false
var _son_saniye := 30
var _tur := 0 # her yeni soruda artar; eski bekleyen islemleri gecersiz kilar
var _skor_gosterilen := 0
var arka_planda := false # uygulama arka plandayken geri sayim durur


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			arka_planda = true
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			arka_planda = false


func _ready() -> void:
	size = Vector2(1344, 756)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hap_soru = Hap.new()
	hap_soru.position = Vector2(HAP_SOL_X, 35)
	hap_soru.size = Vector2(193, 64)
	add_child(hap_soru)
	hap_skor = Hap.new()
	hap_skor.position = Vector2(HAP_SAG_X, 35)
	hap_skor.size = Vector2(194, 64)
	add_child(hap_skor)
	sayac = Sayac.new()
	sayac.position = Vector2(671.5, 98) - Sayac.MERKEZ
	add_child(sayac)
	kart = SoruKarti.new()
	kart.position = Vector2(138, 415)
	kart.size = Vector2(1068, 90)
	add_child(kart)
	for i in 4:
		var d := CevapDugmesi.new()
		d.indeks = i
		d.harf = HARFLER[i]
		d.sekil = i
		d.yuz_rengi = RENKLER[i][0]
		d.dudak_rengi = RENKLER[i][1]
		d.position = KONUM[i]
		d.size = Vector2(521, 86)
		d.secildi.connect(_secildi)
		add_child(d)
		dugmeler.append(d)


## Cihaz centigi / yuvarlak kose icin haplari iceri alir (tasarim pikseli cinsinden kenar bosluklari).
func kenar_bosluk(sol: float, sag: float) -> void:
	hap_soru.position.x = maxf(HAP_SOL_X, sol + 12.0)
	hap_skor.position.x = minf(HAP_SAG_X, 1344.0 - sag - 12.0 - hap_skor.size.x)


func kur(soru: Dictionary, no: int, toplam: int, skor: int, sure: float, animasyon := true) -> void:
	_tur += 1
	toplam_sure = sure
	kalan = sure
	_son_saniye = ceili(sure)
	hap_soru.metin = "Soru %d / %d" % [no, toplam]
	_skor_gosterilen = skor
	hap_skor.metin = "Skor: %d" % skor
	hap_skor.pop = 0.0
	sayac.deger = ceili(sure)
	sayac.oran = 1.0
	sayac.nabiz = 0.0
	kart.metin = String(soru.get("soru", ""))
	var siklar: Array = soru.get("siklar", [])
	for i in 4:
		var d := dugmeler[i]
		d.sifirla()
		d.metin = String(siklar[i]) if i < siklar.size() else ""
	calisiyor = true
	if animasyon:
		_giris_animasyonu()


func _giris_animasyonu() -> void:
	var ogeler: Array[Control] = [kart]
	for d in dugmeler:
		ogeler.append(d)
	for i in ogeler.size():
		var o := ogeler[i]
		var hedef := o.position
		o.position = hedef + Vector2(0, 22)
		o.modulate.a = 0.0
		var tw := create_tween().set_parallel()
		var gecikme := 0.06 + 0.055 * i
		tw.tween_property(o, "position", hedef, 0.5).set_delay(gecikme).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		tw.tween_property(o, "modulate:a", 1.0, 0.3).set_delay(gecikme).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if not calisiyor or arka_planda:
		return
	kalan = maxf(0.0, kalan - delta)
	sayac.oran = kalan / toplam_sure
	var s := ceili(kalan)
	if s != _son_saniye:
		_son_saniye = s
		sayac.deger = s
		if s <= 5 and s > 0:
			Ses.cal("tik", -3.0)
			var tw := create_tween()
			tw.tween_property(sayac, "nabiz", 1.0, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(sayac, "nabiz", 0.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if kalan <= 0.0:
		var sonuc := quiz.sure_doldu()
		if not sonuc.is_empty():
			geri_bildirim(sonuc)


func _secildi(i: int) -> void:
	if not calisiyor or quiz == null:
		return
	var sonuc := quiz.cevapla(i)
	if sonuc.is_empty():
		return # ikinci dokunus: yok sayilir
	geri_bildirim(sonuc)


## Dogru: secilende yesil tik. Yanlis: secilende kirmizi carpi + dogruda yesil tik.
## Sure doldu: yalniz dogru sik gosterilir.
func geri_bildirim(sonuc: Dictionary, hizli := false) -> void:
	calisiyor = false
	var tur := _tur
	for d in dugmeler:
		d.kilitle()
	var dogru: int = sonuc["dogru"]
	var secim: int = sonuc["secim"]
	for i in 4:
		var d := dugmeler[i]
		if i == dogru:
			d.durum = CevapDugmesi.Durum.DOGRU
		elif i == secim:
			d.durum = CevapDugmesi.Durum.YANLIS
		else:
			d.durum = CevapDugmesi.Durum.SOLUK
	if sonuc["dogru_mu"]:
		Ses.cal("dogru")
		_skor_animasyonu(quiz.skor if quiz else _skor_gosterilen, hizli)
	else:
		Ses.cal("yanlis")
	for i in 4:
		var d := dugmeler[i]
		if hizli:
			d.ikon_olcek = 1.0
			if d.durum == CevapDugmesi.Durum.SOLUK:
				d.modulate.a = 0.5
			continue
		if d.durum == CevapDugmesi.Durum.SOLUK:
			create_tween().tween_property(d, "modulate:a", 0.5, 0.25).set_trans(Tween.TRANS_SINE)
		else:
			var tw := create_tween()
			var gecikme := 0.0 if i == secim or sonuc["sure_doldu"] else 0.18
			tw.tween_property(d, "ikon_olcek", 1.0, 0.42).set_delay(gecikme).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hizli:
		return
	await get_tree().create_timer(GERI_BILDIRIM_SURESI).timeout
	if tur == _tur and is_inside_tree():
		devam.emit()


func _skor_animasyonu(yeni: int, hizli: bool) -> void:
	_skor_gosterilen = yeni
	hap_skor.metin = "Skor: %d" % yeni
	if hizli:
		return
	var tw := create_tween()
	tw.tween_property(hap_skor, "pop", 1.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(hap_skor, "pop", 0.0, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func durdur() -> void:
	calisiyor = false
	_tur += 1
