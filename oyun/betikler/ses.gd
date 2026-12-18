extends Node
## Ses efektleri (otomatik yuklenir: Ses). Ayar user://ayarlar.cfg dosyasinda saklanir.

const AYAR_YOLU := "user://ayarlar.cfg"
const SESLER := ["dokunma", "dogru", "yanlis", "tik", "sonuc"]

var acik := true
var _oynaticilar := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var c := ConfigFile.new()
	if c.load(AYAR_YOLU) == OK:
		acik = bool(c.get_value("ses", "acik", true))
	for ad in SESLER:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://varliklar/ses/%s.wav" % ad)
		p.max_polyphony = 3
		add_child(p)
		_oynaticilar[ad] = p


func cal(ad: String, ses_db := 0.0) -> void:
	if not acik:
		return
	var p: AudioStreamPlayer = _oynaticilar.get(ad)
	if p:
		p.volume_db = ses_db
		p.play()


func ayarla(deger: bool) -> void:
	acik = deger
	var c := ConfigFile.new()
	c.set_value("ses", "acik", acik)
	c.save(AYAR_YOLU)
