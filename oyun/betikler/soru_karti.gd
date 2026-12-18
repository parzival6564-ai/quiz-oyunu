class_name SoruKarti
extends Control
## Beyaz soru karti. Referans: 1068 x 90 (yuz 83 + gri dudak 7), kose yaricapi 14.

const YUZ_H := 83.0
const DUDAK_H := 7.0
const YARICAP := 14.0

@export var yazi_boyu := 35

var metin := "":
	set(v):
		metin = v
		_hazirla()
		queue_redraw()
var _par: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_hazirla)


func _hazirla() -> void:
	if metin == "":
		_par = {}
		return
	_par = Cizim.paragraf(metin, size.x - 90.0, yazi_boyu, 20, 2, HORIZONTAL_ALIGNMENT_CENTER)


func _draw() -> void:
	var tum := Rect2(0, 0, size.x, YUZ_H + DUDAK_H)
	Cizim.kutu(self, tum.grow(1.3), Color(0.20, 0.07, 0.38, 0.55), YARICAP + 1.3)
	Cizim.kutu(self, tum, Color("cdcdd0"), YARICAP)
	Cizim.kutu(self, Rect2(0, 0, size.x, YUZ_H), Color.WHITE, YARICAP)
	if not _par.is_empty():
		Cizim.paragraf_ciz(self, _par, 45.0, YUZ_H * 0.5 + 0.5, Color("27134e"))
