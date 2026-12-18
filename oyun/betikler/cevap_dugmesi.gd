class_name CevapDugmesi
extends Control
## Renkli, alt dudakli (3B) dugme. Sik dugmeleri, OYNA ve Tekrar Oyna icin kullanilir.
## Referans olculeri: 521 x 86 (yuz 79 + dudak 7), kose yaricapi 14,
## harf rozeti merkez (39, 39.5) r 25.5, yazi x=85'ten baslar.

signal secildi(indeks: int)

enum Durum { NORMAL, DOGRU, YANLIS, SOLUK }

const YUZ_H := 79.0
const DUDAK_H := 7.0
const YARICAP := 14.0
const ROZET := Vector2(39, 39.5)
const ROZET_R := 25.5
const YAZI_X := 85.0
const YAZI_SAG := 446.0

@export var indeks := 0
@export var yuz_rengi := Color("fe4a4d")
@export var dudak_rengi := Color("cf343c")
@export var harf := "A"
@export var sekil := 0 # 0: daire+ucgen, 1: elmas+ucgen, 2: elmas+kare, 3: kare+ucgen
@export var ortali := false # harfsiz, ortalanmis yazi (OYNA / Tekrar Oyna)
@export var yazi_boyu := 35
@export var rozet_ikon := "" # "tik" / "carpi": harf yerine ikon (sonuc ekrani)

var metin := "":
	set(v):
		metin = v
		_paragraf_hazirla()
		queue_redraw()
var durum := Durum.NORMAL:
	set(v):
		durum = v
		queue_redraw()
var ikon_olcek := 0.0:
	set(v):
		ikon_olcek = v
		queue_redraw()
var etkin := true
var _basili := false
var _basma := 0.0:
	set(v):
		_basma = v
		queue_redraw()
var _par: Dictionary = {}
var _tw: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	pivot_offset = Vector2(size.x * 0.5, YUZ_H * 0.5)
	resized.connect(func():
		pivot_offset = Vector2(size.x * 0.5, YUZ_H * 0.5)
		_paragraf_hazirla())
	_paragraf_hazirla()


func _paragraf_hazirla() -> void:
	if metin == "":
		_par = {}
		return
	if ortali:
		_par = Cizim.paragraf(metin, size.x - 60.0, yazi_boyu, 16, 1, HORIZONTAL_ALIGNMENT_CENTER)
	else:
		# once en fazla 2 satir; bu, yaziyi 22 px'in altina dusuruyorsa telefonda okunur kalsin
		# diye 3 satira izin verilir (yalniz en uzun iki sik)
		_par = Cizim.paragraf(metin, YAZI_SAG - YAZI_X, yazi_boyu, 22, 2)
		var p: TextParagraph = _par["p"]
		if p.get_line_count() > 2 or Cizim.satir_genisligi(p, metin, 0, _par["boyut"]) > YAZI_SAG - YAZI_X + 0.5:
			_par = Cizim.paragraf(metin, YAZI_SAG - YAZI_X, 22, 16, 3)


func _gui_input(olay: InputEvent) -> void:
	if not etkin:
		return
	if olay is InputEventMouseButton and olay.button_index == MOUSE_BUTTON_LEFT:
		if olay.pressed:
			_basili = true
			_bas_animasyonu(true)
		elif _basili:
			_basili = false
			_bas_animasyonu(false)
			if Rect2(Vector2.ZERO, size).has_point(olay.position):
				Ses.cal("dokunma", -4.0)
				secildi.emit(indeks)
		accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _basili:
		_basili = false
		_bas_animasyonu(false)


func _bas_animasyonu(asagi: bool) -> void:
	if _tw:
		_tw.kill()
	_tw = create_tween().set_parallel()
	if asagi:
		_tw.tween_property(self, "scale", Vector2(0.97, 0.97), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tw.tween_property(self, "_basma", 1.0, 0.08)
	else:
		_tw.tween_property(self, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tw.tween_property(self, "_basma", 0.0, 0.18)


func kilitle() -> void:
	etkin = false
	if _basili:
		_basili = false
		_bas_animasyonu(false)


func sifirla() -> void:
	etkin = true
	durum = Durum.NORMAL
	ikon_olcek = 0.0
	scale = Vector2.ONE
	_basma = 0.0
	modulate = Color.WHITE


func _draw() -> void:
	var w := size.x
	var bas := _basma * 3.0 # basilinca yuz dudaga dogru iner
	var tum := Rect2(0, 0, w, YUZ_H + DUDAK_H)
	# koyu ince dis kenar + dudak + yuz
	Cizim.kutu(self, tum.grow(1.3), Color(0.20, 0.07, 0.38, 0.55), YARICAP + 1.3)
	Cizim.kutu(self, tum, dudak_rengi, YARICAP)
	Cizim.kutu(self, Rect2(0, bas, w, YUZ_H), yuz_rengi, YARICAP)

	var oy := Vector2(0, bas)
	if not ortali:
		draw_circle(ROZET + oy, ROZET_R, dudak_rengi, true, -1.0, true)
		if rozet_ikon == "tik":
			_tik_ciz(ROZET + oy, 1.0, Color.WHITE, 5.0)
		elif rozet_ikon == "carpi":
			_carpi_ciz(ROZET + oy, 1.0, Color.WHITE, 5.0)
		else:
			Cizim.yazi_ortala(self, harf, ROZET + oy, 31, Color.WHITE)

	var ikon_var := durum == Durum.DOGRU or durum == Durum.YANLIS
	if not ikon_var or ikon_olcek < 0.5:
		_sekiller_ciz(oy)

	if not _par.is_empty():
		var x := YAZI_X if not ortali else 30.0
		Cizim.paragraf_ciz(self, _par, x, YUZ_H * 0.5 + 0.5 + bas, Color.WHITE)

	if ikon_var and ikon_olcek > 0.0:
		var m := Vector2(w - 44.0, YUZ_H * 0.5) + oy
		var s := ikon_olcek
		draw_circle(m + Vector2(0, 3), 25.0 * s, Color(0, 0, 0, 0.18), true, -1.0, true)
		draw_circle(m, 25.0 * s, Color.WHITE, true, -1.0, true)
		if durum == Durum.DOGRU:
			_tik_ciz(m, s, Color("04c455"), 6.0)
		else:
			_carpi_ciz(m, s, Color("fe4a4d"), 6.0)


func _tik_ciz(m: Vector2, s: float, renk: Color, k: float) -> void:
	var nk := PackedVector2Array([m + Vector2(-11, 0) * s, m + Vector2(-3.5, 8) * s, m + Vector2(12, -9) * s])
	draw_polyline(nk, renk, k * s, true)
	draw_circle(nk[0], k * s * 0.5, renk, true, -1.0, true)
	draw_circle(nk[1], k * s * 0.5, renk, true, -1.0, true)
	draw_circle(nk[2], k * s * 0.5, renk, true, -1.0, true)


func _carpi_ciz(m: Vector2, s: float, renk: Color, k: float) -> void:
	var d := 9.0 * s
	draw_line(m + Vector2(-d, -d), m + Vector2(d, d), renk, k * s, true)
	draw_line(m + Vector2(d, -d), m + Vector2(-d, d), renk, k * s, true)
	for q in [Vector2(-d, -d), Vector2(d, d), Vector2(d, -d), Vector2(-d, d)]:
		draw_circle(m + q, k * s * 0.5, renk, true, -1.0, true)


func _sekiller_ciz(oy: Vector2) -> void:
	# sag ustteki kucuk saydam sekiller (dugmenin sag kenarina gore)
	var o := Vector2(size.x - 521.0, 0) + oy
	match sekil:
		0:
			draw_circle(o + Vector2(491, 27.5), 10.5, _sekil_rengi(), true, -1.0, true)
			_ucgen(o, [Vector2(458, 46), Vector2(476, 55), Vector2(458, 64)])
		1:
			_kare(o + Vector2(491, 27.5), 8.6, 45.0)
			_ucgen(o, [Vector2(453, 56), Vector2(465, 44), Vector2(473, 64)])
		2:
			_kare(o + Vector2(491, 28), 8.6, 45.0)
			_kare(o + Vector2(464.5, 53.5), 9.5, -15.0)
		3:
			_kare(o + Vector2(491, 27), 9.5, 15.0)
			_ucgen(o, [Vector2(457, 43), Vector2(475, 55), Vector2(458, 64)])


func _ucgen(o: Vector2, nk: Array) -> void:
	var p := PackedVector2Array()
	for q in nk:
		p.append(o + q)
	Cizim.dolu(self, Cizim.yuvarlak_cokgen(p, 3.0), _sekil_rengi())


func _kare(m: Vector2, yarim: float, aci_deg: float) -> void:
	var p := PackedVector2Array()
	for q in [Vector2(-yarim, -yarim), Vector2(yarim, -yarim), Vector2(yarim, yarim), Vector2(-yarim, yarim)]:
		p.append(m + q.rotated(deg_to_rad(aci_deg)))
	Cizim.dolu(self, Cizim.yuvarlak_cokgen(p, 3.0), _sekil_rengi())


func _sekil_rengi() -> Color:
	# referansta %36 saydam beyaz; duz renge onceden karistirildi (kenar halesi olmasin)
	return yuz_rengi.lerp(Color.WHITE, 0.36)
