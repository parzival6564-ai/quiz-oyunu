extends Control
## Zemindeki konfeti, ucgen, kare, yildiz, nokta ve halka susleri.
## Konum/boyut/renkler referans gorselden olculdu (1344x756 tasarim pikseli).
## Her parca kendi hizinda cok hafif suzulur.

var zaman := 0.0
var donmus := false # ekran goruntusu modunda referans konumunda sabit kalir

# tur: halka, nokta, ucgen, ucgen_cizgi, serit, yildiz, kare
var parcalar := [
	{"tur": "halka", "m": Vector2(10, 225), "r": 82.0, "k": 3.5, "renk": Color("714bae")},
	{"tur": "nokta", "m": Vector2(212, 156), "r": 6.5, "renk": Color("7e5bb9")},
	{"tur": "ucgen_cizgi", "p": [Vector2(208.5, 286), Vector2(169.4, 318.3), Vector2(163.8, 267.1)], "yr": 5.0, "k": 4.0, "renk": Color("8f66c4")},
	{"tur": "ucgen", "p": [Vector2(320.6, 116.7), Vector2(354, 104.3), Vector2(348.9, 141.3)], "yr": 4.0, "renk": Color("e2a67b")},
	{"tur": "serit", "m": Vector2(255, 262), "r": 38.0, "a": [-102.0, -60.0], "k": 9.0, "renk": Color("5fb0c3")},
	{"tur": "yildiz", "m": Vector2(350, 281), "r": Vector2(11, 13), "renk": Color("fbfbfb")},
	{"tur": "serit", "m": Vector2(312, 338), "r": 16.0, "a": [192.0, 252.0], "k": 8.0, "renk": Color("e2638e")},
	{"tur": "nokta", "m": Vector2(420, 52), "r": 9.0, "renk": Color("a26fcc")},
	{"tur": "serit", "m": Vector2(566, 44), "r": 34.0, "a": [118.0, 160.0], "k": 9.0, "renk": Color("e86294")},
	{"tur": "yildiz", "m": Vector2(587, 170), "r": Vector2(10, 11), "renk": Color("efb07a")},
	{"tur": "nokta", "m": Vector2(684, 325), "r": 9.0, "renk": Color("c68ce0")},
	{"tur": "ucgen", "p": [Vector2(805.9, 52), Vector2(807.2, 29.8), Vector2(825.5, 41.6)], "yr": 3.0, "renk": Color("ac77d3")},
	{"tur": "serit", "m": Vector2(723, 232), "r": 26.0, "a": [-80.0, -22.0], "k": 9.0, "renk": Color("63aabe")},
	{"tur": "serit", "m": Vector2(945, 92), "r": 26.0, "a": [195.0, 265.0], "k": 9.0, "renk": Color("63abc3")},
	{"tur": "yildiz", "m": Vector2(957, 127), "r": Vector2(15, 17), "renk": Color("fafcf9")},
	{"tur": "nokta", "m": Vector2(1069, 85), "r": 12.0, "renk": Color("9265c4")},
	{"tur": "serit", "m": Vector2(1095, 234), "r": 81.0, "a": [-129.0, -104.0], "k": 11.0, "renk": Color("ea6990")},
	{"tur": "kare", "m": Vector2(995.5, 227), "r": 10.8, "aci": 42.0, "yr": 3.0, "renk": Color("e4a97f")},
	{"tur": "yildiz", "m": Vector2(1037, 316), "r": Vector2(14, 16), "renk": Color("ba83de")},
	{"tur": "nokta", "m": Vector2(1232, 156), "r": 6.5, "renk": Color("7551b1")},
	{"tur": "ucgen_cizgi", "p": [Vector2(1153.4, 203.7), Vector2(1161.4, 251.8), Vector2(1118.6, 237.2)], "yr": 5.0, "k": 4.0, "renk": Color("9266c7")},
	{"tur": "ucgen", "p": [Vector2(1291.4, 182), Vector2(1306.4, 259.3), Vector2(1232.7, 235.5)], "yr": 9.0, "renk": Color("724eae")},
	{"tur": "serit", "m": Vector2(1165, 310), "r": 24.0, "a": [10.0, 72.0], "k": 9.0, "renk": Color("de9f6c")},
	{"tur": "nokta", "m": Vector2(1262, 317), "r": 7.0, "renk": Color("7350ae")},
]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in parcalar.size():
		var p: Dictionary = parcalar[i]
		# her parcaya sabit, tekrar uretilebilir hareket ayari
		var rng := RandomNumberGenerator.new()
		rng.seed = 7919 * (i + 3)
		p["faz"] = rng.randf() * TAU
		p["hiz"] = rng.randf_range(0.22, 0.42)
		p["genlik"] = Vector2(rng.randf_range(2.0, 5.0), rng.randf_range(3.0, 6.5))
		p["don"] = rng.randf_range(-0.10, 0.10)


func _process(delta: float) -> void:
	if donmus:
		return
	zaman += delta
	queue_redraw()


func _merkez(p: Dictionary) -> Vector2:
	if p.has("m"):
		return p["m"]
	var s := Vector2.ZERO
	for q in p["p"]:
		s += q
	return s / float(p["p"].size())


func _draw() -> void:
	for p in parcalar:
		var t := zaman * float(p["hiz"]) + float(p["faz"])
		var kayma := Vector2.ZERO
		var aci := 0.0
		var olcek := 1.0
		if zaman != 0.0:
			var g: Vector2 = p["genlik"]
			kayma = Vector2(sin(t) * g.x, sin(t * 0.83 + 1.3) * g.y) - Vector2(sin(float(p["faz"])) * g.x, sin(float(p["faz"]) + 1.3) * g.y)
			aci = sin(t * 0.7) * float(p["don"]) - sin(float(p["faz"])) * float(p["don"])
		var m := _merkez(p)
		var renk: Color = p["renk"]
		match p["tur"]:
			"halka":
				draw_arc(m + kayma * 0.5, p["r"], 0, TAU, 96, renk, p["k"], true)
			"nokta":
				draw_circle(m + kayma, p["r"], renk, true, -1.0, true)
			"ucgen":
				var nk := Cizim.yuvarlak_cokgen(PackedVector2Array(p["p"]), p["yr"])
				Cizim.dolu(self, Cizim.donustur(nk, m, aci, olcek, kayma), renk)
			"ucgen_cizgi":
				var nk2 := Cizim.yuvarlak_cokgen(PackedVector2Array(p["p"]), p["yr"])
				Cizim.cizgi_kapali(self, Cizim.donustur(nk2, m, aci, olcek, kayma), renk, p["k"])
			"serit":
				var a: Array = p["a"]
				var yay := PackedVector2Array()
				var r: float = p["r"]
				var k: float = p["k"]
				var a0 := deg_to_rad(float(a[0]))
				var a1 := deg_to_rad(float(a[1]))
				var n := 14
				for i in n + 1:
					var aa := lerpf(a0, a1, float(i) / n)
					yay.append(m + Vector2(cos(aa), sin(aa)) * (r + k * 0.5))
				for i in range(n, -1, -1):
					var aa2 := lerpf(a0, a1, float(i) / n)
					yay.append(m + Vector2(cos(aa2), sin(aa2)) * (r - k * 0.5))
				var orta := m + Vector2(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5)) * r
				Cizim.dolu(self, Cizim.donustur(yay, orta, aci * 2.0, 1.0, kayma), renk)
			"yildiz":
				var pul := 1.0 + (0.06 * sin(t * 2.1) - 0.06 * sin(float(p["faz"])) if zaman != 0.0 else 0.0)
				Cizim.dolu(self, Cizim.parilti(m + kayma * 0.6, p["r"] * pul), renk)
			"kare":
				var r2: float = p["r"]
				var kose := PackedVector2Array([Vector2(-r2, -r2), Vector2(r2, -r2), Vector2(r2, r2), Vector2(-r2, r2)])
				var kare := PackedVector2Array()
				for q in kose:
					kare.append(m + q)
				var yk := Cizim.yuvarlak_cokgen(kare, p["yr"])
				Cizim.dolu(self, Cizim.donustur(yk, m, deg_to_rad(float(p["aci"])) + aci, 1.0, kayma), renk)
