class_name Hap
extends Control
## Beyaz hap etiket ("Soru 2 / 5", "Skor: 250"). Referans: 193x64, yaricap 32.

var metin := "":
	set(v):
		metin = v
		queue_redraw()
var pop := 0.0:
	set(v):
		pop = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var yr := size.y * 0.5
	# golge (asagi dogru yumusak), ince koyu kenar, beyaz govde
	for i in 4:
		Cizim.kutu(self, Rect2(r.position + Vector2(0, 2.5 + i * 0.9), r.size).grow(1.0 - i * 0.2), Color(0.13, 0.04, 0.30, 0.10), yr + 1.0)
	Cizim.kutu(self, r.grow(1.2), Color(0.22, 0.09, 0.42, 0.6), yr + 1.2)
	Cizim.kutu(self, r, Color.WHITE, yr)
	var olcek := 1.0 + pop * 0.12
	draw_set_transform(size * 0.5, 0.0, Vector2(olcek, olcek))
	Cizim.yazi_ortala(self, metin, Vector2.ZERO, 31, Cizim.KOYU_YAZI)
	draw_set_transform(Vector2.ZERO)
