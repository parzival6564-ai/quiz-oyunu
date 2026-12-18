class_name SesDugmesi
extends Control
## Giris ekranindaki yuvarlak beyaz ses ac/kapat dugmesi (64x64, hap stilinde).

var _tw: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	size = Vector2(64, 64)
	pivot_offset = size * 0.5


func _gui_input(olay: InputEvent) -> void:
	if olay is InputEventMouseButton and olay.button_index == MOUSE_BUTTON_LEFT:
		if olay.pressed:
			_olcek(0.9, 0.08)
		else:
			_olcek(1.0, 0.3)
			if Rect2(Vector2.ZERO, size).has_point(olay.position):
				Ses.ayarla(not Ses.acik)
				Ses.cal("dokunma", -4.0)
				queue_redraw()
		accept_event()


func _olcek(hedef: float, sure: float) -> void:
	if _tw:
		_tw.kill()
	_tw = create_tween()
	_tw.tween_property(self, "scale", Vector2(hedef, hedef), sure).set_trans(Tween.TRANS_BACK if hedef >= 1.0 else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var m := size * 0.5
	var r := size.x * 0.5
	for i in 4:
		draw_circle(m + Vector2(0, 2.5 + i * 0.9), r + 1.0 - i * 0.2, Color(0.13, 0.04, 0.30, 0.10), true, -1.0, true)
	draw_circle(m, r + 1.2, Color(0.22, 0.09, 0.42, 0.6), true, -1.0, true)
	draw_circle(m, r, Color.WHITE, true, -1.0, true)
	var k := Cizim.KOYU_YAZI
	# hoparlor
	var o := m + Vector2(-7, 0)
	var govde := PackedVector2Array([
		o + Vector2(-12, -6), o + Vector2(-5, -6), o + Vector2(5, -14), o + Vector2(5, 14), o + Vector2(-5, 6), o + Vector2(-12, 6)])
	Cizim.dolu(self, Cizim.yuvarlak_cokgen(govde, 2.0), k)
	if Ses.acik:
		draw_arc(o + Vector2(7, 0), 7.0, -0.9, 0.9, 16, k, 3.5, true)
		draw_arc(o + Vector2(7, 0), 14.0, -0.9, 0.9, 20, k, 3.5, true)
	else:
		var c := o + Vector2(17, 0)
		draw_line(c + Vector2(-6, -6), c + Vector2(6, 6), k, 3.5, true)
		draw_line(c + Vector2(6, -6), c + Vector2(-6, 6), k, 3.5, true)
