extends Node
## Recorrido de DomingoFugaSmoke.gd (ver cabecera de ese archivo).

const FUGA_SCENE := "res://scenes/levels/DomingoFuga.tscn"
const FINAL_B_SCENE := "res://scenes/levels/DomingoFinalB.tscn"
const SHOTS := "res://export/domingo/"

var failures := 0
var capture := false
var gm: Node
var audio: Node


func _ready() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	# Vigía: nunca dejar el proceso colgado.
	get_tree().create_timer(240.0, true, false, true).timeout.connect(func():
		push_error("DomingoFugaSmoke: tiempo agotado")
		get_tree().quit(3))
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("FALLA · " + message)
		print("  FALLA · ", message)
	else:
		print("  ok · ", message)


func screenshot(filename: String) -> void:
	if not capture:
		return
	DirAccess.make_dir_recursive_absolute(SHOTS)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_tree().root.get_texture().get_image().save_png(SHOTS + filename + ".png")
	print("  captura · ", filename)


func key(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().process_frame
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _run() -> void:
	gm = get_tree().root.get_node("GameManager")
	audio = load("res://scripts/core/GameAudio.gd").new()
	audio.enabled = false
	add_child(audio)
	if "--handling-only" in OS.get_cmdline_user_args():
		await _check_fuga()
		get_tree().quit(1 if failures else 0)
		return
	if "--traffic-only" in OS.get_cmdline_user_args():
		await _check_traffic_motion()
		get_tree().quit(1 if failures else 0)
		return
	await _check_traffic_motion()
	print("== Generador: siempre hay un carril de paso ==")
	_check_generator_routes()
	print("== Fuga (instancia como la monta Main) ==")
	await _check_fuga()
	print("== Jugador simulado (reacción humana) ==")
	await _check_bot_player(0.4, true, true)
	print("  (informativo) jugador lento, 0.65 s de reacción y sin bocina:")
	await _check_bot_player(0.65, false, false)
	print("== Epílogo B ==")
	await _check_final_b()
	print("== Cadena completa desde Main: fuga 45 s → epílogo → créditos ==")
	await _check_main_chain()
	_check_texts()
	print("DOMINGO · FINAL B: %s" % ("OK" if failures == 0 else "%d fallos" % failures))
	get_tree().quit(1 if failures else 0)


# --- Generador ------------------------------------------------------------------------

func _check_traffic_motion() -> void:
	var fuga: Node = await _spawn_fuga()
	fuga.skip_intro()
	fuga.set_process(false)
	fuga.debug_skip_to(19.0)
	fuga.invincible = true
	fuga.vag_entered = true
	fuga.pursuit = 100.0
	fuga._lane_pick_t = 0.0
	fuga.vags[0]["x"] = 80.0
	fuga.vags[0]["y"] = fuga.lane_y(0)
	fuga.vags[0]["lane"] = 0
	var overlaps := 0
	var lane_changes := 0
	var previous_lane := 0
	for frame in 900:
		if frame % 120 == 0:
			fuga.debug_spawn_obstacle("taxi_blanco" if frame % 240 == 0 else "pumakatari", (frame / 120) as int % 3, 780.0)
			# debug helper normally creates stationary hazards; these cars are moving traffic.
			fuga.obstacles.back()["ev"]["own"] = 75.0
		fuga.run_t += 1.0 / 60.0
		fuga.speed = FugaGenerator.speed_at(fuga.run_t)
		fuga._update_obstacles()
		fuga._update_allies(1.0 / 60.0)
		fuga._update_vagonetas(1.0 / 60.0)
		if int(fuga.vags[0]["lane"]) != previous_lane:
			lane_changes += 1
			previous_lane = fuga.vags[0]["lane"]
		for v in fuga.vags:
			for o in fuga.obstacles:
				if absf(float(v["y"]) - float(o["node"].position.y)) < 35.0 and absf(float(v["x"]) - float(o["node"].position.x)) < 64.0 + float(o["ev"]["half"]):
					overlaps += 1
		if frame == 60:
			await screenshot("trafico_centrado")
		if frame % 120 == 0:
			await frames(1)
	check(overlaps == 0, "Las vagonetas nunca atraviesan taxis ni PumaKatari durante 900 pasos")
	check(lane_changes > 0, "Valdivia cambia de carril para esquivar el trafico")
	fuga.queue_free()
	await frames(2)


func _check_generator_routes() -> void:
	var seeds := [1, 7, 42, 1234, 99991]
	for s in seeds:
		for assist in [0, 2]:
			var result := _simulate(s, assist, 300.0)
			check(result["walls"] == 0, "Semilla %d (ayuda %d): nunca se bloquean los 3 carriles a la vez (%d obstáculos en 300 s)" % [s, assist, result["count"]])
			check(result["route"], "Semilla %d (ayuda %d): existe ruta alcanzable de punta a punta (cambio de carril 0.15 s)" % [s, assist])
			check(result["corridor_ok"], "Semilla %d (ayuda %d): el corredor planificado nunca queda pisado" % [s, assist])
	# Carrera real de 45 s: densidad por fase y PumaKatari presente.
	var g := FugaGenerator.new(5, 0)
	var all: Array[Dictionary] = []
	var t := 0.0
	while t < 45.0:
		all.append_array(g.update(t))
		t += 1.0 / 60.0
	var per_phase := [0, 0, 0, 0]
	var pumas := 0
	var last_tout := 0.0
	for ev in all:
		per_phase[FugaGenerator.phase_at(ev["warn_t"])] += 1
		if ev["kind"] == "pumakatari":
			pumas += 1
		last_tout = maxf(last_tout, ev["tout"])
	print("    obstáculos por fase: %s · PumaKatari: %d · último pasa en t=%.1f" % [str(per_phase.slice(1)), pumas, last_tout])
	check(per_phase[1] > 0 and per_phase[2] > 0 and per_phase[3] > 0 and g._interval(5.0) > g._interval(35.0) and FugaGenerator.speed_at(35.0) > FugaGenerator.speed_at(5.0), "Las fases aumentan velocidad y frecuencia manteniendo tráfico (%s)" % str(per_phase.slice(1)))
	check(pumas >= 1, "La fase 3 trae al menos un PumaKatari (%d)" % pumas)
	check(last_tout < 45.0, "El tráfico termina antes de la meta (%.1f s)" % last_tout)
	check(absf(FugaGenerator.distance_at(20.0) - (230.0 * 15.0 + 250.0 + 270.0 * 4.0)) < 0.01, "Distancia exacta del perfil de velocidad")


func _simulate(seed_value: int, assist: int, seconds: float) -> Dictionary:
	var g := FugaGenerator.new(seed_value, assist)
	g.cutoff = seconds - 6.0
	var all: Array[Dictionary] = []
	var corridor_samples: Array[Vector2] = []
	var t := 0.0
	while t < seconds:
		all.append_array(g.update(t))
		# Muestra el corredor ya planificado (el del pasado se olvida).
		corridor_samples.append(Vector2(t, g.corridor_lane(t)))
		g.forget_before(t)
		t += 0.1
	var dt := 0.02
	var steps := int(seconds / dt)
	var blocked: Array[PackedByteArray] = []
	for l in 3:
		var row := PackedByteArray()
		row.resize(steps)
		row.fill(0)
		blocked.append(row)
	for ev in all:
		var a := maxi(0, int(floor(ev["tin"] / dt)))
		var b := mini(steps - 1, int(ceil(ev["tout"] / dt)))
		for n in range(a, b + 1):
			blocked[ev["lane"]][n] = 1
	var walls := 0
	for n in steps:
		if blocked[0][n] and blocked[1][n] and blocked[2][n]:
			walls += 1
	var corridor_ok := true
	for sample in corridor_samples:
		var n := int(sample.x / dt)
		if n < steps and blocked[int(sample.y)][n]:
			corridor_ok = false
	# Programación dinámica: ¿se puede llegar al final sin chocar?
	var change := int(ceil(0.15 / dt))
	var reach: Array[PackedByteArray] = []
	for n in steps:
		var row := PackedByteArray()
		row.resize(3)
		row.fill(0)
		reach.append(row)
	reach[0][1] = 1
	for n in steps - 1:
		for l in 3:
			if not reach[n][l]:
				continue
			if not blocked[l][n + 1]:
				reach[n + 1][l] = 1
			for d in [-1, 1]:
				var m: int = l + d
				if m < 0 or m > 2 or n + change >= steps:
					continue
				var free := true
				for k in range(n, n + change + 1):
					if blocked[l][k] or blocked[m][k]:
						free = false
						break
				if free:
					reach[n + change][m] = 1
	var route := reach[steps - 1][0] or reach[steps - 1][1] or reach[steps - 1][2]
	return {"walls": walls, "route": route, "corridor_ok": corridor_ok, "count": all.size()}


# --- Fuga -----------------------------------------------------------------------------

func _spawn_fuga() -> Node:
	var fuga: Node = load(FUGA_SCENE).instantiate()
	fuga.set("audio", audio)
	add_child(fuga)
	await frames(2)
	return fuga


func _check_fuga() -> void:
	var fuga: Node = await _spawn_fuga()
	var retries := [0]
	var completed := [0]
	fuga.retry_requested.connect(func(): retries[0] += 1)
	fuga.stage_completed.connect(func(): completed[0] += 1)
	check(fuga.name == "DomingoFuga", "Nodo raíz con el nombre de la escena")
	check(fuga.audio == audio, "Usa el GameAudio que le asigna Main")
	check(fuga.get("player") == null, "Expone player (null: no hay jugador a pie)")
	check(fuga.state == fuga.State.INTRO, "Abre con la intro")
	await wait(1.2)
	await screenshot("01_intro")
	await wait(1.0)
	await screenshot("01b_intro_samuel")
	await key("interact")
	check(fuga.state == fuga.State.RUN, "E salta la intro")
	fuga.invincible = true
	await wait(3.8)
	await screenshot("02_fase1")
	fuga.invincible = false
	# --- Carriles con input simulado
	fuga.debug_skip_to(2.0)
	await frames(2)
	var lane0: int = fuga.lane
	await key("move_down")
	check(fuga.lane == mini(lane0 + 1, 2), "S/Abajo cambia al carril de abajo (%d → %d)" % [lane0, fuga.lane])
	await wait(0.2)
	check(absf(fuga.bus.position.y - fuga.lane_y(fuga.lane)) < 0.5, "El cambio de carril termina en 0.15 s")
	await key("move_up")
	await key("move_up")
	await wait(0.4)
	check(fuga.lane == 0, "Dos toques rápidos hacia arriba llegan al carril de arriba (buffer): %d" % fuga.lane)
	await key("move_up")
	check(fuga.lane == 0, "No se sale de la avenida")
	# --- Colisión: resta salud y da invulnerabilidad
	fuga.debug_skip_to(3.0)
	await frames(1)
	fuga.debug_spawn_obstacle("taxi_blanco", fuga.lane, FugaGenerator.PLAYER_X + 40.0)
	await frames(2)
	check(fuga.health == 2, "Un choque quita una llanta (%d)" % fuga.health)
	check(fuga.invuln > 0.9, "Tras el choque hay invulnerabilidad (%.2f s)" % fuga.invuln)
	await screenshot("04_golpe")
	fuga.debug_spawn_obstacle("auto_rojo", fuga.lane, FugaGenerator.PLAYER_X + 20.0)
	await frames(3)
	check(fuga.health == 2, "Durante la invulnerabilidad no se pierde otra llanta")
	# Obstáculo en el carril vecino: la caja de choque perdona
	fuga.invuln = 0.0
	fuga.debug_skip_to(4.0)
	fuga.debug_spawn_obstacle("taxi_radio", 1 if fuga.lane != 1 else 2, FugaGenerator.PLAYER_X)
	await frames(2)
	check(fuga.health == 2, "Un auto en el carril de al lado no choca")
	# --- Tres impactos: la fuga se reinicia sola (sin retry_requested)
	fuga.debug_skip_to(12.0)
	fuga.invuln = 0.0
	fuga.debug_spawn_obstacle("taxi_blanco", fuga.lane, FugaGenerator.PLAYER_X + 30.0)
	await frames(2)
	check(fuga.health == 1, "Segundo choque: queda una llanta")
	fuga.invuln = 0.0
	fuga.debug_spawn_obstacle("micro_azul", fuga.lane, FugaGenerator.PLAYER_X + 60.0)
	await frames(2)
	check(fuga.state == fuga.State.RESTART, "Al tercer choque la 131 pincha")
	check(fuga.run_t == 0.0 and fuga.health == 3, "La fuga vuelve a 0 s con 3 llantas (t=%.2f, llantas=%d)" % [fuga.run_t, fuga.health])
	check(fuga.obstacles.is_empty() and fuga.pursuit == 0.0, "Sin tráfico ni persecución al reiniciar")
	check(retries[0] == 0, "No pide a Main reintentar el tramo")
	check(fuga.restarts == 1 and fuga.gen.assist == 1, "Segundo intento con un poco de ayuda")
	await wait(0.4)
	await screenshot("04b_pinchazo")
	await key("interact")
	check(fuga.state == fuga.State.INTRO, "E salta el aviso y vuelve la cuenta 3-2-1")
	await wait(1.9)
	check(fuga.state == fuga.State.RUN, "La cuenta termina y arranca otra vez")
	# --- Bocina: recarga de 4 s
	fuga.debug_skip_to(8.0)
	fuga.horn_cd = 0.0
	var horns: int = fuga.horns_used
	await key("action_secondary")
	check(fuga.horns_used == horns + 1 and fuga.horn_cd > 3.9, "X toca bocina y empieza la recarga de 4 s")
	await key("action_secondary")
	check(fuga.horns_used == horns + 1, "Durante la recarga la bocina no suena")
	await wait(1.0)
	await key("action_secondary")
	check(fuga.horns_used == horns + 1, "Al segundo todavía no")
	fuga.horn_cd = 0.05
	await wait(0.15)
	fuga.pursuit = 40.0
	await key("action_secondary")
	check(fuga.horns_used == horns + 2, "Pasados los 4 s vuelve a sonar")
	check(fuga.pursuit < 40.0 and fuga.pursuit >= 30.0, "Bocina sin aliado: no penaliza (persecución %.1f)" % fuga.pursuit)
	# --- Bocina con aliado cerca: la persecución cae
	fuga.debug_skip_to(19.5)
	fuga.invincible = true
	await wait(0.3)
	fuga.pursuit = 72.0
	fuga.horn_cd = 0.0
	fuga.debug_skip_to(19.5)
	fuga.set_process(false)
	fuga.debug_spawn_obstacle("taxi_blanco", 0, FugaGenerator.PLAYER_X + 60.0)
	var ally: Dictionary = fuga.allies.back()
	fuga._update_allies(0.0)
	check(ally["marker"].in_range, "El taxi del trafico muestra X cuando esta al alcance")
	check(ally["node"] == fuga.obstacles.back()["node"], "El aliado es el mismo auto del trafico, sin duplicados")
	check(fuga.bus.position.x == 320.0, "La 131 esta centrada y deja espacio para ver perseguidores")
	var traffic_count: int = fuga.obstacles.size()
	var pursuit_before_help: float = fuga.pursuit
	var horn_key := InputEventKey.new()
	horn_key.physical_keycode = KEY_X
	horn_key.pressed = true
	check(horn_key.is_action_pressed("action_secondary"), "X fisica sigue asignada a la bocina")
	Input.parse_input_event(horn_key)
	await frames(2)
	horn_key = InputEventKey.new()
	horn_key.physical_keycode = KEY_X
	Input.parse_input_event(horn_key)
	check(ally["state"] == "active" and fuga.obstacles.size() == traffic_count, "X pide ayuda al taxi existente sin crear autos")
	check(fuga.pursuit == pursuit_before_help and fuga.block_t == 0.0, "La ayuda requiere frenar realmente al perseguidor")
	ally["node"].position.x = 100.0
	ally["source"]["ev"]["x0"] = 100.0
	ally["x"] = 100.0
	fuga.vags[0]["lane"] = 1
	fuga.vags[0]["y"] = fuga.lane_y(1)
	fuga.vags[0]["x"] = -260.0
	fuga.debug_spawn_obstacle("auto_rojo", 1, 100.0)
	check(not fuga._traffic_ally_path_clear(ally, 1), "El aliado no se cruza sobre otro auto")
	fuga._update_traffic_ally(ally, 0.4)
	check(ally["node"].position.y == fuga.lane_y(0), "El aliado espera hueco mientras sigue en su carril")
	fuga.obstacles.back()["knocked"] = true
	check(fuga._traffic_ally_path_clear(ally, 1), "Un carril despejado permite ayudar detras de la 131")
	fuga._update_traffic_ally(ally, 0.4)
	check(ally["lane"] == 1, "El mismo auto se incorpora al carril trasero")
	fuga.pursuit = 72.0
	fuga.vags[0]["x"] = -35.0
	fuga.vag_entered = true
	fuga._lane_pick_t = 99.0
	fuga._update_allies(0.0)
	fuga._update_vagonetas(1.0 / 60.0)
	check(ally["helped"] and fuga.block_t > 0.0, "El taxi hace frenar a Valdivia y da ventaja")
	check(float(fuga.vags[0]["x"]) <= 100.0 - 57.0 - 76.0, "Valdivia no atraviesa al taxi de frente")
	check(not fuga._vag_path_clear(0, Vector2(100, fuga.lane_y(0)), Vector2(100, fuga.lane_y(2)), 0.0), "El cambio de carril respeta el trafico intermedio")
	# Prueba de circulacion completa sin depender de posiciones programadas de aliados.
	var last_x: float = ally["node"].position.x
	fuga.run_t += 0.1
	fuga._update_obstacles()
	check(float(ally["node"].position.x) < last_x, "El aliado continua hacia la izquierda con el trafico")
	fuga.set_process(true)
	# --- Persecución al tope: embestida = 1 impacto
	fuga.invincible = false
	fuga.block_t = 0.0
	fuga.invuln = 0.0
	fuga.health = 3
	fuga.debug_skip_to(22.0)
	fuga._lane_pick_t = 0.0
	fuga.pursuit = 99.9
	var embestida := false
	for i in 80:
		await wait(0.05)
		if fuga.health == 2:
			embestida = true
			break
	check(embestida, "Persecución al tope: la vagoneta embiste (llantas %d)" % fuga.health)
	check(fuga.pursuit < 60.0, "Tras embestir, la vagoneta se rezaga (%.1f)" % fuga.pursuit)
	# --- Pausa
	await key("pause")
	check(fuga.paused and fuga.pause_menu != null, "Esc pausa la fuga con menú")
	var t_paused: float = fuga.run_t
	await wait(0.3)
	check(fuga.run_t == t_paused, "En pausa el tiempo no corre")
	await screenshot("07_pausa")
	await key("pause")
	check(not fuga.paused, "Esc reanuda")
	# --- Fase 3 con PumaKatari
	fuga.invincible = true
	fuga.health = 3
	fuga.debug_skip_to(31.0)
	var puma_seen := false
	for i in 400:
		await wait(0.02)
		for o in fuga.obstacles:
			if o["ev"]["kind"] == "pumakatari" and o["node"].position.x < 470.0:
				puma_seen = true
		if puma_seen:
			break
	check(puma_seen, "La fase 3 trae el PumaKatari")
	await screenshot("05_fase3_puma")
	await wait(0.6)
	await screenshot("05b_fase3")
	# --- Llegada a la radio
	fuga.debug_skip_to(43.2)
	var arrived := false
	for i in 400:
		await wait(0.02)
		if fuga.state == fuga.State.OUTRO and fuga.outro_t > fuga.BRAKE_TIME + 0.6:
			arrived = true
			break
	check(arrived, "A los 45 s frena frente a la radio")
	if fuga.radio:
		check(absf(fuga.radio.position.x - fuga.RADIO_STOP_X) < 12.0, "La radio queda junto a la 131 (x=%.0f)" % fuga.radio.position.x)
	check(fuga.lane == 0, "La 131 se arrima al carril de la radio")
	await screenshot("06_llegada_radio")
	for i in 200:
		await wait(0.05)
		if completed[0] > 0:
			break
	check(completed[0] == 1, "Al llegar emite stage_completed (con fundido)")
	check(retries[0] == 0, "Nunca emitió retry_requested")
	fuga.queue_free()
	await frames(2)


# --- Jugador simulado -----------------------------------------------------------------

## Un "jugador" que solo ve lo que se ve en pantalla (avisos y vehículos) con 0.4 s de
## retraso, se cambia al carril más despejado y toca bocina junto a los aliados.
## Mide si la fuga es justa: debe llegar a la radio sin pinchar.
func _check_bot_player(reaction: float, use_horn: bool, strict: bool) -> void:
	var wins := 0
	var total_hits := 0
	for s in [11, 23, 37]:
		var fuga: Node = await _spawn_fuga()
		fuga.seed_base = s
		fuga.restart_run()
		fuga.skip_intro()
		Engine.time_scale = 3.0
		var guard := 0
		while fuga.state != fuga.State.DONE and fuga.restarts == 0 and guard < 200000:
			if fuga.state == fuga.State.RUN:
				_bot_step(fuga, reaction, use_horn)
			await get_tree().process_frame
			guard += 1
			if fuga.state == fuga.State.OUTRO:
				break
		Engine.time_scale = 1.0
		var won: bool = fuga.restarts == 0 and fuga.state in [fuga.State.OUTRO, fuga.State.DONE]
		print("    semilla %d: %s · choques %d · persecución final %.0f" % [s, "LLEGA" if won else "PINCHA", fuga.hits_taken, fuga.pursuit])
		if won:
			wins += 1
		total_hits += fuga.hits_taken
		fuga.queue_free()
		await frames(2)
	if not strict:
		return
	check(wins == 3, "Un jugador con reacción humana llega a la radio sin pinchar (%d/3, %d choques en total)" % [wins, total_hits])


func _bot_step(fuga: Node, reaction: float, use_horn: bool) -> void:
	var now: float = fuga.run_t
	var danger := [99.0, 99.0, 99.0]
	var seen: Array = []
	for o in fuga.obstacles:
		seen.append(o["ev"])
	for ev in fuga.pending:
		seen.append(ev)
	for ev in seen:
		if ev["warn_t"] > now - reaction or ev["tout"] < now:
			continue
		danger[ev["lane"]] = minf(danger[ev["lane"]], maxf(0.0, ev["tin"] - now))
	var lane: int = fuga.lane
	if danger[lane] > 0.7 or fuga.lane_k < 1.0:
		pass
	else:
		var best := lane
		for l in 3:
			var reachable: bool = absi(l - lane) == 1 or (absi(l - lane) == 2 and danger[1] > 0.4)
			if reachable and danger[l] > danger[best] + 0.05:
				best = l
		if best != lane:
			fuga.queue_lane(signi(best - lane))
	if use_horn and fuga.horn_cd <= 0.0 and not fuga._ally_in_range().is_empty():
		fuga.honk()


# --- Epílogo --------------------------------------------------------------------------

func _check_final_b() -> void:
	gm.ending = gm.Ending.NONE
	var fin: Node = load(FINAL_B_SCENE).instantiate()
	fin.set("audio", audio)
	add_child(fin)
	var completed := [0]
	fin.stage_completed.connect(func(): completed[0] += 1)
	await frames(2)
	check(fin.name == "DomingoFinalB", "Epílogo: nodo raíz con el nombre de la escena")
	check(gm.ending == gm.Ending.B_CONTRARUTA, "Epílogo marca el Final B")
	check(fin.dialogue.active, "Cuadro 1: la radio difunde los contratos")
	await key("pause")
	check(fin.paused and is_instance_valid(fin.pause_menu), "Esc pausa el epílogo")
	var letters_before: int = fin.dialogue.body.visible_characters
	await wait(0.2)
	check(fin.dialogue.body.visible_characters == letters_before, "El texto queda detenido durante la pausa")
	await key("interact")
	check(fin.panel == fin.Cuadro.RADIO, "E durante la pausa conserva el cuadro actual")
	var menu_requests := [0]
	fin.menu_requested.connect(func(): menu_requests[0] += 1)
	for control in fin.pause_menu.get_children():
		if control is Button and control.text == "Menú principal":
			control.pressed.emit()
	check(menu_requests[0] == 1, "El botón del epílogo pide volver al menú principal")
	await key("pause")
	check(not fin.paused, "Esc reanuda el epílogo")
	await wait(1.6)
	await screenshot("08_epilogo_radio")
	var shots := {fin.Cuadro.REMATE: "09_epilogo_remate", fin.Cuadro.PISADERA: "10_epilogo_pisadera", fin.Cuadro.LEYENDA: "11_epilogo_leyenda"}
	var seen := {}
	var guard := 0
	while completed[0] == 0 and guard < 600:
		guard += 1
		var p: int = fin.panel
		if shots.has(p) and not seen.has(p):
			seen[p] = true
			await wait(2.2 if p != fin.Cuadro.LEYENDA else 1.4)
			await screenshot(shots[p])
		if fin.dialogue.active:
			check(fin.dialogue.body.get_content_height() <= fin.dialogue.body.size.y + 1, "Cabe: " + fin.dialogue.body.text.substr(0, 36))
		await key("interact")
		await wait(0.12)
	check(seen.size() == 3, "Pasa por los cuadros remate, pisadera y leyenda (%d)" % seen.size())
	check(completed[0] == 1, "Epílogo emite stage_completed")
	fin.queue_free()
	await frames(2)


# --- Cadena con Main ------------------------------------------------------------------

func _check_main_chain() -> void:
	var game: Node = load("res://scenes/core/Main.tscn").instantiate()
	get_tree().root.add_child(game)
	await frames(2)
	game.audio.enabled = false
	gm.new_game()
	gm.set_day(gm.Day.DOMINGO)
	gm.ending = gm.Ending.B_CONTRARUTA
	var stages: Array = game.DAY_STAGES[gm.Day.DOMINGO]
	var idx := -1
	for i in stages.size():
		if str(stages[i]["scene"]).ends_with("DomingoFuga.tscn"):
			idx = i
	check(idx >= 0, "Main tiene registrado DomingoFuga")
	game.day_stage_index = idx
	game._load_stage()
	await frames(2)
	var fuga: Node = game.level
	check(fuga != null and fuga.name == "DomingoFuga", "Main monta la fuga")
	check(fuga.audio == game.audio, "Main le pasa su GameAudio")
	var retries := [0]
	fuga.retry_requested.connect(func(): retries[0] += 1)
	await wait(0.2)
	fuga.skip_intro()
	fuga.invincible = true
	# Carrera completa de 45 s acelerada.
	Engine.time_scale = 8.0
	var guard := 0
	var final_t := 0.0
	while is_instance_valid(fuga) and game.level == fuga and guard < 600:
		final_t = fuga.run_t
		# Espera en tiempo real (ignora time_scale).
		await get_tree().create_timer(0.05, true, false, true).timeout
		guard += 1
	Engine.time_scale = 1.0
	check(final_t >= 45.0, "La carrera corrió los 45 s completos (%.1f)" % final_t)
	check(retries[0] == 0, "Main nunca recibió retry_requested")
	check(game.level != null and game.level.name == "DomingoFinalB", "Tras la fuga, Main monta el epílogo B")
	guard = 0
	while game.stage != game.Stage.CREDITS and guard < 500:
		await key("interact")
		await wait(0.1)
		guard += 1
	check(game.stage == game.Stage.CREDITS, "Tras el epílogo, Main muestra los créditos")
	check(gm.ending == gm.Ending.B_CONTRARUTA, "Créditos del Final B")
	await wait(0.3)
	await screenshot("12_creditos")
	game.queue_free()
	await frames(2)


# --- Textos ---------------------------------------------------------------------------

func _check_texts() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogues/domingo_fuga.json"))
	var probe := Label.new()
	probe.theme = load("res://assets/ui/game_theme.tres")
	probe.add_theme_font_size_override("font_size", 16)
	add_child(probe)
	for key_name in ["fuga_hints", "fuga_puma"]:
		for entry in data[key_name]:
			probe.text = entry["text"]
			check(probe.get_minimum_size().x <= 452.0, "Aviso cabe en la franja: %s (%d px)" % [entry["text"].substr(0, 30), probe.get_minimum_size().x])
	for key_name in ["fuga_intro", "fuga_barks_torrico", "fuga_barks_samuel", "fuga_hits", "fuga_rams", "fuga_aliados", "fuga_bocina_sola", "fuga_llegada"]:
		for entry in data[key_name]:
			probe.text = entry["text"]
			check(probe.get_minimum_size().x <= 230.0, "Globo corto: %s (%d px)" % [entry["text"], probe.get_minimum_size().x])
	probe.queue_free()
