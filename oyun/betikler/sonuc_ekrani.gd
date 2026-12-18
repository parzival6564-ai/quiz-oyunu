extends Control
## Sonuc ekrani: toplam skor (beyaz kart), dogru / yanlis sayisi, Tekrar Oyna.

signal tekrar

var kart: SoruKarti
var dogru_kutu: CevapDugmesi
var yanlis_kutu: CevapDugmesi
var dugme: CevapDugmesi
var _basladi := false


func _ready() -> void:
	size = Vector2(1344, 756)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	kart = SoruKarti.new()
	kart.yazi_boyu = 40
	kart.position = Vector2(138, 415)
	kart.size = Vector2(1068, 90)
	add_child(kart)

	dogru_kutu = _kutu(Vector2(138, 530), Color("04c455"), Color("0b9650"), "tik", 3)
	yanlis_kutu = _kutu(Vector2(685, 530), Color("fe4a4d"), Color("cf343c"), "carpi", 0)

	dugme = CevapDugmesi.new()
	dugme.ortali = true
	dugme.yazi_boyu = 36
	dugme.sekil = 1
	dugme.yuz_rengi = Color("2667ff")
	dugme.dudak_rengi = Color("1d50c8")
	dugme.position = Vector2(411.5, 634)
	dugme.size = Vector2(521, 86)
	add_child(dugme)
	dugme.metin = "Tekrar Oyna"
	dugme.secildi.connect(func(_i):
		if _basladi:
			return
		_basladi = true
		tekrar.emit())


func _kutu(konum: Vector2, yuz: Color, dudak: Color, ikon: String, sekil: int) -> CevapDugmesi:
	var k := CevapDugmesi.new()
	k.yuz_rengi = yuz
	k.dudak_rengi = dudak
	k.rozet_ikon = ikon
	k.sekil = sekil
	k.position = konum
	k.size = Vector2(521, 86)
	k.etkin = false
	add_child(k)
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return k


func goster(skor: int, en_yuksek: int, dogru: int, yanlis: int, animasyon := true) -> void:
	_basladi = false
	dugme.sifirla()
	kart.metin = "Toplam Skor: %d / %d" % [skor, en_yuksek]
	dogru_kutu.metin = "Doğru: %d" % dogru
	yanlis_kutu.metin = "Yanlış: %d" % yanlis
	if not animasyon:
		return
	var ogeler: Array[Control] = [kart, dogru_kutu, yanlis_kutu, dugme]
	for i in ogeler.size():
		var o := ogeler[i]
		var hedef := o.position
		o.position = hedef + Vector2(0, 22)
		o.modulate.a = 0.0
		var tw := create_tween().set_parallel()
		var g := 0.12 + i * 0.07
		tw.tween_property(o, "position", hedef, 0.55).set_delay(g).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		tw.tween_property(o, "modulate:a", 1.0, 0.35).set_delay(g).set_trans(Tween.TRANS_SINE)
