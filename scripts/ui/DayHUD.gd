class_name DayHUD
extends Control
## HUD semanal: día y lugar, objetivo, Bs., sospecha, indicador contextual (E · …),
## medidores opcionales (reloj de tolerancia, escucha) y avisos flotantes.

var title: Label
var objective: Label
var money: Label
var suspicion_bar: ProgressBar
var energy_bar: ProgressBar
var _energy_label: Label
var prompt: Label
var prompt_bg: ColorRect
var status: Label
var meters: Dictionary = {}
var _toasts: Array[Label] = []
var _money_shown := 0.0
var _coin: TextureRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.rect(self, Vector2.ZERO, Vector2(640, 52), Color(0.04, 0.06, 0.08, 0.92))
	UIKit.rect(self, Vector2(0, 52), Vector2(640, 1), Color("5a4a34"))
	title = UIKit.label(self, "", Vector2(10, 2), Vector2(324, 20), 16, UIKit.GOLD)
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

	_coin = TextureRect.new()
	_coin.texture = load("res://assets/sprites/items/moneda_hud_16.png")
	_coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_coin.custom_minimum_size = Vector2(16, 16)
	_coin.size = Vector2(16, 16)
	_coin.position = Vector2(336, 4)
	_coin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_coin)
	money = UIKit.label(self, "0 Bs.", Vector2(356, 2), Vector2(56, 20), 16, UIKit.GOLD_BRIGHT)

	_energy_label = UIKit.label(self, "ENERGÍA", Vector2(418, 3), Vector2(46, 18), 14, Color("22c55e"))
	energy_bar = ProgressBar.new()
	energy_bar.position = Vector2(466, 7)
	energy_bar.size = Vector2(52, 10)
	energy_bar.custom_minimum_size = Vector2(52, 10)
	energy_bar.max_value = 100.0
	energy_bar.show_percentage = false
	UIKit.bar_styles(energy_bar, Color("22c55e"))
	add_child(energy_bar)

	UIKit.label(self, "SOSPECHA", Vector2(526, 3), Vector2(50, 18), 14, UIKit.MUTED)
	suspicion_bar = ProgressBar.new()
	suspicion_bar.position = Vector2(580, 7)
	suspicion_bar.size = Vector2(52, 10)
	suspicion_bar.custom_minimum_size = Vector2(52, 10)
	suspicion_bar.max_value = 100.0
	suspicion_bar.show_percentage = false
	UIKit.bar_styles(suspicion_bar, Color("c97951"))
	add_child(suspicion_bar)

	objective = UIKit.label(self, "", Vector2(10, 25), Vector2(620, 24), 16)
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective.clip_text = false
	UIKit.rect(self, Vector2(0, 334), Vector2(640, 26), Color(0.04, 0.06, 0.08, 0.9))
	status = UIKit.label(self, "", Vector2(10, 338), Vector2(620, 20), 16, UIKit.MUTED)
	prompt_bg = UIKit.rect(self, Vector2(90, 304), Vector2(460, 24), Color(0.06, 0.09, 0.12, 0.94))
	prompt = UIKit.label(self, "", Vector2(94, 305), Vector2(452, 22), 16, UIKit.GOLD_BRIGHT)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_bg.hide()
	_money_shown = GameManager.money_bs
	money.text = GameManager.format_money(_money_shown)
	GameManager.money_changed.connect(_on_money)
	GameManager.suspicion_changed.connect(_on_suspicion)
	GameManager.energy_changed.connect(_on_energy)
	suspicion_bar.value = GameManager.suspicion
	_on_energy(GameManager.energy)


func _on_energy(value: float) -> void:
	if not is_instance_valid(energy_bar):
		return
	energy_bar.value = value
	var col := Color("22c55e") if value > 50.0 else (Color("eab308") if value > 20.0 else Color("ef4444"))
	UIKit.bar_styles(energy_bar, col)
	if is_instance_valid(_energy_label):
		_energy_label.add_theme_color_override("font_color", col)


func _on_suspicion(value: float) -> void:
	suspicion_bar.value = value


func set_title(text: String) -> void:
	title.text = text
	var font := title.get_theme_default_font()
	var font_size := 16
	if font != null:
		if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > title.size.x:
			font_size = 14
	elif text.length() > 38:
		font_size = 14
	title.add_theme_font_size_override("font_size", font_size)


func set_objective(text: String) -> void:
	if text.is_empty():
		objective.text = ""
		return
	var full_text := "> " + text
	objective.text = full_text
	var font := objective.get_theme_default_font()
	var font_size := 16
	if font != null:
		var w16 := font.get_string_size(full_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		if w16 > objective.size.x:
			font_size = 14
			var w14 := font.get_string_size(full_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			if w14 > objective.size.x:
				font_size = 12
	elif full_text.length() > 95:
		font_size = 14 if full_text.length() <= 115 else 12
	objective.add_theme_font_size_override("font_size", font_size)


func set_prompt(text: String) -> void:
	prompt.text = text
	prompt_bg.visible = not text.is_empty()


func set_status(text: String) -> void:
	status.text = text


## Medidor con nombre (p. ej. "TOLERANCIA", "ESCUCHA"). Se apilan bajo la barra superior.
func set_meter(id: String, caption: String, value: float, max_value: float, color: Color) -> void:
	var meter: Dictionary = meters.get(id, {})
	if meter.is_empty():
		var y := 58 + meters.size() * 22
		var bg := UIKit.rect(self, Vector2(8, y), Vector2(222, 20), Color(0.05, 0.07, 0.1, 0.85))
		var cap := UIKit.label(self, caption, Vector2(14, y), Vector2(104, 20), 16, UIKit.INK)
		var bar := ProgressBar.new()
		bar.position = Vector2(118, y + 5)
		bar.size = Vector2(104, 10)
		UIKit.bar_styles(bar, color)
		add_child(bar)
		meter = {"bg": bg, "caption": cap, "bar": bar}
		meters[id] = meter
	meter["caption"].text = caption
	meter["bar"].max_value = max_value
	meter["bar"].value = value
	(meter["bar"].get_theme_stylebox("fill") as StyleBoxFlat).bg_color = color


func remove_meter(id: String) -> void:
	if not meters.has(id):
		return
	for node in meters[id].values():
		node.queue_free()
	meters.erase(id)


## Subtítulo de algo que Samuel escucha a distancia (no bloquea el juego).
func subtitle(speaker: String, text: String, seconds := 3.6) -> void:
	var old := get_node_or_null("Subtitle")
	if old:
		old.name = "SubtitleOld"
		old.queue_free()
	var box := Control.new()
	box.name = "Subtitle"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	UIKit.rect(box, Vector2(70, 254), Vector2(500, 44), Color(0.04, 0.05, 0.08, 0.86))
	UIKit.label(box, speaker, Vector2(80, 255), Vector2(480, 18), 16, Color("b9a6d8"))
	var body := UIKit.label(box, "«%s»" % text, Vector2(80, 273), Vector2(480, 22), 16, UIKit.INK)
	body.clip_text = true
	var tween := box.create_tween()
	tween.tween_interval(seconds)
	tween.tween_property(box, "modulate:a", 0.0, 0.4)
	tween.tween_callback(box.queue_free)


## Banner tutorial o instrucción del sistema (separado de la narrativa).
func show_tutorial(title: String, text: String, seconds := 4.8) -> void:
	var old := get_node_or_null("TutorialBanner")
	if old:
		old.name = "TutorialBannerOld"
		old.queue_free()
	var box := Control.new()
	box.name = "TutorialBanner"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	UIKit.rect(box, Vector2(90, 58), Vector2(460, 44), Color(0.05, 0.07, 0.11, 0.94))
	UIKit.rect(box, Vector2(90, 58), Vector2(4, 44), UIKit.GOLD_BRIGHT)
	UIKit.label(box, title.to_upper(), Vector2(104, 61), Vector2(436, 16), 16, UIKit.GOLD_BRIGHT)
	var body := UIKit.label(box, text, Vector2(104, 79), Vector2(436, 18), 16, UIKit.INK)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.modulate.a = 0.0
	var tween := box.create_tween()
	tween.tween_property(box, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_interval(seconds)
	tween.tween_property(box, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(box.queue_free)


## Aviso flotante que sube y se desvanece (+5 Bs., "Libreta actualizada", etc.).
func toast(text: String, color := UIKit.GOLD_BRIGHT) -> void:
	# Primer renglón libre (los avisos viejos liberan su lugar al desvanecerse).
	var slot := 0
	var taken: Array[int] = []
	for t in _toasts:
		taken.append(int((t.position.y - 60.0) / 20.0))
	while taken.has(slot):
		slot += 1
	var l := UIKit.label(self, text, Vector2(340, 60 + slot * 20), Vector2(292, 20), 16, color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.add_theme_color_override("font_outline_color", Color("10131c"))
	l.add_theme_constant_override("outline_size", 4)
	_toasts.append(l)
	var tween := l.create_tween()
	tween.tween_interval(1.6)
	tween.tween_property(l, "modulate:a", 0.0, 0.5)
	tween.tween_callback(func():
		_toasts.erase(l)
		l.queue_free())


func _on_money(value: float) -> void:
	var delta := value - _money_shown
	_money_shown = value
	money.text = GameManager.format_money(value)
	if not is_zero_approx(delta):
		var delta_str := ("+" if delta > 0.0 else "") + GameManager.format_money(delta)
		toast(delta_str, UIKit.GOLD_BRIGHT if delta > 0.0 else UIKit.RED)
		var tween := _coin.create_tween()
		tween.tween_property(_coin, "position:y", 0.0, 0.08)
		tween.tween_property(_coin, "position:y", 4.0, 0.12)
