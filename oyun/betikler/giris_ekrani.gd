extends Control
## Giris ekrani: oyun adi (beyaz kart), buyuk yesil OYNA dugmesi, ses ac/kapat.

signal oyna

var kart: SoruKarti
var dugme: CevapDugmesi
var ses_dugmesi: SesDugmesi
var _basladi := false


func _ready() -> void:
	size = Vector2(1344, 756)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	kart = SoruKarti.new()
	kart.yazi_boyu = 42
	kart.position = Vector2(138, 415)
	kart.size = Vector2(1068, 90)
	add_child(kart)
	kart.metin = "Kegel Bilgi Yarışması"

	dugme = CevapDugmesi.new()
	dugme.ortali = true
	dugme.yazi_boyu = 40
	dugme.sekil = 3
	dugme.yuz_rengi = Color("04c455")
	dugme.dudak_rengi = Color("0b9650")
	dugme.position = Vector2(411.5, 568)
	dugme.size = Vector2(521, 86)
	add_child(dugme)
	dugme.metin = "OYNA"
	dugme.secildi.connect(func(_i):
		if _basladi:
			return
		_basladi = true
		oyna.emit())

	ses_dugmesi = SesDugmesi.new()
	ses_dugmesi.position = Vector2(1246, 35)
	add_child(ses_dugmesi)


func kenar_bosluk(_sol: float, sag: float) -> void:
	ses_dugmesi.position.x = minf(1246.0, 1344.0 - sag - 12.0 - 64.0)


func hazirla(animasyon := true) -> void:
	_basladi = false
	dugme.sifirla()
	if not animasyon:
		return
	var ogeler: Array[Control] = [kart, dugme]
	for i in ogeler.size():
		var o := ogeler[i]
		var hedef := o.position
		o.position = hedef + Vector2(0, 22)
		o.modulate.a = 0.0
		var tw := create_tween().set_parallel()
		tw.tween_property(o, "position", hedef, 0.55).set_delay(0.1 + i * 0.08).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
		tw.tween_property(o, "modulate:a", 1.0, 0.35).set_delay(0.1 + i * 0.08).set_trans(Tween.TRANS_SINE)
	# OYNA dugmesi hafifce "nefes alir" (dokunulabilir oldugunu hissettirir)
	var nabiz := create_tween().set_loops()
	nabiz.tween_interval(1.2)
	nabiz.tween_property(dugme, "scale", Vector2(1.03, 1.03), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	nabiz.tween_property(dugme, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	dugme.set_meta("nabiz", nabiz)


func birak() -> void:
	if dugme.has_meta("nabiz"):
		var t: Tween = dugme.get_meta("nabiz")
		if t and t.is_valid():
			t.kill()
		dugme.remove_meta("nabiz")
	dugme.scale = Vector2.ONE
