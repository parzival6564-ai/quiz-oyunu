extends Control
## Ana sahne: zemin, karakterler, ayirici cizgi ve ekran akisi (Giris -> Soru -> Sonuc).
## Ekran goruntusu modu:  godot --path oyun -- --ekran-goruntusu [--cikti=<klasor>]

const TASARIM := Vector2(1344, 756)
const GIRIS_SAHNE := preload("res://sahneler/GirisEkrani.tscn")
const SORU_SAHNE := preload("res://sahneler/SoruEkrani.tscn")
const SONUC_SAHNE := preload("res://sahneler/SonucEkrani.tscn")
const AYIRICI_Y := 378.0

var quiz: QuizMantigi
var zemin: ColorRect
var sahne: Control # 1344x756, ortalanmis: konfeti + karakterler
var konfeti: Control
var kiz: TextureRect
var erkek: TextureRect
var ayirici: Control
var katman: Control # ekranlarin durdugu, ortalanmis katman
var giris: Control
var soru: Control
var sonuc: Control
var aktif: Control
var _zaman := 0.0
var _karakter_donuk := false
var _gecis_tw: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	quiz = QuizMantigi.dosyadan()
	_sahne_kur()
	get_viewport().size_changed.connect(_yerlesim)
	_yerlesim()
	if "--ekran-goruntusu" in OS.get_cmdline_user_args():
		_ekran_goruntuleri.call_deferred()
		return
	_ekrana_gec(giris, false)
	giris.hazirla(true)


func _sahne_kur() -> void:
	zemin = ColorRect.new()
	zemin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zemin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://betikler/zemin.gdshader")
	zemin.material = mat
	add_child(zemin)

	sahne = Control.new()
	sahne.size = TASARIM
	sahne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sahne)
	konfeti = Control.new()
	konfeti.set_script(load("res://betikler/konfeti.gd"))
	konfeti.size = TASARIM
	sahne.add_child(konfeti)
	kiz = _karakter("res://varliklar/gorsel/kiz.png", Rect2(372, 92, 300, 286))
	erkek = _karakter("res://varliklar/gorsel/erkek.png", Rect2(726, 74, 266, 304))

	# ayirici cizgi: tum genislik (20:9 ekranda da kenardan kenara)
	ayirici = Control.new()
	ayirici.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ayirici)
	var cizgi := ColorRect.new()
	cizgi.color = Color("8864c4")
	cizgi.position = Vector2(0, 0)
	cizgi.size = Vector2(10, 9)
	cizgi.name = "Cizgi"
	cizgi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ayirici.add_child(cizgi)
	var golge := ColorRect.new()
	golge.color = Color("5f37a1")
	golge.position = Vector2(0, 9)
	golge.size = Vector2(10, 1)
	golge.name = "Golge"
	golge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ayirici.add_child(golge)
	var golge2 := ColorRect.new()
	golge2.color = Color("593098")
	golge2.position = Vector2(0, 10)
	golge2.size = Vector2(10, 1)
	golge2.name = "Golge2"
	golge2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ayirici.add_child(golge2)

	katman = Control.new()
	katman.size = TASARIM
	katman.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(katman)
	giris = GIRIS_SAHNE.instantiate()
	soru = SORU_SAHNE.instantiate()
	sonuc = SONUC_SAHNE.instantiate()
	for e in [giris, soru, sonuc]:
		e.visible = false
		katman.add_child(e)
	soru.quiz = quiz
	giris.oyna.connect(_oyun_baslat)
	soru.devam.connect(_sonraki)
	sonuc.tekrar.connect(_oyun_baslat)


func _karakter(yol: String, r: Rect2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = load(yol)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.position = r.position
	t.size = r.size
	t.pivot_offset = Vector2(r.size.x * 0.5, r.size.y)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sahne.add_child(t)
	return t


func _yerlesim() -> void:
	var gorunen := get_viewport().get_visible_rect().size
	var ofset := floorf((gorunen.x - TASARIM.x) * 0.5)
	var ofset_y := floorf((gorunen.y - TASARIM.y) * 0.5)
	sahne.position = Vector2(ofset, ofset_y)
	katman.position = Vector2(ofset, ofset_y)
	(zemin.material as ShaderMaterial).set_shader_parameter("tasarim_ofset_x", ofset)
	ayirici.position = Vector2(0, AYIRICI_Y + ofset_y)
	for c in ayirici.get_children():
		c.size.x = gorunen.x
	# cihaz centigi: haplari guvenli alana al
	var sol := 0.0
	var sag := 0.0
	if OS.has_feature("mobile"):
		var guvenli := DisplayServer.get_display_safe_area()
		var pencere := DisplayServer.window_get_size()
		if pencere.x > 0 and guvenli.size.x > 0:
			var k := gorunen.x / float(pencere.x)
			sol = maxf(0.0, guvenli.position.x * k) - ofset
			sag = maxf(0.0, (pencere.x - guvenli.end.x) * k) - ofset
	soru.kenar_bosluk(sol, sag)
	giris.kenar_bosluk(sol, sag)


func _process(delta: float) -> void:
	if _karakter_donuk:
		return
	_zaman += delta
	# hafif nefes alma (alt kenar sabit, ayirici cizginin altinda kalir)
	var n1 := sin(_zaman * 1.9)
	var n2 := sin(_zaman * 1.6 + 1.7)
	kiz.scale = Vector2(1.0 + 0.004 * n1, 1.0 + 0.010 * n1) * kiz.get_meta("zipla", 1.0)
	erkek.scale = Vector2(1.0 + 0.004 * n2, 1.0 + 0.009 * n2) * erkek.get_meta("zipla", 1.0)
	kiz.rotation = sin(_zaman * 0.9) * 0.006
	erkek.rotation = sin(_zaman * 0.8 + 2.0) * 0.005


func _karakter_sevin() -> void:
	for i in 2:
		var k: TextureRect = [kiz, erkek][i]
		var tw := create_tween()
		tw.tween_method(func(v): k.set_meta("zipla", v), 1.0, 1.045, 0.14).set_delay(i * 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v): k.set_meta("zipla", v), 1.045, 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ---------------------------------------------------------------- akis

func _ekrana_gec(hedef: Control, animasyon := true) -> void:
	if aktif == hedef:
		return
	var onceki := aktif
	aktif = hedef
	if _gecis_tw and _gecis_tw.is_valid():
		_gecis_tw.kill()
	for e in [giris, soru, sonuc]:
		if e != hedef and e != onceki:
			e.visible = false
	hedef.visible = true
	if onceki == giris:
		giris.birak()
	if onceki == soru:
		soru.durdur()
	if not animasyon:
		hedef.modulate.a = 1.0
		if onceki:
			onceki.visible = false
		return
	hedef.modulate.a = 0.0
	_gecis_tw = create_tween().set_parallel()
	if onceki:
		_gecis_tw.tween_property(onceki, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_SINE)
	_gecis_tw.tween_property(hedef, "modulate:a", 1.0, 0.3).set_delay(0.12).set_trans(Tween.TRANS_SINE)
	_gecis_tw.chain().tween_callback(func():
		if onceki and onceki != aktif:
			onceki.visible = false)


func _oyun_baslat() -> void:
	quiz.sifirla()
	_soru_goster()
	_ekrana_gec(soru)


func _soru_goster(animasyon := true) -> void:
	soru.kur(quiz.mevcut(), quiz.indeks + 1, quiz.soru_sayisi(), quiz.skor, quiz.sure, animasyon)


func _sonraki() -> void:
	if aktif != soru:
		return
	if quiz.sonraki():
		_soru_goster()
	else:
		Ses.cal("sonuc")
		sonuc.goster(quiz.skor, quiz.puan_basi * quiz.soru_sayisi(), quiz.dogru_sayisi, quiz.yanlis_sayisi)
		_ekrana_gec(sonuc)
		_karakter_sevin()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_geri()


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()


func _geri() -> void:
	if aktif == giris or aktif == null:
		get_tree().quit()
	else:
		soru.durdur()
		_ekrana_gec(giris)
		giris.hazirla(true)


# ---------------------------------------------------------------- ekran goruntusu modu

func _ekran_goruntuleri() -> void:
	var cikti := ProjectSettings.globalize_path("res://").path_join("../ekran_goruntuleri").simplify_path()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cikti="):
			cikti = a.substr(8)
	DirAccess.make_dir_recursive_absolute(cikti)
	AudioServer.set_bus_mute(0, true) # sessiz cek; ses dugmesi acik gorunur
	Ses.acik = true
	konfeti.donmus = true
	_karakter_donuk = true
	var olculer := [[Vector2i(1344, 756), "16x9"], [Vector2i(2160, 1080), "18x9"], [Vector2i(2400, 1080), "20x9"]]
	for o in olculer:
		var boyut: Vector2i = o[0]
		var ek: String = o[1]
		get_window().size = boyut
		await _kare_bekle(4)
		print("pencere ", get_window().size, " gorunen ", get_viewport().get_visible_rect().size)
		# giris
		_ekrana_gec(giris, false)
		giris.hazirla(false)
		await _kaydet(cikti, ek, "giris")
		# 5 soru
		quiz.sifirla()
		_ekrana_gec(soru, false)
		for i in quiz.soru_sayisi():
			quiz.indeks = i
			quiz.kilitli = false
			soru.kur(quiz.mevcut(), i + 1, quiz.soru_sayisi(), 250 * i, quiz.sure, false)
			soru.calisiyor = false
			await _kaydet(cikti, ek, "soru%d" % (i + 1))
		# dogru (soru 1, dogru cevap)
		quiz.sifirla()
		soru.kur(quiz.mevcut(), 1, 5, 0, quiz.sure, false)
		soru.calisiyor = false
		soru.kalan = 18.0
		soru.sayac.deger = 18
		soru.sayac.oran = 18.0 / quiz.sure
		soru.geri_bildirim(quiz.cevapla(int(quiz.mevcut()["dogru"])), true)
		await _kaydet(cikti, ek, "dogru")
		# yanlis (soru 2, A secildi)
		quiz.sonraki()
		soru.kur(quiz.mevcut(), 2, 5, quiz.skor, quiz.sure, false)
		soru.calisiyor = false
		soru.sayac.deger = 12
		soru.sayac.oran = 12.0 / quiz.sure
		soru.geri_bildirim(quiz.cevapla(0), true)
		await _kaydet(cikti, ek, "yanlis")
		# sure doldu (soru 3)
		quiz.sonraki()
		soru.kur(quiz.mevcut(), 3, 5, quiz.skor, quiz.sure, false)
		soru.calisiyor = false
		soru.sayac.deger = 0
		soru.sayac.oran = 0.0
		soru.geri_bildirim(quiz.sure_doldu(), true)
		await _kaydet(cikti, ek, "sure_doldu")
		# sonuc
		_ekrana_gec(sonuc, false)
		sonuc.goster(750, 1250, 3, 2, false)
		await _kaydet(cikti, ek, "sonuc")
		# referansla karsilastirma karesi (yalniz 16:9)
		if ek == "16x9":
			_ekrana_gec(soru, false)
			soru.kur({"soru": "Güneş sistemindeki en büyük gezegen hangisidir?", "siklar": ["Mars", "Jüpiter", "Satürn", "Neptün"]}, 2, 5, 250, 25.0, false)
			soru.calisiyor = false
			var yol := cikti.path_join("karsilastirma.png")
			await _kare_bekle(3)
			get_viewport().get_texture().get_image().save_png(yol)
			print("kaydedildi ", yol)
	get_tree().quit()


func _kare_bekle(n: int) -> void:
	for i in n:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw


func _kaydet(cikti: String, ek: String, ad: String) -> void:
	await _kare_bekle(3)
	var yol := cikti.path_join("%s_%s.png" % [ek, ad])
	get_viewport().get_texture().get_image().save_png(yol)
	print("kaydedildi ", yol)
