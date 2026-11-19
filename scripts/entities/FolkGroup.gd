class_name FolkGroup
extends StaticBody2D
## Grupo Folklórico Andino "Los Masis" en Calle Linares (Contra-Ruta).
##
## Compuesto por 5 músicos tradicionales con ponchos andinos tarabuqueños:
## 1. Zampoñista (siku/zampoña de doble fila de cañas)
## 2. Quenista (quena andina)
## 3. Charanguista (charango de naranjillo y coro)
## 4. Guitarrista (guitarra criolla acústica y primera voz)
## 5. Bombisto (bombo legüero con mazo)
##
## Características:
## - Cuerpo físico sólido con colisiones para los músicos y el estuche (no se pueden atravesar).
## - Sombras de contacto detalladas en los pies y bajo el estuche de charango.
## - Foco cálido de escenario callejero nocturno (PointLight2D).
## - Animación detallada de ejecución musical y compás de cueca/huayño.
## - Notas musicales flotantes (♪, ♫) que ascienden hacia las luces de las sombrillas.
## - Canto periódico con coplas folklóricas tradicionales en bocadillos.
## - Reacción de peatones que se detienen a aplaudir.

const MUSICIANS_INFO: Array[Dictionary] = [
	{ "id": "zampona", "offset_x": -36.0, "tex": "res://assets/sprites/characters/musico_zampona_32x48.png", "title": "Zampoñista" },
	{ "id": "quena",   "offset_x": -18.0, "tex": "res://assets/sprites/characters/musico_quena_32x48.png",   "title": "Quenista" },
	{ "id": "charango","offset_x":   0.0, "tex": "res://assets/sprites/characters/musico_charango_32x48.png","title": "Charanguista (Director)" },
	{ "id": "guitarra","offset_x":  18.0, "tex": "res://assets/sprites/characters/musico_guitarra_32x48.png","title": "Guitarrista (Voz)" },
	{ "id": "bombo",   "offset_x":  36.0, "tex": "res://assets/sprites/characters/musico_bombo_32x48.png",   "title": "Bombisto" }
]

const COPAL_SONGS: Array[String] = [
	"(Cantando) Y llorando se fue... la que un día me hizo llorar...",
	"(Cantando) ¡Viva mi patria Bolivia, una gran nación!",
	"(Cantando) Cholita de ojos negros, no te olvides de mi amor...",
	"(Cantando) En las faldas del Illimani retumba mi charango...",
	"(Cantando) ¡Eso, que llore la quena y reviente el bombo!",
	"(Cantando) Cuequita paceña para alegrar la noche..."
]

const CHEER_COMMENTS: Array[String] = [
	"¡Hermosa cueca, hermanos!",
	"¡Eso, qué viva el folklore!",
	"¡Qué lindo llora esa quena!",
	"¡Ese charango cómo canta!",
	"¡Jallalla la música boliviana!",
	"¡Bravo, muchachos!",
	"Amazing music! Beautiful!"
]

var musician_sprites: Array[Sprite2D] = []
var estuche_sprite: Sprite2D
var lead_anchor: Node2D

var anim_timer := 0.0
var anim_frame := 0
var sing_timer := 6.0
var note_spawn_timer := 0.8
var bubble_panel: PanelContainer
var bubble_label: Label
var bubble_time := 0.0

var level_ref: Node = null


func _ready() -> void:
	z_index = 0 # Y-Sort sincronizado con el jugador y transeúntes
	collision_layer = 1
	collision_mask = 0
	
	_build_collisions()
	_build_musicians()
	_build_estuche()
	_build_stage_light()
	_build_bubble()


func _build_collisions() -> void:
	# 1. Colisión sólida para la fila de los 5 músicos (impide que Sam o peatones los atraviesen)
	var col_m := CollisionShape2D.new()
	col_m.name = "ColisionMusicos"
	var shape_m := RectangleShape2D.new()
	shape_m.size = Vector2(110, 14)
	col_m.shape = shape_m
	col_m.position = Vector2(0, -2)
	add_child(col_m)
	
	# 2. Colisión sólida para el estuche de charango en el suelo
	var col_e := CollisionShape2D.new()
	col_e.name = "ColisionEstuche"
	var shape_e := RectangleShape2D.new()
	shape_e.size = Vector2(34, 12)
	col_e.shape = shape_e
	col_e.position = Vector2(0, 8)
	add_child(col_e)


func _build_musicians() -> void:
	var shadow_tex := load("res://assets/sprites/lights/shadow_character_22x9.png") as Texture2D
	for info in MUSICIANS_INFO:
		# Sombra de contacto a los pies de cada músico
		if shadow_tex:
			var shadow := Sprite2D.new()
			shadow.name = "Sombra_" + info["id"]
			shadow.texture = shadow_tex
			shadow.position = Vector2(info["offset_x"], 2.0)
			shadow.z_index = -1
			add_child(shadow)
		
		var spr := Sprite2D.new()
		spr.name = "Musico_" + info["id"]
		var tex := load(info["tex"]) as Texture2D
		if tex:
			spr.texture = tex
		spr.hframes = 4
		spr.vframes = 8
		spr.frame = 16 # Fila 4: Frontal Idle/Tocar
		spr.position = Vector2(info["offset_x"], -20.0)
		add_child(spr)
		musician_sprites.append(spr)
		
		# Ancla central en el director/charanguista para interacción
		if info["id"] == "charango":
			lead_anchor = Node2D.new()
			lead_anchor.name = "InteraccionAncla"
			lead_anchor.position = Vector2(0, 0)
			add_child(lead_anchor)


func _build_estuche() -> void:
	# Sombra de suelo bajo el estuche
	var estuche_shadow_tex := load("res://assets/sprites/lights/shadow_estuche_34x12.png") as Texture2D
	if estuche_shadow_tex:
		var es := Sprite2D.new()
		es.name = "SombraEstuche"
		es.texture = estuche_shadow_tex
		es.position = Vector2(0, 8)
		es.z_index = -1
		add_child(es)
	
	estuche_sprite = Sprite2D.new()
	estuche_sprite.name = "EstucheMusica"
	var tex := load("res://assets/sprites/props/linares/estuche_musica.png") as Texture2D
	if tex:
		estuche_sprite.texture = tex
	estuche_sprite.position = Vector2(0, 6)
	add_child(estuche_sprite)


func _build_stage_light() -> void:
	# Foco cálido callejero que baña a los músicos y resalta sus ponchos tradicionales
	var light_tex := load("res://assets/sprites/lights/light_radial_128.png") as Texture2D
	if light_tex:
		var stage_light := PointLight2D.new()
		stage_light.name = "LuzEscenarioFolk"
		stage_light.texture = light_tex
		stage_light.texture_scale = 1.45
		stage_light.color = Color(1.0, 0.90, 0.65, 1.0)
		stage_light.energy = 1.15
		stage_light.position = Vector2(0, -10)
		add_child(stage_light)



func _build_bubble() -> void:
	bubble_panel = PanelContainer.new()
	bubble_panel.name = "BocadilloCanto"
	bubble_panel.position = Vector2(-110, -68)
	bubble_panel.custom_minimum_size = Vector2(220, 22)
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.08, 0.16, 0.94)
	style.border_color = Color(0.95, 0.72, 0.28, 0.95) # Borde dorado andino
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(3)
	bubble_panel.add_theme_stylebox_override("panel", style)
	
	bubble_label = Label.new()
	bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bubble_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bubble_label.add_theme_font_size_override("font_size", 9)
	bubble_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
	bubble_panel.add_child(bubble_label)
	
	add_child(bubble_panel)
	bubble_panel.hide()


func show_singing(msg: String, duration := 3.5) -> void:
	bubble_label.text = msg
	bubble_panel.show()
	bubble_time = duration


func _process(delta: float) -> void:
	# 1. Animación sincronizada de los músicos (compás 135 bpm)
	anim_timer += delta
	if anim_timer >= 0.22:
		anim_timer -= 0.22
		anim_frame = (anim_frame + 1) % 4
		_update_musician_frames()
	
	# 2. Canto periódico de coplas
	sing_timer -= delta
	if sing_timer <= 0.0:
		sing_timer = randf_range(11.0, 16.0)
		show_singing(COPAL_SONGS.pick_random(), 3.8)
		if level_ref and level_ref.audio:
			level_ref.audio.play("blip", 0.1, -2.0)
	
	# 3. Temporizador de bocadillo de canto
	if bubble_time > 0.0:
		bubble_time -= delta
		if bubble_time <= 0.0:
			bubble_panel.hide()
	
	# 4. Generación de notas musicales flotantes
	note_spawn_timer -= delta
	if note_spawn_timer <= 0.0:
		note_spawn_timer = randf_range(0.6, 1.1)
		_spawn_floating_note()
	
	# 5. Comportamiento de peatones: detenerse a escuchar y animar
	_check_passersby()


func _update_musician_frames() -> void:
	for i in musician_sprites.size():
		var spr := musician_sprites[i]
		if is_instance_valid(spr):
			spr.frame = 16 + anim_frame # Fila 4: frames 16, 17, 18, 19
			# Balanceo sutil rítmico de cuerpo
			var sway_y := -20.0 + (1.0 if anim_frame in [1, 2] else 0.0)
			spr.position.y = sway_y


func _spawn_floating_note() -> void:
	var note := Label.new()
	note.text = ["*", "+", "*"].pick_random()
	note.add_theme_font_size_override("font_size", 10)
	
	var note_colors: Array[Color] = [
		Color(1.0, 0.85, 0.35, 1.0),
		Color(0.95, 0.45, 0.55, 1.0),
		Color(0.40, 0.85, 0.95, 1.0),
		Color(0.60, 0.95, 0.50, 1.0)
	]
	note.add_theme_color_override("font_color", note_colors.pick_random())
	
	var start_x := randf_range(-38.0, 38.0)
	note.position = Vector2(start_x, -36.0)
	add_child(note)
	
	var tw := note.create_tween()
	var dest_y := note.position.y - randf_range(24.0, 38.0)
	var dest_x := note.position.x + randf_range(-12.0, 12.0)
	tw.set_parallel(true)
	tw.tween_property(note, "position:y", dest_y, 1.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(note, "position:x", dest_x, 1.8).set_trans(Tween.TRANS_SINE)
	tw.tween_property(note, "modulate:a", 0.0, 1.8)
	tw.finished.connect(note.queue_free)


func _check_passersby() -> void:
	if not level_ref:
		return
	
	for w in level_ref.walkers:
		if not is_instance_valid(w):
			continue
		if w.has_meta("watched_folk"):
			continue
		
		# Si el peatón pasa a menos de 55 px del grupo
		var dist: float = w.global_position.distance_to(global_position)
		if dist < 55.0 and w.mode == StreetNPC.Mode.GOTO:
			w.set_meta("watched_folk", true)
			# 75% de los peatones se detienen embelesados por la música
			if randf() < 0.75:
				var orig_target = w.target
				w.set_facing(CharacterNPC.Facing.UP if w.position.y > global_position.y else CharacterNPC.Facing.DOWN)
				var hold_sec := randf_range(3.2, 5.0)
				w.hold(hold_sec)
				
				# Comentario de ánimo en bocadillo
				var comment: String = CHEER_COMMENTS.pick_random()
				get_tree().create_timer(0.4).timeout.connect(func():
					if is_instance_valid(w) and level_ref and level_ref.hud:
						level_ref.hud.toast(comment, UIKit.GOLD if randf() < 0.5 else UIKit.INK)
				)
				
				# Reanudar caminata tras el aplauso
				get_tree().create_timer(hold_sec, false).timeout.connect(func():
					if is_instance_valid(w) and w.get_meta("walker", false):
						w.go_to(orig_target)
				)
