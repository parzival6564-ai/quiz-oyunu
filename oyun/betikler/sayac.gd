class_name Sayac
extends Control
## Renkli halkali geri sayim. Merkez (70,70); referansta merkez (671.5, 98).

const MERKEZ := Vector2(70, 70)
const BEYAZ_R := 63.5
const HALKA_R := 50.0
const HALKA_K := 11.0
# saat yonunde, tepeden itibaren derece: [baslangic, bitis, renk]
const DILIMLER := [
	[-2.0, 89.0, Color("f75a66")],
	[89.0, 181.0, Color("8a4cd2")],
	[181.0, 226.0, Color("3889e4")],
	[226.0, 270.0, Color("3caaa6")],
	[270.0, 312.0, Color("66ba5c")],
	[312.0, 358.0, Color("f8a32a")],
]

var deger := 30:
	set(v):
		deger = v
		queue_redraw()
var oran := 1.0: # kalan sure / toplam sure
	set(v):
		oran = clampf(v, 0.0, 1.0)
		queue_redraw()
var nabiz := 0.0:
	set(v):
		nabiz = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(140, 140)
	size = Vector2(140, 140)


func _draw() -> void:
	# yumusak golge + ince koyu kenar (referanstaki gibi)
	for i in 4:
		draw_circle(MERKEZ + Vector2(0, 4.0 + i), BEYAZ_R + 1.5 - i * 0.5, Color(0.17, 0.05, 0.33, 0.07), true, -1.0, true)
	draw_circle(MERKEZ, BEYAZ_R + 1.2, Color(0.27, 0.12, 0.45, 0.55), true, -1.0, true)
	draw_circle(MERKEZ, BEYAZ_R, Color.WHITE, true, -1.0, true)

	# bos iz (sure azaldikca gorunur)
	if oran < 0.999:
		draw_arc(MERKEZ, HALKA_R, 0, TAU, 96, Color("efe9f7"), HALKA_K, true)
	var bitis_deg := -2.0 + 360.0 * oran
	for d in DILIMLER:
		var a0: float = d[0]
		var a1: float = minf(d[1], bitis_deg)
		if a1 <= a0:
			continue
		var n := maxi(3, int((a1 - a0) / 3.0))
		# komsu dilimle yumusak gecis icin hafif ust uste bindir
		var bas := deg_to_rad(a0 - 90.0 - (0.8 if a0 > -2.0 else 0.0))
		var son := deg_to_rad(a1 - 90.0)
		draw_arc(MERKEZ, HALKA_R, bas, son, n, d[2], HALKA_K, true)

	var olcek := 1.0 + nabiz * 0.16
	draw_set_transform(MERKEZ, 0.0, Vector2(olcek, olcek))
	Cizim.yazi_ortala(self, str(deger), Vector2.ZERO, 48, Color("2e1860"))
	draw_set_transform(Vector2.ZERO)
