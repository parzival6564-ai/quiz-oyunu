class_name Cizim
extends RefCounted
## Ortak cizim yardimcilari (yuvarlak koseli ucgen, parilti yildizi, yazi olcme).

const KOYU_YAZI := Color("2a1554")
const FONT_YOLU := "res://varliklar/font/Inter-Bold.ttf"
const CAP_ORANI := 0.7275 # Inter buyuk harf yuksekligi / font boyu

static var _font: Font
static var _kutular := {}


static func font() -> Font:
	if _font == null:
		_font = load(FONT_YOLU)
	return _font


## Kose yaricapli dolu dikdortgen (StyleBoxFlat onbellekli).
static func kutu(ci: CanvasItem, r: Rect2, renk: Color, yaricap: float) -> void:
	var anahtar := "%d" % roundi(yaricap * 10.0)
	var sb: StyleBoxFlat = _kutular.get(anahtar)
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.set_corner_radius_all(roundi(yaricap))
		sb.corner_detail = 16
		sb.anti_aliasing = true
		sb.anti_aliasing_size = 1.0
		_kutular[anahtar] = sb
	sb.bg_color = renk
	ci.draw_style_box(sb, r)


## Yuvarlatilmis koseli cokgen noktalari.
static func yuvarlak_cokgen(noktalar: PackedVector2Array, r: float, adim := 6) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := noktalar.size()
	for i in n:
		var p := noktalar[i]
		var a := noktalar[(i - 1 + n) % n]
		var b := noktalar[(i + 1) % n]
		var da := (a - p).normalized()
		var db := (b - p).normalized()
		var aci := da.angle_to(db)
		var yarim := absf(aci) * 0.5
		var t := r / tan(yarim)
		t = minf(t, minf(p.distance_to(a), p.distance_to(b)) * 0.45)
		var rr := t * tan(yarim)
		var p1 := p + da * t
		var p2 := p + db * t
		var bis := (da + db).normalized()
		var merkez := p + bis * (rr / sin(yarim))
		var a1 := (p1 - merkez).angle()
		var a2 := (p2 - merkez).angle()
		var fark := wrapf(a2 - a1, -PI, PI)
		for k in adim + 1:
			var aa := a1 + fark * float(k) / float(adim)
			out.append(merkez + Vector2(cos(aa), sin(aa)) * rr)
	return out


static func donustur(noktalar: PackedVector2Array, merkez: Vector2, aci: float, olcek := 1.0, kayma := Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in noktalar:
		out.append(merkez + kayma + ((p - merkez) * olcek).rotated(aci))
	return out


## Dort koseli parilti yildizi (ic bukey kenarli).
static func parilti(merkez: Vector2, yaricap: Vector2, us := 2.3) -> PackedVector2Array:
	var out := PackedVector2Array()
	var n := 48
	for i in n:
		var t := TAU * float(i) / float(n)
		var c := cos(t)
		var s := sin(t)
		out.append(merkez + Vector2(signf(c) * pow(absf(c), us) * yaricap.x, signf(s) * pow(absf(s), us) * yaricap.y))
	return out


static func dolu(ci: CanvasItem, noktalar: PackedVector2Array, renk: Color) -> void:
	ci.draw_colored_polygon(noktalar, renk)
	var kapali := noktalar.duplicate()
	kapali.append(noktalar[0])
	ci.draw_polyline(kapali, renk, 1.0, true)


static func cizgi_kapali(ci: CanvasItem, noktalar: PackedVector2Array, renk: Color, kalinlik: float) -> void:
	var kapali := noktalar.duplicate()
	kapali.append(noktalar[0])
	kapali.append(noktalar[1])
	ci.draw_polyline(kapali, renk, kalinlik, true)


## Ortalanmis tek satir yazi; dikey konum buyuk harf yuksekligine gore ortalanir.
static func yazi_ortala(ci: CanvasItem, metin: String, merkez: Vector2, boyut: int, renk: Color) -> void:
	var f := font()
	var w := f.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boyut).x
	ci.draw_string(f, Vector2(merkez.x - w * 0.5, merkez.y + boyut * CAP_ORANI * 0.5), metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boyut, renk)


## Metni verilen genislige en fazla `satir` satirda sigdiran paragraf.
## En buyuk boyuttan baslar, sigmazsa kuculur.
## Donus: {"p": TextParagraph, "boyut": int, "hiza": int, "genislik": float}
static func paragraf(metin: String, genislik: float, en_buyuk: int, en_kucuk: int, satir: int, hiza := HORIZONTAL_ALIGNMENT_LEFT, cok_satir_en_buyuk := 28) -> Dictionary:
	var f := font()
	var p: TextParagraph
	var secilen := en_kucuk
	for boyut in range(en_buyuk, en_kucuk - 1, -1):
		p = TextParagraph.new()
		p.add_string(metin, f, boyut)
		p.width = genislik
		p.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND
		secilen = boyut
		if p.get_line_count() > 1 and boyut > cok_satir_en_buyuk:
			continue # iki satira inen metin, dugmeye ferah sigsin diye biraz kuculur
		if p.get_line_count() <= satir:
			var tasma := false
			for i in p.get_line_count():
				if satir_genisligi(p, metin, i, boyut) > genislik + 0.5:
					tasma = true
			if not tasma:
				break
	return {"p": p, "boyut": secilen, "hiza": hiza, "genislik": genislik, "metin": metin}


## Satirdaki yazinin gercek genisligi (sondaki bosluk haric).
static func satir_genisligi(p: TextParagraph, metin: String, i: int, boyut: int) -> float:
	var ar := p.get_line_range(i)
	var parca := metin.substr(ar.x, ar.y - ar.x).strip_edges()
	return font().get_string_size(parca, HORIZONTAL_ALIGNMENT_LEFT, -1, boyut).x


## Paragrafi, ilk satirin buyuk harf ustu ile son satirin taban cizgisi arasi
## verilen merkeze gelecek sekilde cizer (hizalama burada uygulanir).
static func paragraf_ciz(ci: CanvasItem, par: Dictionary, sol_x: float, merkez_y: float, renk: Color) -> void:
	var p: TextParagraph = par["p"]
	var boyut: int = par["boyut"]
	var n := p.get_line_count()
	if n == 0:
		return
	var cap := boyut * CAP_ORANI
	var aralik: float = boyut * (1.14 if n < 3 else 1.08)
	var toplam := cap + aralik * float(n - 1)
	var ilk_taban := merkez_y - toplam * 0.5 + cap
	for i in n:
		var asc := p.get_line_ascent(i)
		var taban := ilk_taban + aralik * float(i)
		var x := sol_x
		if par["hiza"] == HORIZONTAL_ALIGNMENT_CENTER:
			x += (float(par["genislik"]) - satir_genisligi(p, par["metin"], i, boyut)) * 0.5
		elif par["hiza"] == HORIZONTAL_ALIGNMENT_RIGHT:
			x += float(par["genislik"]) - satir_genisligi(p, par["metin"], i, boyut)
		p.draw_line(ci.get_canvas_item(), Vector2(x, taban - asc), i, renk)
