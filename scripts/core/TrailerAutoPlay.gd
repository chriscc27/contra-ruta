class_name TrailerAutoPlay
extends Node2D
## Trailer Cinemático Oficial de Contra-Ruta (Game Jam 2026).
## Ejecuta los 5 actos con gameplay animado en tiempo real, utilizando
## los sprites, escenarios, props, partículas y SFX auténticos del juego.

signal finished

var main: Node
var audio: Node

var _stage: Node2D
var _ui_layer: CanvasLayer
var _dialogue_box: Panel
var _dialogue_speaker: Label
var _dialogue_text: Label
var _dialogue_portrait: TextureRect
var _flash_rect: ColorRect
var _cinema_top: ColorRect
var _cinema_bot: ColorRect
var _title_card: Label
var _subtitle_card: Label
var _hud_energy: ProgressBar
var _hud_energy_lbl: Label

var _running := true
var _active_tweens: Array[Tween] = []

const FONT_PIXEL := "res://assets/fonts/pixelify_sans/pixelify_sans.ttf"
const FONT_M5X7 := "res://assets/fonts/m5x7/m5x7.ttf"


func _ready() -> void:
	_setup_framework()
	_run_trailer()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			_exit_to_menu()


func _setup_framework() -> void:
	_stage = Node2D.new()
	_stage.name = "TrailerStage"
	add_child(_stage)

	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 120
	add_child(_ui_layer)

	# Flash blanco para impactos y fotos
	_flash_rect = ColorRect.new()
	_flash_rect.size = Vector2(640, 360)
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_flash_rect)

	# Bandas cinematográficas
	_cinema_top = ColorRect.new()
	_cinema_top.size = Vector2(640, 22)
	_cinema_top.color = Color.BLACK
	_ui_layer.add_child(_cinema_top)

	_cinema_bot = ColorRect.new()
	_cinema_bot.position = Vector2(0, 338)
	_cinema_bot.size = Vector2(640, 22)
	_cinema_bot.color = Color.BLACK
	_ui_layer.add_child(_cinema_bot)

	# Cartela de título central
	_title_card = Label.new()
	_title_card.position = Vector2(20, 110)
	_title_card.size = Vector2(600, 70)
	_title_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_card.add_theme_font_size_override("font_size", 26)
	_title_card.add_theme_color_override("font_color", Color("ffd685"))
	_title_card.add_theme_color_override("font_shadow_color", Color.BLACK)
	_title_card.add_theme_constant_override("shadow_offset_x", 2)
	_title_card.add_theme_constant_override("shadow_offset_y", 2)
	_title_card.visible = false
	_ui_layer.add_child(_title_card)

	_subtitle_card = Label.new()
	_subtitle_card.position = Vector2(20, 185)
	_subtitle_card.size = Vector2(600, 32)
	_subtitle_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_card.add_theme_font_size_override("font_size", 16)
	_subtitle_card.add_theme_color_override("font_color", Color("f6ecd5"))
	_subtitle_card.visible = false
	_ui_layer.add_child(_subtitle_card)

	# Cuadro de diálogo cinematográfico
	_dialogue_box = Panel.new()
	_dialogue_box.position = Vector2(30, 276)
	_dialogue_box.size = Vector2(580, 56)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.05, 0.08, 0.92)
	style.border_color = Color("c7a368")
	style.set_border_width_all(2)
	_dialogue_box.add_theme_stylebox_override("panel", style)
	_dialogue_box.visible = false
	_ui_layer.add_child(_dialogue_box)

	_dialogue_portrait = TextureRect.new()
	_dialogue_portrait.position = Vector2(8, 6)
	_dialogue_portrait.size = Vector2(44, 44)
	_dialogue_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dialogue_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dialogue_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dialogue_box.add_child(_dialogue_portrait)

	_dialogue_speaker = Label.new()
	_dialogue_speaker.position = Vector2(60, 6)
	_dialogue_speaker.size = Vector2(500, 18)
	_dialogue_speaker.add_theme_font_size_override("font_size", 14)
	_dialogue_speaker.add_theme_color_override("font_color", Color("dfba78"))
	_dialogue_box.add_child(_dialogue_speaker)

	_dialogue_text = Label.new()
	_dialogue_text.position = Vector2(60, 26)
	_dialogue_text.size = Vector2(500, 24)
	_dialogue_text.add_theme_font_size_override("font_size", 15)
	_dialogue_text.add_theme_color_override("font_color", Color("ffffff"))
	_dialogue_box.add_child(_dialogue_text)

	# Barra de energía de HUD simulada
	_hud_energy = ProgressBar.new()
	_hud_energy.position = Vector2(490, 30)
	_hud_energy.size = Vector2(120, 16)
	_hud_energy.value = 100
	_hud_energy.show_percentage = false
	var bg_bar := StyleBoxFlat.new()
	bg_bar.bg_color = Color(0.12, 0.12, 0.15, 0.8)
	var fill_bar := StyleBoxFlat.new()
	fill_bar.bg_color = Color(0.2, 0.85, 0.45, 1.0)
	_hud_energy.add_theme_stylebox_override("background", bg_bar)
	_hud_energy.add_theme_stylebox_override("fill", fill_bar)
	_hud_energy.visible = false
	_ui_layer.add_child(_hud_energy)

	_hud_energy_lbl = Label.new()
	_hud_energy_lbl.text = "ENERGÍA [SHIFT]"
	_hud_energy_lbl.position = Vector2(490, 14)
	_hud_energy_lbl.size = Vector2(120, 14)
	_hud_energy_lbl.add_theme_font_size_override("font_size", 12)
	_hud_energy_lbl.add_theme_color_override("font_color", Color("8eedb3"))
	_hud_energy_lbl.visible = false
	_ui_layer.add_child(_hud_energy_lbl)

	# Salir
	var hint := Label.new()
	hint.text = "[ESC: SALIR]"
	hint.position = Vector2(550, 4)
	hint.size = Vector2(80, 16)
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.4))
	_ui_layer.add_child(hint)


func _run_trailer() -> void:
	await _act1_la_herida()
	if not _running: return
	await _act2_la_conspiracion()
	if not _running: return
	await _act3_el_golpe_nocturno()
	if not _running: return
	await _act4_climax_fuga()
	if not _running: return
	await _act5_cierre_emotivo()
	if not _running: return
	_exit_to_menu()


func _clear_stage() -> void:
	for tw in _active_tweens:
		if is_instance_valid(tw):
			tw.kill()
	_active_tweens.clear()
	for child in _stage.get_children():
		child.queue_free()
	_dialogue_box.visible = false
	_title_card.visible = false
	_subtitle_card.visible = false
	_hud_energy.visible = false
	_hud_energy_lbl.visible = false


func _show_dialogue(speaker: String, text: String, portrait_path: String = "") -> void:
	_dialogue_box.visible = true
	_dialogue_speaker.text = speaker
	_dialogue_text.text = text
	if portrait_path != "" and ResourceLoader.exists(portrait_path):
		_dialogue_portrait.texture = load(portrait_path)
		_dialogue_portrait.visible = true
	else:
		_dialogue_portrait.visible = false
	_dialogue_box.modulate.a = 0.0
	var tw = create_tween()
	_active_tweens.append(tw)
	tw.tween_property(_dialogue_box, "modulate:a", 1.0, 0.25)


func _show_title(title: String, subtitle: String = "") -> void:
	_title_card.text = title
	_title_card.visible = true
	_title_card.modulate.a = 0.0
	var tw = create_tween()
	_active_tweens.append(tw)
	tw.tween_property(_title_card, "modulate:a", 1.0, 0.4)
	if subtitle != "":
		_subtitle_card.text = subtitle
		_subtitle_card.visible = true
		_subtitle_card.modulate.a = 0.0
		var tw2 = create_tween()
		_active_tweens.append(tw2)
		tw2.tween_property(_subtitle_card, "modulate:a", 1.0, 0.4)
	else:
		_subtitle_card.visible = false


func _hide_titles() -> void:
	_title_card.visible = false
	_subtitle_card.visible = false


func _flash_screen(color: Color = Color.WHITE, duration: float = 0.35) -> void:
	_flash_rect.color = color
	var tw = create_tween()
	_active_tweens.append(tw)
	tw.tween_property(_flash_rect, "color:a", 0.0, duration)


# ==============================================================================
# ACTO 1: LA HERIDA (0:00 - 0:18)
# ==============================================================================
func _act1_la_herida() -> void:
	_clear_stage()

	# 0:00 - 0:05 | Pantalla negra con texto sobrio
	var black := ColorRect.new()
	black.size = Vector2(640, 360)
	black.color = Color.BLACK
	_stage.add_child(black)

	if is_instance_valid(audio): audio.play("night_breeze")
	_show_title("Hay deudas que no se pagan con dinero...", "")
	await get_tree().create_timer(4.5).timeout
	if not _running: return
	_hide_titles()

	# 0:05 - 0:12 | Cuarto de Samuel: Torrico y tetera hirviendo
	_clear_stage()
	var bg_room := Sprite2D.new()
	bg_room.texture = load("res://assets/sprites/cutscenes/cuarto_samuel_ortografico.png")
	bg_room.centered = false
	_stage.add_child(bg_room)

	# Partículas de vapor de tetera
	var steam := CPUParticles2D.new()
	steam.position = Vector2(178, 112)
	steam.emitting = true
	steam.amount = 18
	steam.lifetime = 1.6
	steam.direction = Vector2(0.2, -1.0)
	steam.spread = 15.0
	steam.gravity = Vector2(10, -20)
	steam.initial_velocity_min = 25.0
	steam.initial_velocity_max = 45.0
	steam.scale_amount_min = 2.0
	steam.scale_amount_max = 5.0
	steam.color = Color(1, 1, 1, 0.4)
	_stage.add_child(steam)

	# Don Torrico sentado
	var torrico := Sprite2D.new()
	torrico.texture = load("res://assets/sprites/characters/torrico_32x48.png")
	torrico.region_enabled = true
	torrico.region_rect = Rect2(0, 0, 32, 48)
	torrico.scale = Vector2(2.4, 2.4)
	torrico.position = Vector2(300, 200)
	_stage.add_child(torrico)

	# Samuel de pie
	var samuel := Sprite2D.new()
	samuel.texture = load("res://assets/sprites/characters/samuel_villca_32x48.png")
	samuel.region_enabled = true
	samuel.region_rect = Rect2(0, 0, 32, 48)
	samuel.scale = Vector2(2.4, 2.4)
	samuel.position = Vector2(370, 185)
	_stage.add_child(samuel)

	# Orden de embargo en la mesa
	var embargo := Sprite2D.new()
	embargo.texture = load("res://assets/sprites/props/sobre_embargo.png")
	embargo.scale = Vector2(1.8, 1.8)
	embargo.position = Vector2(326, 150)
	_stage.add_child(embargo)

	if is_instance_valid(audio): audio.play("wood_tap")
	_show_dialogue("DON TORRICO", "Treinta años manejando la 131... y este domingo nos quitan todo, muchacho.")
	await get_tree().create_timer(6.5).timeout
	if not _running: return

	# 0:12 - 0:18 | Primer plano aviso de remate y Samuel poniéndose la chamarra
	_dialogue_box.visible = false
	var doc_panel := Panel.new()
	doc_panel.position = Vector2(170, 50)
	doc_panel.size = Vector2(300, 200)
	var doc_st := StyleBoxFlat.new()
	doc_st.bg_color = Color("ebe4d2")
	doc_st.border_color = Color("b82828")
	doc_st.set_border_width_all(3)
	doc_panel.add_theme_stylebox_override("panel", doc_st)
	_stage.add_child(doc_panel)

	var doc_title := Label.new()
	doc_title.text = "AVISO DE EMBARGO Y REMATE JUDICIAL"
	doc_title.position = Vector2(10, 20)
	doc_title.size = Vector2(280, 30)
	doc_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	doc_title.add_theme_font_size_override("font_size", 15)
	doc_title.add_theme_color_override("font_color", Color("9e1b1b"))
	doc_panel.add_child(doc_title)

	var doc_date := Label.new()
	doc_date.text = "PLAZO PERENTORIO:\nDOMINGO 07:00 AM"
	doc_date.position = Vector2(10, 80)
	doc_date.size = Vector2(280, 50)
	doc_date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	doc_date.add_theme_font_size_override("font_size", 22)
	doc_date.add_theme_color_override("font_color", Color("b81414"))
	doc_panel.add_child(doc_date)

	if is_instance_valid(audio): audio.play("blip")
	await get_tree().create_timer(2.5).timeout
	if not _running: return

	# Samuel poniéndose la chamarra mirando la ciudad
	doc_panel.queue_free()
	var pov := Sprite2D.new()
	pov.texture = load("res://assets/sprites/cutscenes/cuarto_samuel_pov.png")
	pov.centered = false
	_stage.add_child(pov)

	if is_instance_valid(audio): audio.play("tea_sip")
	_show_dialogue("SAMUEL", "La ley no los va a salvar, padrino. Pero nosotros sí.")
	await get_tree().create_timer(4.5).timeout


# ==============================================================================
# ACTO 2: LA CONSPIRACIÓN (0:18 - 0:45)
# ==============================================================================
func _act2_la_conspiracion() -> void:
	_clear_stage()

	# 0:18 - 0:25 | Cartela AL OTRO LADO DE LA LEY
	var black := ColorRect.new()
	black.size = Vector2(640, 360)
	black.color = Color(0.04, 0.05, 0.08, 1.0)
	_stage.add_child(black)

	if is_instance_valid(audio): audio.play("clang")
	_flash_screen(Color(1, 0.85, 0.5, 0.6), 0.5)
	_show_title("AL OTRO LADO DE LA LEY", "TEMA OFICIAL DE LA JAM")
	await get_tree().create_timer(3.5).timeout
	if not _running: return
	_hide_titles()

	# 0:25 - 0:32 | Ráfaga de cortes rítmicos: El Prado, la Cebra y el Tráfico
	_clear_stage()
	var prado_bg := ColorRect.new()
	prado_bg.size = Vector2(640, 360)
	prado_bg.color = Color(0.24, 0.25, 0.28, 1.0)
	_stage.add_child(prado_bg)

	# Fachadas del Prado
	var cine := Sprite2D.new()
	cine.texture = load("res://assets/sprites/props/city/cine_monje.png")
	cine.position = Vector2(400, 160 - (cine.texture.get_height() if cine.texture else 0))
	cine.centered = false
	_stage.add_child(cine)

	var brosso := Sprite2D.new()
	brosso.texture = load("res://assets/sprites/props/city/heladeria_brosso.png")
	brosso.position = Vector2(220, 160 - (brosso.texture.get_height() if brosso.texture else 0))
	brosso.centered = false
	_stage.add_child(brosso)

	# Acera y calzada
	var acera := ColorRect.new()
	acera.position = Vector2(0, 160)
	acera.size = Vector2(640, 50)
	acera.color = Color("d2cebe")
	_stage.add_child(acera)

	# Paso de Cebra
	for y in range(215, 345, 18):
		var stripe := ColorRect.new()
		stripe.position = Vector2(250, y)
		stripe.size = Vector2(80, 10)
		stripe.color = Color.WHITE
		_stage.add_child(stripe)

	# La Cebra Vial con cartel PARE
	var cebra := Sprite2D.new()
	cebra.texture = load("res://assets/sprites/characters/cebra_vial_32x48.png")
	cebra.region_enabled = true
	cebra.region_rect = Rect2(0, 0, 32, 48)
	cebra.scale = Vector2(1.8, 1.8)
	cebra.position = Vector2(290, 270)
	_stage.add_child(cebra)

	# Minibús 131 detenido
	var mini := Sprite2D.new()
	mini.texture = load("res://assets/sprites/vehicles/minibus_1.png")
	mini.position = Vector2(100, 250)
	_stage.add_child(mini)

	if is_instance_valid(audio): audio.play("engine")
	_show_dialogue("CEBRA VIAL", "¡PARE! 6 carriles detenidos. La Paz no se detiene ante nadie, salvo ante la Cebra.")
	await get_tree().create_timer(4.0).timeout
	if not _running: return

	# 0:32 - 0:40 | La Trampa en la Cafetería: Café sobre Méndez y Foto de Llave
	_clear_stage()
	var cafe_bg := Sprite2D.new()
	cafe_bg.texture = load("res://assets/sprites/environments/tienda_julia_interior.png")
	cafe_bg.centered = false
	_stage.add_child(cafe_bg)

	# Samuel con mandil sirviendo
	var sam_cafe := Sprite2D.new()
	sam_cafe.texture = load("res://assets/sprites/characters/samuel_villca_32x48.png")
	sam_cafe.region_enabled = true
	sam_cafe.region_rect = Rect2(0, 3 * 48, 32, 48)
	sam_cafe.scale = Vector2(2.0, 2.0)
	sam_cafe.position = Vector2(220, 210)
	_stage.add_child(sam_cafe)

	# Méndez en el mostrador
	var mendez := Sprite2D.new()
	mendez.texture = load("res://assets/sprites/characters/contador_sin_saco_32x48.png")
	mendez.region_enabled = true
	mendez.region_rect = Rect2(0, 0, 32, 48)
	mendez.scale = Vector2(2.0, 2.0)
	mendez.position = Vector2(340, 205)
	_stage.add_child(mendez)

	# Saco con llavero en el mostrador
	var saco := Sprite2D.new()
	saco.texture = load("res://assets/sprites/items/saco_mostrador.png")
	saco.scale = Vector2(2.2, 2.2)
	saco.position = Vector2(285, 200)
	_stage.add_child(saco)

	if is_instance_valid(audio): audio.play("coffee_pour")
	_show_dialogue("LIC. MÉNDEZ", "¡Cuidado, muchacho! ¡Se te rebasó el café! Me manchaste la manga... Cuídenme el saco.")
	await get_tree().create_timer(3.8).timeout
	if not _running: return

	# Minijuego de Fotografía con Cámara Flash
	_clear_stage()
	var plant := Sprite2D.new()
	plant.texture = load("res://assets/sprites/items/plantilla_milimetrada.png")
	plant.scale = Vector2(10.0, 10.0)
	plant.position = Vector2(320, 180)
	_stage.add_child(plant)

	var key_spr := Sprite2D.new()
	key_spr.texture = load("res://assets/sprites/items/llave_maestra.png")
	key_spr.scale = Vector2(12.0, 12.0)
	key_spr.position = Vector2(320, 180)
	_stage.add_child(key_spr)

	if is_instance_valid(audio): audio.play("camera_shutter")
	_flash_screen(Color.WHITE, 0.45)
	_show_dialogue("CÁMARA FOTOGRÁFICA", "¡CLIC-KLINK! Foto técnica 1:1 guardada. Cotas de 42.5 mm registradas.")
	await get_tree().create_timer(3.5).timeout
	if not _running: return

	# 0:40 - 0:45 | Calle Linares bajo las sombrillas de noche y El Choco
	_clear_stage()
	var linares_sky := ColorRect.new()
	linares_sky.size = Vector2(640, 360)
	linares_sky.color = Color(0.08, 0.1, 0.16, 1.0)
	_stage.add_child(linares_sky)

	var canopy := Sprite2D.new()
	canopy.texture = load("res://assets/sprites/props/linares/aguayo_canopy.png")
	canopy.position = Vector2(100, 30)
	_stage.add_child(canopy)

	var casona := Sprite2D.new()
	casona.texture = load("res://assets/sprites/props/linares/casona_balcon_tallado.png")
	casona.position = Vector2(80, 70)
	_stage.add_child(casona)

	# Chispas del torno de El Choco
	var sparks := CPUParticles2D.new()
	sparks.position = Vector2(320, 180)
	sparks.emitting = true
	sparks.amount = 50
	sparks.lifetime = 1.0
	sparks.direction = Vector2(-0.8, -1.0)
	sparks.spread = 55.0
	sparks.gravity = Vector2(0, 300)
	sparks.initial_velocity_min = 140.0
	sparks.initial_velocity_max = 280.0
	sparks.color = Color(1.0, 0.85, 0.3, 1.0)
	_stage.add_child(sparks)

	if is_instance_valid(audio):
		audio.play("knock")
		audio.play("metal_door")
		audio.play("spark")
	_show_dialogue("EL CHOCO", "Aquí está la Llave Maestra. Mañana entras a Pura Pura... o no sales.")
	await get_tree().create_timer(4.5).timeout


# ==============================================================================
# ACTO 3: EL GOLPE NOCTURNO (0:45 - 1:10)
# ==============================================================================
func _act3_el_golpe_nocturno() -> void:
	_clear_stage()

	# 0:45 - 0:52 | Galpón de Pura Pura en la niebla y reflectores
	var purapura_night := ColorRect.new()
	purapura_night.size = Vector2(640, 360)
	purapura_night.color = Color(0.06, 0.08, 0.12, 1.0)
	_stage.add_child(purapura_night)

	# Rieles oxidados
	for ry in [220, 250, 290]:
		var rail := ColorRect.new()
		rail.position = Vector2(0, ry)
		rail.size = Vector2(640, 3)
		rail.color = Color("5e5650")
		_stage.add_child(rail)

	# Cono de luz de reflector barriendo
	var light_cone := Polygon2D.new()
	light_cone.polygon = PackedVector2Array([Vector2(550, 30), Vector2(200, 360), Vector2(480, 360)])
	light_cone.color = Color(0.85, 0.95, 1.0, 0.25)
	_stage.add_child(light_cone)

	var tw_l = create_tween().set_loops(3)
	_active_tweens.append(tw_l)
	tw_l.tween_property(light_cone, "position:x", -150.0, 2.0).set_trans(Tween.TRANS_SINE)
	tw_l.tween_property(light_cone, "position:x", 0.0, 2.0).set_trans(Tween.TRANS_SINE)

	# Samuel en sigilo agazapado
	var sam_sneak := Sprite2D.new()
	sam_sneak.texture = load("res://assets/sprites/characters/samuel_noche_32x48.png")
	if sam_sneak.texture == null:
		sam_sneak.texture = load("res://assets/sprites/characters/samuel_villca_32x48.png")
	sam_sneak.region_enabled = true
	sam_sneak.region_rect = Rect2(0, 3 * 48, 32, 48)
	sam_sneak.scale = Vector2(2.0, 2.0)
	sam_sneak.position = Vector2(140, 240)
	_stage.add_child(sam_sneak)

	if is_instance_valid(audio): audio.play("heartbeat")
	_show_title("SÁBADO · 03:00 AM", "EL GOLPE EN PURA PURA")
	await get_tree().create_timer(4.5).timeout
	if not _running: return
	_hide_titles()

	# 0:52 - 0:58 | Demostración de mecánicas: Fusibles, carne al perro y señuelo
	_clear_stage()
	var wall := ColorRect.new()
	wall.size = Vector2(640, 360)
	wall.color = Color(0.14, 0.12, 0.12, 1.0)
	_stage.add_child(wall)

	# Caja de fusibles y alicate
	var fuse := Sprite2D.new()
	fuse.texture = load("res://assets/sprites/props/purapura/caja_fusibles.png")
	fuse.scale = Vector2(3.0, 3.0)
	fuse.position = Vector2(220, 180)
	_stage.add_child(fuse)

	var alicate := Sprite2D.new()
	alicate.texture = load("res://assets/sprites/items/alicate.png")
	alicate.scale = Vector2(3.5, 3.5)
	alicate.position = Vector2(250, 170)
	_stage.add_child(alicate)

	# Chispazo eléctrico violento
	var arc_sparks := CPUParticles2D.new()
	arc_sparks.position = Vector2(240, 175)
	arc_sparks.emitting = true
	arc_sparks.amount = 45
	arc_sparks.lifetime = 0.5
	arc_sparks.explosiveness = 0.9
	arc_sparks.spread = 180.0
	arc_sparks.gravity = Vector2(0, 180)
	arc_sparks.initial_velocity_min = 120.0
	arc_sparks.initial_velocity_max = 240.0
	arc_sparks.color = Color(0.4, 0.8, 1.0, 1.0)
	_stage.add_child(arc_sparks)

	if is_instance_valid(audio):
		audio.play("cut")
		audio.play("spark")
	_flash_screen(Color(0.6, 0.85, 1.0, 0.8), 0.3)
	_show_dialogue("SABOTAJE", "¡Corte de fusibles principal! Reflectores neutralizados.")
	await get_tree().create_timer(3.0).timeout
	if not _running: return

	# Perro comiendo carne
	_clear_stage()
	var dark_alley := ColorRect.new()
	dark_alley.size = Vector2(640, 360)
	dark_alley.color = Color(0.08, 0.08, 0.1, 1.0)
	_stage.add_child(dark_alley)

	var dog := Sprite2D.new()
	dog.texture = load("res://assets/sprites/characters/perro_guardian_32x32.png")
	if dog.texture == null: dog.texture = load("res://assets/sprites/characters/perro_32x32.png")
	dog.region_enabled = true
	dog.region_rect = Rect2(0, 0, 32, 32)
	dog.scale = Vector2(2.5, 2.5)
	dog.position = Vector2(280, 220)
	_stage.add_child(dog)

	var meat := Sprite2D.new()
	meat.texture = load("res://assets/sprites/items/carne.png")
	meat.scale = Vector2(2.5, 2.5)
	meat.position = Vector2(320, 240)
	_stage.add_child(meat)

	if is_instance_valid(audio):
		audio.play("throw")
		audio.play("chew")
	_show_dialogue("DISTRACTOR", "Señuelo de carne lanzado con [Q]. El perro guardián queda ocupado.")
	await get_tree().create_timer(3.0).timeout
	if not _running: return

	# 0:58 - 1:04 | Alerta Roja, Sprint con Shift y Termo con [T]
	_hud_energy.visible = true
	_hud_energy_lbl.visible = true
	_hud_energy.value = 85

	# Emote de alerta ! sobre guardia
	var alert_lbl := Label.new()
	alert_lbl.text = "!"
	alert_lbl.position = Vector2(420, 130)
	alert_lbl.add_theme_font_size_override("font_size", 36)
	alert_lbl.add_theme_color_override("font_color", Color("ff2222"))
	_stage.add_child(alert_lbl)

	# Samuel corriendo y bebiendo termo
	var tw_bar = create_tween()
	_active_tweens.append(tw_bar)
	tw_bar.tween_property(_hud_energy, "value", 20.0, 1.8) # baja corriendo
	tw_bar.tween_callback(func():
		if is_instance_valid(audio): audio.play("tea_sip")
		_show_dialogue("TERMO [T]", "Sorbo de café Geisha caliente: ¡barra de energía recargada al 100%!"))
	tw_bar.tween_property(_hud_energy, "value", 100.0, 0.4) # sube de golpe con termo

	if is_instance_valid(audio): audio.play("alarm_bell")
	_show_dialogue("¡ALERTA!", "Cono de luz detectado. ¡Sprint con [Shift] y recarga con termo [T]!")
	await get_tree().create_timer(4.5).timeout
	if not _running: return

	# 1:04 - 1:10 | Bóveda de Valdivia, dial giratorio y Carpeta Roja
	_hud_energy.visible = false
	_hud_energy_lbl.visible = false
	_clear_stage()

	var office := ColorRect.new()
	office.size = Vector2(640, 360)
	office.color = Color(0.09, 0.08, 0.12, 1.0)
	_stage.add_child(office)

	# Caja fuerte y dial
	var safe := Sprite2D.new()
	safe.texture = load("res://assets/sprites/props/purapura/caja_fuerte_chica.png")
	safe.scale = Vector2(4.0, 4.0)
	safe.position = Vector2(320, 180)
	_stage.add_child(safe)

	if is_instance_valid(audio):
		audio.play("dial_click")
		await get_tree().create_timer(0.3).timeout
		audio.play("dial_click")
		await get_tree().create_timer(0.3).timeout
		audio.play("dial_thunk")
		audio.play("vault_open")

	# Carpeta Roja revelada
	var folder := Sprite2D.new()
	folder.texture = load("res://assets/sprites/items/carpeta_roja.png")
	folder.scale = Vector2(3.5, 3.5)
	folder.position = Vector2(320, 180)
	_stage.add_child(folder)

	if is_instance_valid(audio): audio.play("flashlight")
	_show_dialogue("LA BÓVEDA", "¡CLACK! Caja fuerte abierta: La Carpeta Roja y las escrituras del sindicato recuperadas.")
	await get_tree().create_timer(4.5).timeout


# ==============================================================================
# ACTO 4: EL CLÍMAX Y LA FUGA (1:10 - 1:25)
# ==============================================================================
func _act4_climax_fuga() -> void:
	_clear_stage()

	# 1:10 - 1:15 | Salto desde pasarela hacia el techo del minibús
	var hangar := ColorRect.new()
	hangar.size = Vector2(640, 360)
	hangar.color = Color(0.12, 0.06, 0.06, 1.0)
	_stage.add_child(hangar)

	# Sirenas de alarma rojas
	var alarm_light := ColorRect.new()
	alarm_light.size = Vector2(640, 360)
	alarm_light.color = Color(0.9, 0.1, 0.1, 0.35)
	_stage.add_child(alarm_light)

	var tw_a = create_tween().set_loops(6)
	_active_tweens.append(tw_a)
	tw_a.tween_property(alarm_light, "color:a", 0.0, 0.25)
	tw_a.tween_property(alarm_light, "color:a", 0.45, 0.25)

	# Pasarela superior
	var catwalk := ColorRect.new()
	catwalk.position = Vector2(0, 90)
	catwalk.size = Vector2(380, 16)
	catwalk.color = Color("4b5058")
	_stage.add_child(catwalk)

	# Samuel saltando
	var sam_jump := Sprite2D.new()
	sam_jump.texture = load("res://assets/sprites/characters/samuel_villca_32x48.png")
	sam_jump.region_enabled = true
	sam_jump.region_rect = Rect2(32, 3 * 48, 32, 48)
	sam_jump.scale = Vector2(2.2, 2.2)
	sam_jump.position = Vector2(360, 110)
	_stage.add_child(sam_jump)

	# Minibús 131 abajo esperando
	var mini_wait := Sprite2D.new()
	mini_wait.texture = load("res://assets/sprites/vehicles/minibus_1.png")
	mini_wait.scale = Vector2(1.5, 1.5)
	mini_wait.position = Vector2(360, 240)
	_stage.add_child(mini_wait)

	if is_instance_valid(audio):
		audio.play("siren")
		audio.play("engine")
	_show_dialogue("DON TORRICO", "¡Agárrate bien, hijo!")
	await get_tree().create_timer(4.5).timeout
	if not _running: return

	# 1:15 - 1:22 | Gameplay de Fuga en Minibús a Contra-Ruta
	_clear_stage()
	var cielo_fuga := Sprite2D.new()
	cielo_fuga.texture = load("res://assets/sprites/environments/fuga/fuga_cielo.png")
	cielo_fuga.centered = false
	_stage.add_child(cielo_fuga)

	var ladera_fuga := Sprite2D.new()
	ladera_fuga.texture = load("res://assets/sprites/environments/fuga/fuga_ladera.png")
	ladera_fuga.position = Vector2(0, 70)
	ladera_fuga.centered = false
	_stage.add_child(ladera_fuga)

	var calle_fuga := Sprite2D.new()
	calle_fuga.texture = load("res://assets/sprites/environments/fuga/fuga_calle.png")
	calle_fuga.position = Vector2(0, 180)
	calle_fuga.centered = false
	_stage.add_child(calle_fuga)

	# Minibús 131 en reversa derrapando
	var mini_drift := Sprite2D.new()
	mini_drift.texture = load("res://assets/sprites/vehicles/minibus_1.png")
	mini_drift.position = Vector2(220, 230)
	_stage.add_child(mini_drift)

	# Humo de llantas quemadas
	var smoke := CPUParticles2D.new()
	smoke.position = Vector2(210, 255)
	smoke.emitting = true
	smoke.amount = 30
	smoke.lifetime = 0.8
	smoke.direction = Vector2(-1.0, -0.3)
	smoke.spread = 30.0
	smoke.gravity = Vector2(-20, -30)
	smoke.initial_velocity_min = 60.0
	smoke.initial_velocity_max = 140.0
	smoke.color = Color(0.9, 0.9, 0.95, 0.7)
	_stage.add_child(smoke)

	# Camioneta enemiga de persecución
	var enemy := Sprite2D.new()
	enemy.texture = load("res://assets/sprites/vehicles/minibus_2.png")
	enemy.position = Vector2(440, 240)
	_stage.add_child(enemy)

	# Sacudida de pantalla por el derrape
	var tw_drift = create_tween().set_loops(8)
	_active_tweens.append(tw_drift)
	tw_drift.tween_property(_stage, "position:y", 3.0, 0.08)
	tw_drift.tween_property(_stage, "position:y", -3.0, 0.08)

	if is_instance_valid(audio):
		audio.play("tire_screech")
		audio.play("crash")
	_show_dialogue("¡CONTRA-RUTA!", "¡Minibús 131 en reversa esquivando escoltas y doblando esquinas cerradas!")
	await get_tree().create_timer(5.5).timeout
	if not _running: return

	# 1:22 - 1:25 | Corte al negro con texto de impacto
	_clear_stage()
	var final_black := ColorRect.new()
	final_black.size = Vector2(640, 360)
	final_black.color = Color.BLACK
	_stage.add_child(final_black)

	_show_title("7 DÍAS. UN BARRIO. UN SOLO GOLPE.", "")
	await get_tree().create_timer(3.2).timeout


# ==============================================================================
# CIERRE Y EPÍLOGO (1:25 - 1:35)
# ==============================================================================
func _act5_cierre_emotivo() -> void:
	_clear_stage()

	# 1:25 - 1:30 | Logotipo Principal
	var logo_bg := ColorRect.new()
	logo_bg.size = Vector2(640, 360)
	logo_bg.color = Color(0.04, 0.06, 0.1, 1.0)
	_stage.add_child(logo_bg)

	var title_big := Label.new()
	title_big.text = "CONTRA-RUTA"
	title_big.position = Vector2(20, 100)
	title_big.size = Vector2(600, 60)
	title_big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_big.add_theme_font_size_override("font_size", 42)
	title_big.add_theme_color_override("font_color", Color("ffd685"))
	title_big.add_theme_color_override("font_shadow_color", Color(0.1, 0.4, 0.9, 0.9))
	title_big.add_theme_constant_override("shadow_offset_x", 3)
	title_big.add_theme_constant_override("shadow_offset_y", 3)
	_stage.add_child(title_big)

	var sub_info := Label.new()
	sub_info.text = "Un Heist Criollo en las Calles de La Paz\nGodot Engine 4 · Game Jam 2026"
	sub_info.position = Vector2(20, 180)
	sub_info.size = Vector2(600, 50)
	sub_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_info.add_theme_font_size_override("font_size", 18)
	sub_info.add_theme_color_override("font_color", Color("f6ecd5"))
	_stage.add_child(sub_info)

	if is_instance_valid(audio): audio.play("success")
	await get_tree().create_timer(5.0).timeout
	if not _running: return

	# 1:30 - 1:35 | Escena post-crédito: Amanecer en la pisadera mirando el Illimani
	_clear_stage()
	var pisadera := Sprite2D.new()
	pisadera.texture = load("res://assets/sprites/cutscenes/final_b_pisadera.png")
	pisadera.centered = false
	_stage.add_child(pisadera)

	# Luz dorada del alba
	var sunrise := ColorRect.new()
	sunrise.size = Vector2(640, 360)
	sunrise.color = Color(1.0, 0.75, 0.4, 0.25)
	_stage.add_child(sunrise)

	if is_instance_valid(audio): audio.play("night_breeze")
	_show_dialogue("SAMUEL", "¡Contra-ruta, contra-ruta... directo a San Pedro!")
	await get_tree().create_timer(5.5).timeout


func _exit_to_menu() -> void:
	if not _running:
		return
	_running = false
	for tw in _active_tweens:
		if is_instance_valid(tw):
			tw.kill()
	_active_tweens.clear()
	if is_instance_valid(_ui_layer):
		_ui_layer.queue_free()
	queue_free()
	finished.emit()
	if is_instance_valid(main) and main.has_method("_show_title"):
		main._show_title()
