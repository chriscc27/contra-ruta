extends Node
## Recorrido de SabadoBaseSmoke: verifica con asserts reales la base del sigilo nocturno.

const DEMO := "res://scenes/levels/SabadoDemo.tscn"
const SHOTS := "res://export/purapura/"

var gm: Node
var level: SabadoBase
var audio: Node
var oks := 0
var failures := 0
var capture := false


func _ready() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	# Nunca dejar procesos colgados.
	get_tree().create_timer(300.0).timeout.connect(func():
		print("SABADO BASE: TIMEOUT (%d ok / %d fallos)" % [oks, failures + 1])
		get_tree().quit(3))
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	if condition:
		oks += 1
		print("  ok · ", message)
	else:
		failures += 1
		print("  FALLO · ", message)
		push_error("FALLO · " + message)


func frames(n := 1) -> void:
	for i in n:
		await get_tree().physics_frame
	await get_tree().process_frame


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func screenshot(file: String) -> void:
	if not capture:
		return
	DirAccess.make_dir_recursive_absolute(SHOTS)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_tree().root.get_texture().get_image().save_png(SHOTS + file + ".png")
	print("  captura · ", file)


func finish_dialogue() -> void:
	var guard := 0
	while level.dialogue.active and guard < 200:
		level.dialogue.advance()
		level.dialogue.advance()
		await get_tree().process_frame
		guard += 1


## Deja a un guardia quieto en un punto mirando hacia `look`.
func pin_guard(g: NightGuard, at: Vector2, look: Vector2) -> void:
	g.position = at
	g.set_route([at] as Array[Vector2], [999.0] as Array[float], [look] as Array[Vector2])
	g.state = NightGuard.State.PATROL
	g.wait_left = 999.0
	g._base_look = look.normalized()
	g._face_vector(look)
	g._refresh_alert()


func park_guards() -> void:
	var i := 0
	for g in level.guards:
		pin_guard(g, Vector2(1180 + i * 30, 700), Vector2.DOWN)
		i += 1


func place_player(at: Vector2) -> void:
	level.player.position = at
	level.player.velocity = Vector2.ZERO
	level._prev_player_pos = at
	level.camera.reset_smoothing()


func _run() -> void:
	gm = get_tree().root.get_node("GameManager")
	_test_game_manager()
	_test_audio()
	await _test_level()
	await _test_main_integration()
	print("SABADO BASE: %d ok / %d fallos" % [oks, failures])
	get_tree().quit(1 if failures else 0)


# --- GameManager ------------------------------------------------------------------

func _test_game_manager() -> void:
	print("[GameManager]")
	gm.new_game()
	var valid: bool = gm.vault_code.size() == 4
	for d in gm.vault_code:
		valid = valid and d >= 0 and d <= 9
	check(valid, "vault_code: 4 dígitos 0-9 (%s)" % gm.vault_code_text())
	gm.load_checkpoint(gm.Day.SABADO)
	var inv: Dictionary = gm.inventory
	check(gm.current_day == gm.Day.SABADO, "load_checkpoint(SABADO) deja el día en Sábado")
	check(inv["has_master_key"] and inv["has_lockpicks"], "Sábado: llave maestra + ganzúas")
	check(inv["has_tactical_flashlight"] and inv["has_wire_cutters"], "Sábado: linterna táctica + alicate")
	check(gm.item_count("decoy_charges") == 2 and gm.item_count("dog_meat_charges") == 1, "Sábado: 2 señuelos y 1 carne")
	check(inv["has_mm_template"] and inv["has_photo_key"], "Sábado: plantilla y foto de la llave (Jueves/Viernes)")
	check(not inv["has_fraud_folder"] and not inv["has_deeds_box"], "Sábado: sin botín todavía")
	var plans := [&"dato_contador", &"sena_choco", &"trato_choco", &"foto_llave", &"llave_maestra", &"equipo_noche"]
	var all_plans := true
	for p in plans:
		all_plans = all_plans and gm.has_plan(p)
	check(all_plans and not gm.has_plan(&"botin"), "Sábado: plan completo salvo el botín")
	check(gm.money_bs == 13, "Sábado: dinero plausible (%d Bs.)" % gm.money_bs)
	check(gm.has_note(&"choco_sena") and gm.has_note(&"llave_maestra"), "Sábado: libreta acumulada")
	# snapshot / restore conservan la clave
	var snap: Dictionary = gm.snapshot()
	var code: Array = gm.vault_code.duplicate()
	gm.new_game()
	gm.vault_code.assign([(code[0] + 1) % 10, 0, 0, 0])
	gm.restore(snap)
	check(gm.vault_code == code, "snapshot/restore conserva vault_code")
	check(gm.has_item("has_master_key"), "restore devuelve el inventario")
	gm.load_checkpoint(gm.Day.DOMINGO)
	check(gm.has_item("has_fraud_folder") and gm.has_item("has_deeds_box") and gm.has_plan(&"botin"), "Domingo: botín completo")
	check(gm.has_note(gm.VAULT_NOTE_ID), "Domingo: nota de la clave")
	gm.load_checkpoint(gm.Day.MIERCOLES)
	check(gm.money_bs == 35 and not gm.has_item("has_mm_template") and gm.has_note(&"choco_sena"), "Miércoles sigue igual (35 Bs., sin plantilla)")
	gm.load_checkpoint(gm.Day.JUEVES)
	check(gm.has_plan(&"trato_choco") and gm.has_item("has_mm_template") and gm.money_bs == 25, "Jueves: trato con El Choco + plantilla")
	gm.load_checkpoint(gm.Day.VIERNES)
	check((gm.money_bs == 70 or gm.money_bs == 105) and not gm.has_item("has_master_key"), "Viernes: fondos de cafetería, sin llave aún")
	check(gm.use_charge("decoy_charges") == false, "use_charge sin cargas devuelve false")


# --- Audio --------------------------------------------------------------------------

func _test_audio() -> void:
	print("[GameAudio]")
	audio = load("res://scripts/core/GameAudio.gd").new()
	add_child(audio)
	audio.enabled = false
	var cues: Array = audio.NIGHT_CUES.keys()
	var signatures := {}
	for cue in cues:
		var stream: AudioStreamWAV = audio._make(cue)
		var s: PackedFloat32Array = audio.night_samples(cue)
		var peak := 0.0
		var energy := 0.0
		var crossings := 0
		for i in s.size():
			peak = maxf(peak, absf(s[i]))
			energy += s[i] * s[i]
			if i > 0 and (s[i] >= 0.0) != (s[i - 1] >= 0.0):
				crossings += 1
		var rms := sqrt(energy / maxf(1.0, s.size()))
		var zcr := crossings / (s.size() / 22050.0)
		var ok: bool = stream.data.size() == s.size() * 2 and peak > 0.7 and peak < 0.85 and rms > 0.03
		check(ok, "cue %-13s %4.2f s · pico %.2f · rms %.2f · cruces/s %5d" % [cue, s.size() / 22050.0, peak, rms, int(zcr)])
		signatures[cue] = Vector3(s.size() / 22050.0, rms, zcr)
	# Que no haya dos cues casi idénticos (duración, energía y "brillo").
	var clones: Array[String] = []
	for a in cues:
		for b in cues:
			if a < b:
				var sa: Vector3 = signatures[a]
				var sb: Vector3 = signatures[b]
				if absf(sa.x - sb.x) < 0.02 and absf(sa.y - sb.y) < 0.02 and absf(sa.z - sb.z) < 80.0:
					clones.append("%s~%s" % [a, b])
	check(clones.is_empty(), "Los %d cues nocturnos suenan distintos %s" % [cues.size(), str(clones)])
	check(audio.NIGHT_CUES.size() >= 24, "Están todos los cues pedidos (%d)" % audio.NIGHT_CUES.size())


# --- Nivel ----------------------------------------------------------------------------

func _test_level() -> void:
	print("[SabadoDemo]")
	gm.load_checkpoint(gm.Day.SABADO)
	gm.reset_suspicion()
	level = load(DEMO).instantiate()
	level.audio = audio
	get_tree().root.add_child(level)
	await frames(3)
	for sig in ["stage_completed", "retry_requested", "menu_requested"]:
		check(level.has_signal(sig), "La demo expone la señal " + sig)
	check(level is SabadoBase and level is DayLevel, "SabadoDemo es SabadoBase/DayLevel")
	check(level.grid_size == Vector2i(40, 24) and level.world_width == 1280 and level.world_height == 768, "Rejilla 40×24 → mundo 1280×768")
	var wall_count: int = level._wall_cells.size()
	var rects: Array[Rect2i] = level.merged_wall_rects()
	var covered := 0
	for r in rects:
		covered += r.size.x * r.size.y
	check(covered == wall_count and rects.size() < 40, "Muros fusionados: %d celdas en %d rectángulos" % [wall_count, rects.size()])
	check(level.floor_layer.get_cell_source_id(Vector2i(10, 12)) >= 0 and level.floor_layer.get_cell_source_id(Vector2i(10, 1)) < 0, "Suelo pintado; el cielo deja ver el telón")
	check(level.floor_layer.get_cell_atlas_coords(Vector2i(5, 4)) == SabadoBase.CAP_TILE and level.floor_layer.get_cell_atlas_coords(Vector2i(5, 5)) == Vector2i(0, 3), "Muro 3/4: remate arriba y cara de ladrillo abajo")
	check(level.player.position.distance_to(level.marker("spawn")) < 1.0, "Samuel aparece en el marcador @")
	check(level.canvas_modulate != null and level.canvas_modulate.color.is_equal_approx(Color("2b3448")), "CanvasModulate nocturno #2b3448")
	check(level.dialogue.active, "La demo abre con una línea de Samuel")
	await finish_dialogue()
	park_guards()
	await frames(2)
	await screenshot("sabado_demo_01_patio")

	await _test_walls()
	await _test_detection()
	await _test_escalation()
	await _test_noise()
	await _test_fuses()
	await _test_wire()
	await _test_dog()
	await _test_decoy()
	await _test_safe_dial()
	await _test_exit()
	await _test_caught()
	level.queue_free()
	await frames(2)


func _test_walls() -> void:
	print("[Rejilla → colisiones]")
	var p := level.player
	# Muro vertical del galpón (columna 22, x = 704): empujar hacia la derecha.
	place_player(Vector2(670, 470))
	Input.action_press("move_right")
	await wait(0.6)
	Input.action_release("move_right")
	await frames(2)
	check(p.position.x < 704.0 - 4.0 and p.position.x > 680.0, "No atraviesa el muro del galpón (x=%.1f)" % p.position.x)
	# Muro norte de ladrillo (filas 4-5, hasta y = 192).
	place_player(Vector2(300, 230))
	Input.action_press("move_up")
	await wait(0.6)
	Input.action_release("move_up")
	await frames(2)
	check(p.position.y >= 192.0 + 4.0, "No atraviesa el muro norte (y=%.1f)" % p.position.y)
	# Por el vano de la puerta (D) sí se pasa.
	place_player(Vector2(680, 608))
	Input.action_press("move_right")
	await wait(0.5)
	Input.action_release("move_right")
	await frames(2)
	check(p.position.x > 720.0, "Por el vano de la puerta se entra al galpón (x=%.1f)" % p.position.x)
	var path: PackedVector2Array = level.find_path(Vector2(600, 400), Vector2(900, 500))
	var crosses_wall := false
	var prev := Vector2(600, 400)
	for q in path:
		if not level._grid_clear(prev, q):
			crosses_wall = true
		prev = q
	check(not path.is_empty() and not crosses_wall and path[path.size() - 1].distance_to(Vector2(900, 500)) < 1.0, "A*: los guardias rodean muros (%d tramos)" % path.size())


func _test_detection() -> void:
	print("[Detección: linterna]")
	var g: NightGuard = level.guard_patio
	var at := Vector2(300, 660)
	pin_guard(g, at, Vector2.RIGHT)
	await frames(1)
	level.set_flashlight(false)
	check(is_equal_approx(level.detection_range(), 65.0), "Linterna apagada: alcance 65 px")
	place_player(at + Vector2(60, 0))
	check(level.guard_sees_player(g, minf(g.view_reach, level.detection_range())), "Apagada: a 60 px dentro del cono te ve")
	place_player(at + Vector2(75, 0))
	check(not level.guard_sees_player(g, minf(g.view_reach, level.detection_range())), "Apagada: a 75 px no te ve")
	gm.set_item("has_tactical_flashlight", false)
	level.set_flashlight(true)
	check(is_equal_approx(level.detection_range(), 65.0 * 1.8), "Encendida (normal): +80%% = %.0f px" % level.detection_range())
	place_player(at + Vector2(110, 0))
	check(level.guard_sees_player(g, minf(g.view_reach, level.detection_range())), "Encendida (normal): a 110 px te ve")
	place_player(at + Vector2(125, 0))
	check(not level.guard_sees_player(g, minf(g.view_reach, level.detection_range())), "Encendida (normal): a 125 px no")
	gm.set_item("has_tactical_flashlight", true)
	check(is_equal_approx(level.detection_range(), 65.0 * 1.25), "Encendida (táctica): +25%% = %.1f px" % level.detection_range())
	place_player(at + Vector2(78, 0))
	check(level.guard_sees_player(g, minf(g.view_reach, level.detection_range())), "Táctica: a 78 px te ve")
	place_player(at + Vector2(90, 0))
	check(not level.guard_sees_player(g, minf(g.view_reach, level.detection_range())), "Táctica: a 90 px no te ve")
	level.set_flashlight(false)
	place_player(at + Vector2(-40, 0))
	check(not level.guard_sees_player(g, 65.0), "A sus espaldas (40 px) no te ve")
	place_player(at + Vector2(-15, 0))
	check(level.guard_sees_player(g, 65.0), "Pegado a él (15 px) te nota aunque no mire")
	# Muros tapan la vista: guardia dentro del galpón mirando hacia el patio.
	pin_guard(g, Vector2(760, 470), Vector2.LEFT)
	place_player(Vector2(680, 470))
	await frames(1)
	check(not level.guard_sees_player(g, 120.0), "El muro del galpón tapa la vista")
	# Props sólidos también tapan (vagón entre los dos).
	pin_guard(g, Vector2(160, 580), Vector2.UP)
	place_player(Vector2(160, 510))
	await frames(1)
	check(not level.guard_sees_player(g, 120.0), "El vagón tapa la vista")
	# Lámpara encendida: te ven de lejos.
	place_player(Vector2(464, 250))
	check(level.player_is_lit() and level.detection_range() >= SabadoBase.LIT_RANGE, "Bajo la luminaria: ILUMINADO (alcance %.0f)" % level.detection_range())


func _test_escalation() -> void:
	print("[Alertas escalonadas]")
	var g: NightGuard = level.guard_patio
	var at := Vector2(300, 660)
	pin_guard(g, at, Vector2.RIGHT)
	level.set_flashlight(false)
	gm.reset_suspicion()
	place_player(at + Vector2(50, 0))
	check(g.alert_level() == 0, "Amarillo: patrulla")
	level.tick_night(0.1)
	check(g.alert_level() == 1 and g.state == NightGuard.State.NOTICE and g.icon.text == "?", "Te entrevé: NARANJA «?»")
	var notice_susp: float = gm.suspicion
	for i in 9:
		level.tick_night(0.1)
	check(g.alert_level() == 2 and g.icon.text == "!", "Sigue viéndote: ROJO «!»")
	check(gm.suspicion > notice_susp + 5.0, "En rojo la sospecha sube rápido (%.1f)" % gm.suspicion)
	await screenshot("sabado_demo_02_guardia_rojo")
	# Te escondes: pierde el contacto → NARANJA y busca tu última posición.
	var last: Vector2 = level.player.position
	# (lejos del reflector, que si no volvería a llamar al guardia)
	place_player(Vector2(120, 320))
	for i in 7:
		level.tick_night(0.1)
	check(g.alert_level() == 1 and g.state == NightGuard.State.INVESTIGATE and g.interest.distance_to(last) < 1.0, "Te pierde: NARANJA, va a tu última posición")
	var s_before: float = gm.suspicion
	level.tick_night(1.0)
	check(gm.suspicion < s_before, "Sin nadie viéndote la sospecha baja")
	# Llega, mira alrededor y vuelve a la ronda (AMARILLO).
	place_player(Vector2(100, 300))
	g.state = NightGuard.State.LOOK_AROUND
	g.look_left = 0.05
	await frames(20)
	check(g.alert_level() == 0, "Tras buscar vuelve a su ruta: AMARILLO")
	gm.reset_suspicion()


func _test_noise() -> void:
	print("[Ruido]")
	var g: NightGuard = level.guard_patio
	var at := Vector2(300, 660)
	pin_guard(g, at, Vector2.LEFT)
	place_player(Vector2(100, 300))
	var spot := at + Vector2(130, -20)
	level.emit_noise(spot, 200.0, 3.0)
	check(g.state == NightGuard.State.INVESTIGATE and g.interest == spot, "emit_noise: el guardia va a investigar «?»")
	var d0 := g.position.distance_to(spot)
	await wait(1.2)
	check(g.position.distance_to(spot) < d0 - 30.0, "Camina hacia el ruido (%.0f → %.0f px)" % [d0, g.position.distance_to(spot)])
	pin_guard(g, at, Vector2.LEFT)
	level.emit_noise(at + Vector2(400, 0), 200.0, 3.0)
	check(g.state == NightGuard.State.PATROL, "Un ruido lejano no lo distrae")
	# Correr cerca de un guardia hace ruido.
	place_player(at + Vector2(90, 30))
	level.player.sprinting = true
	level.player.position += Vector2(4, 0)
	level.tick_night(0.02)
	level.player.sprinting = false
	check(g.state == NightGuard.State.INVESTIGATE, "Correr (Shift) cerca de un guardia lo vuelve curioso")
	pin_guard(g, at, Vector2.RIGHT)
	gm.reset_suspicion()


func _test_fuses() -> void:
	print("[Fusibles y reflectores]")
	park_guards()
	var sl: Searchlight = level.searchlight
	var lamp: PointLight2D = null
	for l in level.lamps:
		if l.get_meta("sector", "") == "patio":
			lamp = l
	check(sl.powered and lamp.enabled and level.sector_powered("patio"), "Sector patio encendido al inicio")
	# Reflector: alumbra a Samuel → sospecha alta por segundo.
	gm.reset_suspicion()
	place_player(sl.global_position + sl.beam_direction() * 90.0)
	check(sl.covers(level.player.position), "El haz del reflector alumbra a Samuel")
	level.tick_night(0.5)
	check(gm.suspicion >= SabadoBase.SEARCHLIGHT_RATE * 0.5 - 0.1, "Reflector: +%.0f/s de sospecha (%.1f)" % [SabadoBase.SEARCHLIGHT_RATE, gm.suspicion])
	await screenshot("sabado_demo_03_reflector")
	gm.reset_suspicion()
	# Con alicate: corte instantáneo y silencioso.
	gm.set_item("has_wire_cutters", true)
	place_player(level.fuse_box.position + Vector2(0, 20))
	await frames(1)
	var states_before: Array = []
	for g in level.guards:
		states_before.append(g.state)
	level._use_fuse_box(level.fuse_box)
	check(level.fuse_box.is_cut and level.forcing_box == null, "Alicate: la caja se corta al instante")
	check(not sl.powered and not lamp.enabled and not level.sector_powered("patio"), "Alicate: reflector y luminaria del sector se apagan")
	var silent := true
	for i in level.guards.size():
		silent = silent and level.guards[i].state == states_before[i]
	check(silent, "Alicate: en silencio (ningún guardia se entera)")
	check(not sl.covers(sl.global_position + sl.beam_direction() * 90.0), "Reflector apagado no alumbra")
	await frames(2)
	await screenshot("sabado_demo_04_patio_apagado")
	# Sin alicate: forzar 3 s, zumba y atrae al guardia más cercano.
	gm.set_item("has_wire_cutters", false)
	var box2: FuseBox = level.add_fuse_box(Vector2(400, 700), "prueba")
	var sl2: Searchlight = level.add_searchlight(Vector2(200, 700), "prueba", Vector2.UP, 30.0, 160.0, 6.0, false)
	var near_guard: NightGuard = level.guard_patio
	pin_guard(near_guard, Vector2(560, 600), Vector2.RIGHT)
	place_player(box2.position + Vector2(0, 18))
	await frames(1)
	check(level._fuse_label().begins_with("Forzar"), "Sin alicate el indicador dice «Forzar…»")
	level._use_fuse_box(box2)
	check(level.forcing_box == box2 and box2.forcing, "Sin alicate: empieza a forzar")
	check(near_guard.state == NightGuard.State.INVESTIGATE and near_guard.interest == box2.global_position, "El zumbido atrae al guardia más cercano «?»")
	pin_guard(near_guard, Vector2(560, 600), Vector2.RIGHT)
	level.tick_night(1.0)
	check(not box2.is_cut and box2.progress > 0.3 and box2.progress < 0.4, "Forzando: barra de progreso (%.0f%%)" % (box2.progress * 100.0))
	await screenshot("sabado_demo_05_forzando")
	level.tick_night(1.0)
	level.tick_night(1.05)
	check(box2.is_cut and not sl2.powered, "Tras ~3 s quieto: la caja cede y el sector se apaga")
	# Si te mueves, se cancela.
	var box3: FuseBox = level.add_fuse_box(Vector2(470, 700), "prueba2")
	place_player(box3.position + Vector2(0, 18))
	level._use_fuse_box(box3)
	level.tick_night(1.0)
	level.player.position += Vector2(12, 0)
	level.tick_night(0.1)
	check(level.forcing_box == null and not box3.is_cut and box3.progress == 0.0, "Moverse cancela el forzado")
	gm.set_item("has_wire_cutters", true)
	park_guards()
	gm.reset_suspicion()


func _test_wire() -> void:
	print("[Cable de alarma]")
	park_guards()
	var w: AlarmWire = level.wire
	level.set_flashlight(false)
	place_player(Vector2(560, 600))
	level.tick_night(0.016)
	check(w.reveal_target == 0.0, "A oscuras y lejos, el cable no se ve")
	level.aim = Vector2.RIGHT
	level.set_flashlight(true)
	level.tick_night(0.016)
	check(w.reveal_target == 1.0, "La linterna encendida revela el cable")
	await wait(0.3)
	await screenshot("sabado_demo_15_linterna")
	level.set_flashlight(false)
	place_player(Vector2(640, 600))
	level.tick_night(0.016)
	check(w.reveal_target == 1.0, "Muy de cerca también se ve")
	await wait(0.3)
	await screenshot("sabado_demo_06_cable")
	pin_guard(level.guard_patio, Vector2(560, 450), Vector2.UP)
	gm.reset_suspicion()
	level.player.position = Vector2(672, 600)
	level.tick_night(0.016)
	check(gm.suspicion >= 34.9 and w.trip_count == 1, "Pisarlo: +35 de sospecha (%.1f)" % gm.suspicion)
	var heard := false
	for g in level.guards:
		heard = heard or g.state == NightGuard.State.INVESTIGATE
	check(heard, "El timbre atrae a los guardias cercanos")
	# Rodearlo por el norte no lo activa.
	park_guards()
	gm.reset_suspicion()
	w.cooldown = 0.0
	place_player(Vector2(640, 530))
	for step in [Vector2(672, 530), Vector2(680, 570), Vector2(680, 600)]:
		level.player.position = step
		level.tick_night(0.016)
	check(w.trip_count == 1 and gm.suspicion < 1.0, "Rodeándolo no suena")
	gm.reset_suspicion()


func _test_dog() -> void:
	print("[Perro guardián]")
	park_guards()
	var dog: GuardDog = level.dog
	dog.position = dog.home
	dog._enter(GuardDog.State.SLEEPING)
	check(dog.state == GuardDog.State.SLEEPING, "Empieza echado")
	dog._timer = 0.01
	await frames(2)
	check(dog.state == GuardDog.State.WARNING, "Aviso previo antes de olfatear")
	dog._timer = 0.01
	await frames(2)
	check(dog.state == GuardDog.State.SNIFFING, "Pasa a OLFATEANDO (anillos de 85 px)")
	# Quieto dentro del radio: no ladra.
	gm.reset_suspicion()
	place_player(dog.position + Vector2(50, 10))
	level.tick_night(0.016)
	level.tick_night(0.016)
	check(dog.state == GuardDog.State.SNIFFING and gm.suspicion < 1.0, "Si te quedas quieto no ladra")
	await screenshot("sabado_demo_07_perro_olfatea")
	dog._timer = 0.01
	await frames(2)
	check(dog.state == GuardDog.State.SLEEPING, "Al terminar de olfatear vuelve a echarse")
	# Moverse dentro del radio mientras olfatea: ladra.
	dog._enter(GuardDog.State.SNIFFING)
	dog._bark_cooldown = 0.0
	gm.reset_suspicion()
	level.player.position += Vector2(3, 0)
	level.tick_night(0.016)
	check(dog.state == GuardDog.State.BARKING and gm.suspicion >= SabadoBase.DOG_BARK_SUSPICION - 0.5, "Te mueves mientras olfatea: ladra (+%.0f)" % gm.suspicion)
	var heard := false
	for g in level.guards:
		heard = heard or g.state == NightGuard.State.INVESTIGATE
	check(heard, "El ladrido atrae a los guardias")
	# Fuera del radio puede moverse sin problema.
	dog._enter(GuardDog.State.SNIFFING)
	dog._bark_cooldown = 0.0
	park_guards()
	gm.reset_suspicion()
	place_player(dog.position + Vector2(120, 0))
	level.player.position += Vector2(3, 0)
	level.tick_night(0.016)
	check(dog.state == GuardDog.State.SNIFFING and gm.suspicion < 1.0, "Lejos del radio puedes moverte")
	# Carne: corre al bocado y queda COMIENDO para siempre.
	dog._enter(GuardDog.State.SLEEPING)
	gm.set_count("dog_meat_charges", 1)
	place_player(dog.position + Vector2(110, 20))
	check(level.dog_in_meat_range() == dog, "Perro a ≤170 px: Q lanza la carne")
	level.use_tool()
	check(gm.item_count("dog_meat_charges") == 0, "La carne se descuenta")
	await wait(1.6)
	check(dog.state == GuardDog.State.EATING, "El perro queda COMIENDO")
	await screenshot("sabado_demo_08_perro_come")
	dog.hear(dog.position + Vector2(100, 0), 8.0)
	dog._enter(GuardDog.State.EATING)
	level.player.position += Vector2(-60, 0)
	level.tick_night(0.016)
	await wait(0.5)
	check(dog.state == GuardDog.State.EATING and dog.is_neutralized(), "Comiendo es permanente: ni ruidos ni movimientos lo sacan")
	check(level.dog_in_meat_range() == null, "Neutralizado ya no recibe más carne")
	gm.reset_suspicion()


func _test_decoy() -> void:
	print("[Señuelo]")
	park_guards()
	var g: NightGuard = level.guard_patio
	pin_guard(g, Vector2(300, 660), Vector2.LEFT)
	gm.set_count("decoy_charges", 2)
	place_player(Vector2(300, 470))
	level.aim = Vector2.DOWN
	level.use_tool()
	check(gm.item_count("decoy_charges") == 1, "Q lanza un señuelo y descuenta una carga")
	var decoy: NoiseDecoy = null
	for c in level.world.get_children():
		if c is NoiseDecoy and c.kind == NoiseDecoy.Kind.DECOY:
			decoy = c
	check(decoy != null and decoy.target.distance_to(Vector2(300, 470 + SabadoBase.DECOY_DISTANCE)) < 1.0, "Cae ~140 px hacia donde mira Samuel")
	await wait(0.7)
	check(decoy.ringing, "El despertador suena")
	check(g.state == NightGuard.State.INVESTIGATE and g.interest.distance_to(decoy.position) < 1.0, "El guardia va al señuelo")
	check(g.look_left >= SabadoBase.DECOY_SECONDS - 0.1, "Se queda ~8 s mirando el señuelo")
	await screenshot("sabado_demo_09_senuelo")
	gm.set_count("decoy_charges", 0)
	gm.set_count("dog_meat_charges", 0)
	level.use_tool()
	check(gm.item_count("decoy_charges") == 0, "Sin cargas: aviso amable, no lanza nada")
	gm.set_count("decoy_charges", 2)
	park_guards()


func _test_safe_dial() -> void:
	print("[Bóveda · SafeDial]")
	park_guards()
	var door: SabadoBase.NightDoor = level.vault_door
	place_player(door.position + Vector2(0, 26))
	await frames(2)
	level._open_vault()
	var dial: SafeDial = null
	for c in level.ui.get_children():
		if c is SafeDial:
			dial = c
	check(dial != null, "E en la bóveda con llave maestra abre el SafeDial")
	check(level.world.process_mode == Node.PROCESS_MODE_DISABLED and level.is_busy(), "El mundo se pausa mientras giras los tambores")
	check(not dial.is_correct(), "Arranca en una combinación incorrecta")
	check(not dial.confirm(), "E con la combinación equivocada no abre")
	var solved := [false]
	dial.solved.connect(func(): solved[0] = true)
	# Teclado real: derecha cambia de tambor.
	var ev := InputEventAction.new()
	ev.action = "move_right"
	ev.pressed = true
	Input.parse_input_event(ev)
	await frames(1)
	var ev_up := InputEventAction.new()
	ev_up.action = "move_right"
	ev_up.pressed = false
	Input.parse_input_event(ev_up)
	await frames(1)
	check(dial.selected == 1, "← → elige tambor")
	var code: Array[int] = gm.vault_code
	for i in SafeDial.DRUMS:
		dial.select(i)
		var guard := 0
		while dial.digits[i] != code[i] and guard < 12:
			dial.turn(i, 1)
			guard += 1
	check(dial.is_correct(), "Girando ↑ los tambores llegan a la clave %s" % gm.vault_code_text())
	await screenshot("sabado_demo_10_safedial")
	check(dial.confirm(), "E con la clave correcta abre")
	await wait(2.0)
	check(solved[0], "SafeDial emite «solved» tras la animación")
	check(door.is_open and level.world.process_mode == Node.PROCESS_MODE_INHERIT and not level.is_busy(), "La puerta se abre y el mundo sigue")
	# Cancelar con Esc.
	var dial2: SafeDial = level.open_safe_dial([1, 2, 3, 4])
	var cancelled := [false]
	dial2.cancelled.connect(func(): cancelled[0] = true)
	var esc := InputEventAction.new()
	esc.action = "pause"
	esc.pressed = true
	Input.parse_input_event(esc)
	await frames(2)
	var esc_up := InputEventAction.new()
	esc_up.action = "pause"
	esc_up.pressed = false
	Input.parse_input_event(esc_up)
	await frames(1)
	check(cancelled[0] and not level.paused and not level.is_busy(), "Esc cancela sin abrir la libreta")
	# Sin la nota, el panel sugiere abrir de oído; con la nota, muestra la clave.
	check(gm.has_note(gm.VAULT_NOTE_ID) == false, "(sin nota todavía)")
	gm.grant_vault_note()
	var dial3: SafeDial = level.open_safe_dial()
	await frames(1)
	var shows_code := false
	for c in dial3.get_children():
		if c is Label and c.text == gm.vault_code_text():
			shows_code = true
	check(shows_code, "Con la nota en la libreta, el SafeDial muestra la clave")
	await screenshot("sabado_demo_11_safedial_nota")
	dial3.cancel()
	await frames(1)


func _test_exit() -> void:
	print("[Salida con requisitos]")
	park_guards()
	gm.set_item("has_fraud_folder", false)
	gm.set_item("has_deeds_box", false)
	var reqs := [["has_fraud_folder", "la Carpeta Roja"], ["note:" + str(gm.VAULT_NOTE_ID), "la nota con la clave"], ["has_deeds_box", "la caja de escrituras"]]
	var missing: Array[String] = level.missing_requirements(reqs)
	check(missing.size() == 2 and missing[0] == "la Carpeta Roja", "Faltan carpeta y escrituras (%s)" % str(missing))
	var left := [false]
	check(not level.try_exit(reqs, func(): left[0] = true), "Sin el botín no se puede salir")
	check(level.dialogue.active and "Carpeta Roja" in level.dialogue.body.text and "escrituras" in level.dialogue.body.text, "Samuel recuerda lo que falta")
	await screenshot("sabado_demo_12_falta_botin")
	await finish_dialogue()
	# Recogibles reales de la demo.
	var picked := 0
	for entry in level.interactables.duplicate():
		var node: Node2D = entry["node"]
		if node is SabadoBase.NightPickup and is_instance_valid(node) and node.visible:
			entry["action"].call()
			picked += 1
	await frames(1)
	check(picked == 4 and gm.has_item("has_fraud_folder") and gm.has_item("has_deeds_box") and gm.has_plan(&"botin"), "Recogibles: carpeta, nota, escrituras y señuelo (%d)" % picked)
	check(gm.item_count("decoy_charges") == 3, "El despertador del patio suma una carga")
	check(level.try_exit(reqs, func(): left[0] = true) and left[0], "Con todo el botín, la salida deja pasar")


func _test_caught() -> void:
	print("[Atrapado]")
	park_guards()
	gm.reset_suspicion()
	var retried := [false]
	level.retry_requested.connect(func(): retried[0] = true)
	var g: NightGuard = level.guard_patio
	pin_guard(g, Vector2(300, 660), Vector2.RIGHT)
	place_player(Vector2(340, 660))
	for i in 60:
		level.tick_night(0.1)
		if level.caught_screen != null:
			break
	check(level.caught_screen != null and gm.suspicion >= 100.0, "Con 100 de sospecha te atrapan (flujo caught de DayLevel)")
	var title_ok := false
	for c in level.caught_screen.get_children():
		if c is Label and c.text == "¡TE ATRAPARON!":
			title_ok = true
	check(title_ok, "Pantalla propia del Sábado: ¡TE ATRAPARON!")
	check("policía" in level.caught_reason() and "guardias privados" in level.caught_reason(), "Motivo: guardias privados y llaman a la policía")
	await screenshot("sabado_demo_13_atrapado")
	for c in level.caught_screen.get_children():
		if c is Button and c.text == "Reintentar":
			c.pressed.emit()
	check(retried[0], "Reintentar emite retry_requested")


# --- Integración con Main (menú de días) ----------------------------------------------

func _test_main_integration() -> void:
	print("[Main · menú de días]")
	var game: Node = load("res://scenes/core/Main.tscn").instantiate()
	get_tree().root.add_child(game)
	await frames(2)
	game.audio.enabled = false
	game.DAY_STAGES[gm.Day.SABADO] = [{"scene": DEMO, "caption": "PURA PURA  ·  DEMO"}]
	game.start_day_from_menu(gm.Day.SABADO)
	var guard := 0
	while not (is_instance_valid(game.level) and game.level is SabadoBase) and guard < 600:
		if game.stage == game.Stage.DAY_TRANSITION:
			for c in game.ui.get_children():
				if c is DayTransition:
					c.close()
		await get_tree().process_frame
		guard += 1
	check(is_instance_valid(game.level) and game.level is SabadoBase, "Main carga la demo como un tramo más")
	check(gm.has_item("has_master_key") and gm.item_count("decoy_charges") == 2, "Entrando por el menú, el Sábado trae el equipo")
	if is_instance_valid(game.level):
		check(game.level.audio == game.audio, "Main le pasa su GameAudio al tramo")
		await wait(2.2)
		await screenshot("sabado_demo_14_desde_menu")
	game.queue_free()
	await frames(2)
