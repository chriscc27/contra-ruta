extends Node
## SFX originales sintetizados en memoria; sin archivos ni licencias externas.

var enabled := true
var streams: Dictionary = {}

## Cues del Sábado y el Domingo (duración en s). Se sintetizan en _make_night() y se
## normalizan al mismo pico; el volumen relativo se ajusta en NIGHT_DB.
const NIGHT_CUES := {
	"flashlight": 0.12, "buzz": 0.7, "spark": 0.42, "cut": 0.26, "alarm_bell": 0.9,
	"clang": 0.55,
	"bark": 0.5, "growl": 0.9, "chew": 0.7, "decoy_ring": 0.95, "throw": 0.32,
	"dial_click": 0.05, "dial_thunk": 0.16, "vault_open": 1.7, "guard_alert": 0.38,
	"guard_curious": 0.42, "metal_door": 1.0, "siren": 1.5, "engine": 1.6, "crash": 1.0,
	"tire_screech": 0.85, "applause": 2.2, "radio_static": 0.9, "heartbeat": 0.9, "success": 0.9,
}
const NIGHT_DB := {
	"flashlight": -14.0, "buzz": -15.0, "spark": -13.0, "cut": -12.0, "alarm_bell": -14.0,
	"clang": -10.0,
	"bark": -10.0, "growl": -11.0, "chew": -13.0, "decoy_ring": -15.0, "throw": -14.0,
	"dial_click": -15.0, "dial_thunk": -11.0, "vault_open": -10.0, "guard_alert": -13.0,
	"guard_curious": -13.0, "metal_door": -11.0, "siren": -16.0, "engine": -11.0, "crash": -10.0,
	"tire_screech": -15.0, "applause": -12.0, "radio_static": -17.0, "heartbeat": -7.0, "success": -12.0,
}
var _ns := 1
var _active_alarm: AudioStreamPlayer = null
var _active_activity_player: AudioStreamPlayer = null
var _active_music_player: AudioStreamPlayer = null
var _music_fade_tween: Tween = null
var _current_music_path: String = ""
var _current_music_base_db: float = -15.0


func _ready() -> void:
	if not GameManager.settings_changed.is_connected(_on_settings_changed):
		GameManager.settings_changed.connect(_on_settings_changed)


func _on_settings_changed() -> void:
	if is_instance_valid(_active_music_player) and _active_music_player.playing:
		if is_instance_valid(_music_fade_tween) and _music_fade_tween.is_running():
			return
		_active_music_player.volume_db = GameManager.get_music_db(_current_music_base_db)


## Reproduce una pista musical de fondo en bucle, con fundido suave y volumen no invasivo.
## Si la misma pista ya está sonando, mantiene la reproducción sin reiniciarla.
func play_music(path: String, fade_in_sec: float = 0.8, base_db: float = -15.0) -> void:
	if path.is_empty():
		stop_music(fade_in_sec)
		return
	if not enabled or DisplayServer.get_name() == "headless":
		return
	_current_music_base_db = base_db
	if is_instance_valid(_active_music_player) and _active_music_player.playing and _current_music_path == path:
		_active_music_player.volume_db = GameManager.get_music_db(_current_music_base_db)
		return

	if is_instance_valid(_active_music_player):
		var old_player := _active_music_player
		_active_music_player = null
		if old_player.playing:
			var tw_out := create_tween()
			tw_out.tween_property(old_player, "volume_db", -80.0, maxf(0.3, fade_in_sec * 0.6)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw_out.tween_callback(func():
				if is_instance_valid(old_player):
					old_player.stop()
					old_player.queue_free()
			)
		else:
			old_player.stop()
			old_player.queue_free()

	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if stream == null:
		push_warning("No se pudo cargar la música: " + path)
		return

	if stream is AudioStreamMP3:
		stream.loop = true

	var player := AudioStreamPlayer.new()
	player.name = "LevelBGMPlayer"
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.stream = stream
	player.volume_db = -80.0
	add_child(player)
	_active_music_player = player
	_current_music_path = path

	player.finished.connect(func():
		if is_instance_valid(player) and _active_music_player == player and enabled and not GameManager.audio_muted:
			player.play()
	)
	player.play()

	var target_db := GameManager.get_music_db(_current_music_base_db)
	if fade_in_sec > 0.05:
		if is_instance_valid(_music_fade_tween):
			_music_fade_tween.kill()
		_music_fade_tween = create_tween()
		_music_fade_tween.tween_property(player, "volume_db", target_db, fade_in_sec).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		player.volume_db = target_db


## Detiene la música de fondo con un fade-out suave.
func stop_music(fade_duration: float = 0.6) -> void:
	_current_music_path = ""
	if is_instance_valid(_music_fade_tween):
		_music_fade_tween.kill()
		_music_fade_tween = null
	if not is_instance_valid(_active_music_player):
		_active_music_player = null
		return
	var p := _active_music_player
	_active_music_player = null
	if not is_instance_valid(p) or not p.playing or fade_duration <= 0.05:
		if is_instance_valid(p):
			p.stop()
			p.queue_free()
		return
	var tw := create_tween()
	tw.tween_property(p, "volume_db", -80.0, fade_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if is_instance_valid(p):
			p.stop()
			p.queue_free()
	)


func get_current_music_path() -> String:
	return _current_music_path


## Detiene cualquier sonido de actividad o interacción en curso (té, viento, puerta, etc.)
## de forma suave o inmediata para que no se mezcle con diálogos posteriores ni otras actividades.
func stop_activity_audio(fade_duration: float = 0.25) -> void:
	if not is_instance_valid(_active_activity_player):
		_active_activity_player = null
		return
	var p := _active_activity_player
	_active_activity_player = null
	if not is_instance_valid(p) or not p.playing:
		if is_instance_valid(p):
			p.queue_free()
		return
	if fade_duration <= 0.02:
		p.stop()
		p.queue_free()
		return
	var tw := create_tween()
	tw.tween_property(p, "volume_db", -80.0, fade_duration).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(func():
		if is_instance_valid(p):
			p.stop()
			p.queue_free()
	)


## Reproduce la alarma matutina (alarma.mp3) al despertar y abrir los ojos.
func play_alarm_morning(volume_offset_db: float = 0.0) -> AudioStreamPlayer:
	stop_alarm_morning()
	if not enabled or GameManager.audio_muted:
		return null
	var path := "res://assets/audio/sfx/alarma.mp3"
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if not stream:
		if not streams.has("alarm_clock"):
			streams["alarm_clock"] = _make("alarm_clock")
		stream = streams["alarm_clock"]
	_active_alarm = AudioStreamPlayer.new()
	_active_alarm.stream = stream
	_active_alarm.volume_db = GameManager.get_sfx_db(-7.0 + volume_offset_db)
	add_child(_active_alarm)
	_active_alarm.play()
	return _active_alarm


## Apaga la alarma matutina cuando Sam se levanta de la cama.
func stop_alarm_morning() -> void:
	if is_instance_valid(_active_alarm):
		_active_alarm.stop()
		_active_alarm.queue_free()
		_active_alarm = null


## Reproduce el golpe de llamada a la puerta del día lunes (TOCANDO PUERTA SONIDO.mp3).
func play_door_knock_lunes(volume_offset_db: float = 0.0) -> void:
	stop_activity_audio(0.0)
	if not enabled or GameManager.audio_muted:
		return
	var path := "res://assets/audio/sfx/TOCANDO PUERTA SONIDO.mp3"
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if not stream:
		play("knock", 0.0, volume_offset_db)
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = GameManager.get_sfx_db(-3.0 + volume_offset_db)
	add_child(player)
	_active_activity_player = player
	player.finished.connect(func():
		if _active_activity_player == player:
			_active_activity_player = null
		player.queue_free()
	)
	player.play()


## Reproduce el sonido de Sam bebiendo té caliente (sonido de alguien bebiendo.mp3).
func play_tea_drinking(volume_offset_db: float = 0.0) -> void:
	stop_activity_audio(0.0)
	if not enabled or GameManager.audio_muted:
		return
	var path := "res://assets/audio/sfx/sonido de alguien bebiendo.mp3"
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if not stream:
		play("tea_sip", 0.05, volume_offset_db)
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = GameManager.get_sfx_db(-5.0 + volume_offset_db)
	add_child(player)
	_active_activity_player = player
	player.finished.connect(func():
		if _active_activity_player == player:
			_active_activity_player = null
		player.queue_free()
	)
	player.play()


## Reproduce el viento paceño al interactuar con la ventana (sonido de VIENTO.mp3).
func play_window_wind(volume_offset_db: float = 0.0) -> void:
	stop_activity_audio(0.0)
	if not enabled or GameManager.audio_muted:
		return
	var path := "res://assets/audio/sfx/sonido de VIENTO.mp3"
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if not stream:
		play("night_breeze", 0.0, volume_offset_db)
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = GameManager.get_sfx_db(-6.0 + volume_offset_db)
	add_child(player)
	_active_activity_player = player
	player.finished.connect(func():
		if _active_activity_player == player:
			_active_activity_player = null
		player.queue_free()
	)
	player.play()


func play(cue: String, pitch_jitter: float = 0.0, volume_offset_db: float = 0.0) -> void:
	if not enabled or GameManager.audio_muted:
		return
	if cue == "tea_sip":
		play_tea_drinking(volume_offset_db)
		return
	elif cue == "night_breeze":
		play_window_wind(volume_offset_db)
		return
	elif not streams.has(cue):
		streams[cue] = _make(cue)
	var player := AudioStreamPlayer.new()
	player.stream = streams[cue]
	var base_db := -12.0
	match cue:
		"blip":
			base_db = -19.0
		"footstep":
			base_db = -21.0
		"night_breeze":
			base_db = -8.0
		"tea_sip":
			base_db = -6.0
		"ceramic", "wood_tap", "notebook", "door_locked", "coffee_pour", "paper_fold", "water_splash", "yawn", "camera_shutter", "water_faucet":
			base_db = -14.0
		"radio_tune":
			base_db = -16.0
		"alarm_clock":
			base_db = -13.0
		"bell_counter":
			base_db = -13.0
	if NIGHT_DB.has(cue):
		base_db = NIGHT_DB[cue]
	player.volume_db = GameManager.get_sfx_db(base_db + volume_offset_db)
	if pitch_jitter > 0.0:
		player.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _make(cue: String) -> AudioStreamWAV:
	if NIGHT_CUES.has(cue):
		return _make_night(cue, NIGHT_CUES[cue])
	var duration := 0.065
	var frequency := 240.0
	match cue:
		"knock":
			duration = 0.65
			frequency = 110.0
		"alarm":
			duration = 1.3
			frequency = 880.0
		"bus":
			duration = 1.4
			frequency = 62.0
		"voice":
			duration = 0.22
			frequency = 390.0
		"whistle":
			duration = 0.3
			frequency = 1700.0
		"door":
			duration = 0.95
			frequency = 145.0
		"clink":
			duration = 0.16
			frequency = 2650.0
		"coin":
			duration = 0.28
			frequency = 1320.0
		"horn":
			duration = 0.5
			frequency = 420.0
		"stamp":
			duration = 0.25
			frequency = 90.0
		"board":
			duration = 0.18
			frequency = 660.0
		"door_close":
			duration = 0.19
			frequency = 95.0
		"door_locked":
			duration = 0.25
			frequency = 330.0
		"paper":
			duration = 0.22
			frequency = 680.0
		"cloth":
			duration = 0.18
			frequency = 310.0
		"sleep_chime":
			duration = 0.95
			frequency = 440.0
		"footstep":
			duration = 0.055
			frequency = 105.0
		"ceramic":
			duration = 0.16
			frequency = 1340.0
		"wood_tap":
			duration = 0.10
			frequency = 245.0
		"notebook":
			duration = 0.20
			frequency = 460.0
		"bed_tuck":
			duration = 0.44
			frequency = 105.0
		"switch":
			duration = 0.09
			frequency = 2100.0
		"night_breeze":
			duration = 1.25
			frequency = 4150.0
		"coffee_pour":
			duration = 0.42
			frequency = 340.0
		"bell_counter":
			duration = 0.34
			frequency = 1860.0
		"paper_fold":
			duration = 0.16
			frequency = 920.0
		"radio_tune":
			duration = 0.68
			frequency = 440.0
		"water_splash":
			duration = 0.45
			frequency = 280.0
		"tea_sip":
			duration = 0.38
			frequency = 1200.0
		"alarm_clock":
			duration = 0.85
			frequency = 1760.0
		"yawn":
			duration = 0.55
			frequency = 210.0
		"camera_shutter":
			duration = 0.18
			frequency = 2800.0
		"water_faucet":
			duration = 1.10
			frequency = 450.0
	var bytes := PackedByteArray()
	var noise_state := 13791
	var breeze_lp := 0.0
	var sleep_notes := PackedFloat32Array([523.25, 440.0, 329.63])
	for n in int(22050 * duration):
		var t := float(n) / 22050.0
		var envelope := pow(1.0 - t / duration, 2)
		if cue == "knock":
			envelope = exp(-fmod(t, 0.21) * 50.0)
		var sample := sin(TAU * frequency * t) * envelope * 0.6
		if cue == "paper":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var white := (float(noise_state % 2000) / 1000.0) - 1.0
			var pulse := pow(sin(PI * clampf(t / duration, 0.0, 1.0)), 0.7)
			sample = (white * 0.35 + sin(TAU * (frequency + 220.0 * sin(TAU * 9.0 * t)) * t) * 0.12) * pulse * envelope * 0.7
		elif cue == "cloth":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var rustle := (float(noise_state % 2000) / 1000.0) - 1.0
			sample = (rustle * 0.24 + sin(TAU * (240.0 + t * 180.0) * t) * 0.18) * sin(PI * clampf(t / duration, 0.0, 1.0)) * 0.55
		elif cue == "footstep":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var grain := (float(noise_state % 2000) / 1000.0) - 1.0
			var f_step := 105.0 * exp(-t * 24.0) + 52.0
			sample = (sin(TAU * f_step * t) * 0.55 + grain * 0.18 * exp(-t * 85.0)) * exp(-t * 48.0)
		elif cue == "door_close":
			var thud_env := exp(-t * 28.0)
			var latch := 0.0
			if t >= 0.045 and t <= 0.09:
				latch = sin(TAU * 620.0 * (t - 0.045)) * exp(-(t - 0.045) * 95.0) * 0.45
			sample = sin(TAU * (92.0 - 160.0 * t) * t) * thud_env * 0.65 + latch
		elif cue == "door_locked":
			var b1 := exp(-t * 58.0) if t < 0.09 else 0.0
			var b2 := exp(-(t - 0.12) * 58.0) if t >= 0.12 else 0.0
			var metallic := sin(TAU * 330.0 * t) * 0.5 + sin(TAU * 525.0 * t) * 0.35
			sample = metallic * (b1 + b2 * 0.85) * 0.65
		elif cue == "ceramic":
			var ring := sin(TAU * 1340.0 * t) * 0.52 + sin(TAU * 2080.0 * t) * 0.32
			sample = ring * exp(-t * 26.0) * 0.65
		elif cue == "wood_tap":
			var tap_f := 245.0 * (1.0 - minf(1.0, t * 4.0) * 0.35)
			sample = (sin(TAU * tap_f * t) * 0.65 + sin(TAU * tap_f * 2.1 * t) * 0.2) * exp(-t * 38.0)
		elif cue == "notebook":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var page := (float(noise_state % 2000) / 1000.0) - 1.0
			var flip_env := sin(PI * clampf(t / duration, 0.0, 1.0))
			var thump := sin(TAU * 185.0 * t) * exp(-t * 42.0) * 0.35
			sample = (page * 0.25 * flip_env + thump) * 0.75
		elif cue == "bed_tuck":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var wool := (float(noise_state % 2000) / 1000.0) - 1.0
			var tuck_env := sin(PI * clampf(t / duration, 0.0, 1.0))
			var spring := sin(TAU * (102.0 - 24.0 * tuck_env) * t) * exp(-t * 6.5) * 0.32
			sample = (wool * 0.22 * tuck_env + spring) * 0.72
		elif cue == "switch":
			var snap := 0.0
			if t < 0.02:
				snap = sin(TAU * 2100.0 * t) * exp(-t * 140.0) * 0.65
			elif t >= 0.025 and t < 0.065:
				snap = sin(TAU * 580.0 * (t - 0.025)) * exp(-(t - 0.025) * 110.0) * 0.55
			sample = snap
		elif cue == "night_breeze":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var air := (float(noise_state % 2000) / 1000.0) - 1.0
			breeze_lp = lerpf(breeze_lp, air, 0.08)
			var air_env := sin(PI * clampf(t / duration, 0.0, 1.0))
			var c1 := 1.0 if (t > 0.22 and t < 0.36) else 0.0
			var c2 := 1.0 if (t > 0.68 and t < 0.84) else 0.0
			var cricket := sin(TAU * 4150.0 * t) * maxf(0.0, sin(TAU * 24.0 * t)) * (c1 + c2 * 0.8) * 0.14
			sample = (breeze_lp * 0.35 * air_env + cricket) * 0.65
		elif cue == "sleep_chime":
			var step_t := fmod(t, 0.28)
			var note_idx := clampi(int(t / 0.28), 0, 2)
			var note_env := exp(-step_t * 5.2)
			sample = (sin(TAU * sleep_notes[note_idx] * t) * 0.42 + sin(TAU * sleep_notes[note_idx] * 0.5 * t) * 0.16) * note_env * clampf(1.0 - t / duration, 0.0, 1.0)
		elif cue == "alarm":
			var cycle := fmod(t, 0.32)
			var beep_on := (cycle < 0.1) or (cycle >= 0.14 and cycle < 0.24)
			var env_alarm := 0.35 if beep_on else 0.0
			sample = (sin(TAU * frequency * t) * 0.7 + sin(TAU * frequency * 1.5 * t) * 0.3) * env_alarm
		elif cue == "bus":
			sample = (sin(TAU * (frequency + t * 22.0) * t) + sin(TAU * 91 * t) * 0.3) * envelope * 0.4
		elif cue == "door":
			var click := 0.0
			if t < 0.05:
				click = sin(TAU * 540.0 * t) * exp(-t * 90.0) * 0.6
			var creak_freq := 145.0 + 105.0 * (t / duration) + 28.0 * sin(TAU * 13.0 * t)
			var creak_env := pow(sin(PI * (t / duration)), 1.4)
			var creak := (sin(TAU * creak_freq * t) * 0.5 + sin(TAU * creak_freq * 2.02 * t) * 0.25 + sin(TAU * creak_freq * 3.03 * t) * 0.15) * creak_env * 0.65
			var thud := 0.0
			if t > 0.75:
				thud = sin(TAU * 85.0 * (t - 0.75)) * exp(-(t - 0.75) * 35.0) * 0.3
			sample = click + creak + thud
		if cue == "clink":
			# Dos llaves que chocan: parciales metálicas inarmónicas.
			sample = (sin(TAU * frequency * t) + sin(TAU * frequency * 1.47 * t) * 0.6 + sin(TAU * frequency * 2.31 * t) * 0.3) * exp(-t * 38.0) * 0.35
			if t > 0.07:
				sample += sin(TAU * frequency * 1.12 * (t - 0.07)) * exp(-(t - 0.07) * 45.0) * 0.25
		if cue == "coin":
			var f := frequency if t < 0.08 else frequency * 1.5
			sample = (sin(TAU * f * t) * 0.6 + sin(TAU * f * 2.0 * t) * 0.15) * exp(-t * 9.0) * 0.55
		if cue == "horn":
			var on := fmod(t, 0.25) < 0.18
			sample = (sin(TAU * frequency * t) * 0.5 + sin(TAU * frequency * 1.26 * t) * 0.35 + sin(TAU * frequency * 2.0 * t) * 0.15) * (0.4 if on else 0.0)
		if cue == "stamp":
			sample = (sin(TAU * frequency * t) * 0.8 + (randf() * 2.0 - 1.0) * 0.25) * exp(-t * 22.0)
		if cue == "board":
			sample = (sin(TAU * (frequency + t * 900.0) * t)) * envelope * 0.45
		elif cue == "coffee_pour":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var froth := (float(noise_state % 2000) / 1000.0) - 1.0
			breeze_lp = lerpf(breeze_lp, froth, 0.22)
			var rise := frequency + t * 260.0 + 35.0 * sin(TAU * 18.0 * t)
			var env_p := sin(PI * clampf(t / duration, 0.0, 1.0))
			sample = (breeze_lp * 0.45 + sin(TAU * rise * t) * 0.22) * env_p * 0.65
		elif cue == "bell_counter":
			var ding := sin(TAU * frequency * t) * 0.55 + sin(TAU * frequency * 1.98 * t) * 0.25 + sin(TAU * frequency * 2.94 * t) * 0.12
			sample = ding * exp(-t * 11.5) * 0.65
		elif cue == "paper_fold":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var crinkle := (float(noise_state % 2000) / 1000.0) - 1.0
			var fold_env := sin(PI * clampf(t / duration, 0.0, 1.0))
			sample = (crinkle * 0.42 + sin(TAU * (frequency - t * 380.0) * t) * 0.14) * fold_env * 0.65
		elif cue == "radio_tune":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var static_noise := (float(noise_state % 2000) / 1000.0) - 1.0
			var dial_sweep := sin(TAU * (300.0 + 800.0 * sin(t * 14.0)) * t) * 0.22
			var voice_harm := 0.0
			if t > 0.32:
				voice_harm = (sin(TAU * 440.0 * t) * 0.3 + sin(TAU * 554.37 * t) * 0.2 + sin(TAU * 659.25 * t) * 0.15) * minf(1.0, (t - 0.32) * 6.0)
			var env_rad := sin(PI * clampf(t / duration, 0.0, 1.0))
			sample = (static_noise * 0.28 + dial_sweep + voice_harm) * env_rad * 0.65
		elif cue == "water_splash":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var water_noise := (float(noise_state % 2000) / 1000.0) - 1.0
			breeze_lp = lerpf(breeze_lp, water_noise, 0.35)
			var drop := sin(TAU * (320.0 + 180.0 * sin(TAU * 12.0 * t)) * t) * exp(-t * 18.0) * 0.4
			var env_w := sin(PI * clampf(t / duration, 0.0, 1.0))
			sample = (breeze_lp * 0.45 * env_w + drop) * 0.75
		elif cue == "tea_sip":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var sip_noise := (float(noise_state % 2000) / 1000.0) - 1.0
			breeze_lp = lerpf(breeze_lp, sip_noise, 0.15)
			var sip_env := sin(PI * clampf(t / 0.26, 0.0, 1.0)) if t < 0.26 else 0.0
			var cup_clink := 0.0
			if t >= 0.26:
				cup_clink = sin(TAU * 1280.0 * (t - 0.26)) * exp(-(t - 0.26) * 45.0) * 0.45
			sample = (breeze_lp * 0.32 * sip_env + cup_clink) * 0.7
		elif cue == "alarm_clock":
			var ring_pulse := fmod(t, 0.045) < 0.024
			var alt_freq := 1760.0 if fmod(t, 0.09) < 0.045 else 2093.0
			var bell := (sin(TAU * alt_freq * t) * 0.6 + sin(TAU * alt_freq * 1.5 * t) * 0.25) * (0.55 if ring_pulse else 0.08)
			var env_a := clampf(1.0 - t / duration, 0.0, 1.0)
			sample = bell * env_a
		elif cue == "yawn":
			var pitch := 260.0 * exp(-t * 2.5) + 95.0
			var breath_env := sin(PI * clampf(t / duration, 0.0, 1.0))
			sample = (sin(TAU * pitch * t) * 0.35 + sin(TAU * pitch * 1.5 * t) * 0.15) * breath_env * 0.65
		elif cue == "camera_shutter":
			var c1 := exp(-t * 110.0) * sin(TAU * 2800.0 * t) * 0.65 if t < 0.035 else 0.0
			var c2 := exp(-(t - 0.065) * 85.0) * sin(TAU * 1650.0 * (t - 0.065)) * 0.55 if t >= 0.065 and t < 0.11 else 0.0
			var c3 := exp(-(t - 0.11) * 60.0) * sin(TAU * 880.0 * (t - 0.11)) * 0.4 if t >= 0.11 else 0.0
			sample = c1 + c2 + c3
		elif cue == "water_faucet":
			noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
			var w_noise := (float(noise_state % 2000) / 1000.0) - 1.0
			breeze_lp = lerpf(breeze_lp, w_noise, 0.28)
			var stream_tone := sin(TAU * (380.0 + 45.0 * sin(TAU * 7.5 * t)) * t) * 0.16
			var gurgle := sin(TAU * (140.0 + 25.0 * sin(TAU * 11.0 * t)) * t) * 0.12
			var stream_env := sin(PI * clampf(t / duration, 0.0, 1.0))
			sample = (breeze_lp * 0.48 + stream_tone + gurgle) * stream_env * 0.72
		var pcm := clampi(int(sample * 32767.0), -32768, 32767) & 0xffff
		bytes.append(pcm & 0xff)
		bytes.append((pcm >> 8) & 0xff)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.data = bytes
	return stream


# --- Cues del Sábado y el Domingo ---------------------------------------------

func _rnd() -> float:
	_ns = (_ns * 1103515245 + 12345) & 0x7fffffff
	return float(_ns % 20000) / 10000.0 - 1.0


func _rnd01() -> float:
	return (_rnd() + 1.0) * 0.5


## Muestras crudas de un cue nocturno (sin normalizar). Expuesto para los tests.
func night_samples(cue: String) -> PackedFloat32Array:
	var duration: float = NIGHT_CUES.get(cue, 0.2)
	var rate := 22050
	var count := int(rate * duration)
	var out := PackedFloat32Array()
	out.resize(count)
	_ns = 7919 + absi(cue.hash()) % 100000
	var phase := 0.0
	var phase2 := 0.0
	var lp := 0.0
	var lp2 := 0.0
	var pop := 0.0
	var tinkle_f := 0.0
	var tinkle_t := -1.0
	var clap := 0.0
	for i in count:
		var t := float(i) / rate
		var u := t / duration
		var white := _rnd()
		var s := 0.0
		match cue:
			"flashlight":
				for k in 2:
					var t0 := 0.0 if k == 0 else 0.055
					if t >= t0:
						var dt := t - t0
						s += (white * 0.6 + sin(TAU * (1800.0 + 600.0 * k) * dt) * 0.4) * exp(-dt * 380.0) * (1.0 if k == 0 else 0.75)
				if t >= 0.055:
					s += sin(TAU * 3200.0 * (t - 0.055)) * exp(-(t - 0.055) * 45.0) * 0.12
			"buzz":
				phase += TAU * 100.0 / rate
				var sq := 1.0 if sin(phase) >= 0.0 else -1.0
				s = (sq * 0.3 + sin(phase * 2.0) * 0.25 + sin(phase * 3.0) * 0.15) * (0.7 + 0.3 * sin(TAU * 7.0 * t))
				if _rnd01() > 0.985:
					s += white * 0.9
				s *= minf(1.0, t / 0.03) * minf(1.0, (duration - t) / 0.08)
			"spark":
				if _rnd01() < 0.05 * exp(-t * 5.0):
					pop = 0.5 + 0.5 * _rnd01()
				pop *= 0.982
				s = white * pop
				if t < 0.1:
					phase += TAU * (3200.0 - t * 9000.0) / rate
					s += sin(phase) * exp(-t * 30.0) * 0.45
			"cut":
				lp = lerpf(lp, white, 0.18)
				if t < 0.11:
					s = lp * 0.5 * (t / 0.11)
				else:
					var dt := t - 0.11
					s = (sin(TAU * 3100.0 * dt) * 0.5 + sin(TAU * 4700.0 * dt) * 0.3 + white * 0.5) * exp(-dt * 90.0)
					s += sin(TAU * 1800.0 * dt) * exp(-dt * 40.0) * 0.22
			"alarm_bell":
				var strike := exp(-fmod(t, 1.0 / 22.0) * 60.0)
				var tone := sin(TAU * 1250.0 * t) * 0.6 + sin(TAU * 2930.0 * t) * 0.3 + sin(TAU * 4100.0 * t) * 0.15
				s = tone * (0.3 + 0.7 * strike)
				if t > 0.75:
					s *= exp(-(t - 0.75) * 25.0)
			"clang":
				# Estruendo metálico de calamina / chatarra pisada
				var impact := exp(-t * 22.0)
				var clatter := (sin(TAU * 190.0 * t) * 0.45 + sin(TAU * 680.0 * t) * 0.35 + sin(TAU * 1340.0 * t) * 0.25)
				var rattle := white * exp(-t * 26.0) * (0.6 + 0.4 * sin(TAU * 85.0 * t))
				var ring := (sin(TAU * 940.0 * t) * 0.4 + sin(TAU * 2200.0 * t) * 0.2) * exp(-t * 8.0)
				s = (impact * clatter + rattle * 0.5 + ring * 0.35)
			"bark":
				for k in 2:
					var t0 := 0.0 if k == 0 else 0.24
					var dt := t - t0
					if dt >= 0.0 and dt < 0.2:
						var f := (520.0 - 40.0 * k) * (1.0 - dt * 2.2)
						var env := (1.0 - exp(-dt * 400.0)) * exp(-dt * 16.0) * (1.0 if k == 0 else 0.85)
						phase += TAU * f / rate
						s += (sin(phase) * 0.6 + sin(phase * 2.0) * 0.3 + white * 0.35) * env * (0.8 + 0.2 * sin(TAU * 90.0 * t))
			"growl":
				phase += TAU * (85.0 + 10.0 * sin(TAU * 3.0 * t)) / rate
				lp = lerpf(lp, white, 0.05)
				s = (sin(phase) * 0.5 + sin(phase * 2.02) * 0.3 + sin(phase * 3.1) * 0.2) * (0.55 + 0.45 * absf(lp) * 4.0)
				s *= minf(1.0, t / 0.12) * minf(1.0, (duration - t) / 0.15)
			"chew":
				lp = lerpf(lp, white, 0.25)
				for t0 in [0.0, 0.22, 0.45]:
					var dt: float = t - t0
					if dt >= 0.0:
						s += lp * exp(-dt * 28.0) * 0.9 + sin(TAU * 700.0 * dt) * exp(-dt * 120.0) * 0.3
			"decoy_ring":
				var strike2 := exp(-fmod(t, 1.0 / 18.0) * 45.0)
				var tone2 := sin(TAU * 2650.0 * t) * 0.5 + sin(TAU * 3970.0 * t) * 0.3 + sin(TAU * 5300.0 * t) * 0.15
				s = tone2 * (0.2 + 0.8 * strike2) * minf(1.0, (duration - t) / 0.1)
			"throw":
				var a := 0.05 + 0.4 * sin(PI * u)
				lp = lerpf(lp, white, a)
				lp2 = lerpf(lp2, lp, 0.05)
				s = (lp - lp2) * pow(sin(PI * u), 1.5) * 1.8
			"dial_click":
				s = (sin(TAU * 2400.0 * t) * 0.6 + white * 0.4) * exp(-t * 180.0)
			"dial_thunk":
				s = sin(TAU * 150.0 * t) * exp(-t * 35.0) * 0.7 + sin(TAU * 310.0 * t) * exp(-t * 55.0) * 0.4
				s += (white * 0.3 + sin(TAU * 900.0 * t) * 0.3) * exp(-t * 200.0)
			"vault_open":
				if t < 0.1:
					s += sin(TAU * 120.0 * t) * exp(-t * 30.0) * 0.8
				if t >= 0.12 and t < 0.7:
					var dt := fmod(t - 0.12, 0.07)
					s += sin(TAU * 1500.0 * dt) * exp(-dt * 160.0) * 0.5 + white * exp(-dt * 300.0) * 0.3
				if t >= 0.75:
					var dt := t - 0.75
					s += sin(TAU * 90.0 * dt) * exp(-dt * 12.0) * 0.8 + white * exp(-dt * 60.0) * 0.4
				if t >= 0.85:
					var k2 := (t - 0.85) / (duration - 0.85)
					phase += TAU * (70.0 + 50.0 * k2 + 6.0 * sin(TAU * 11.0 * t)) / rate
					s += (sin(phase) * 0.5 + sin(phase * 2.03) * 0.3 + sin(phase * 3.07) * 0.2) * sin(PI * k2) * 0.45
			"guard_alert":
				var f2 := 740.0 if t < 0.13 else 1110.0
				var on := t < 0.12 or (t >= 0.14 and t < 0.36)
				phase += TAU * f2 / rate
				s = tanh(sin(phase) * 3.0) * (0.5 if on else 0.0) * minf(1.0, (duration - t) / 0.05)
			"guard_curious":
				phase += TAU * (420.0 + 300.0 * u + 12.0 * sin(TAU * 6.0 * t)) / rate
				s = (sin(phase) * 0.7 + sin(phase * 2.0) * 0.15) * pow(sin(PI * u), 0.6)
			"metal_door":
				var partials := [[180.0, 0.5, 4.0], [412.0, 0.4, 6.0], [763.0, 0.3, 8.0], [1131.0, 0.2, 11.0], [1620.0, 0.12, 15.0]]
				for p in partials:
					s += sin(TAU * p[0] * t) * p[1] * exp(-t * p[2])
				s += white * exp(-t * 50.0) * 0.5 + sin(TAU * 60.0 * t) * exp(-t * 12.0) * 0.5
			"siren":
				phase += TAU * (820.0 + 260.0 * sin(TAU * t / 1.5 - PI / 2.0)) / rate
				lp = lerpf(lp, sin(phase) * 0.6 + sin(phase * 2.0) * 0.2, 0.3)
				s = lp * (0.85 + 0.15 * sin(TAU * 9.0 * t)) * minf(1.0, t / 0.15) * minf(1.0, (duration - t) / 0.15)
			"engine":
				var f0 := 38.0 + 26.0 * smoothstep(0.2, 1.0, u)
				phase += TAU * f0 / rate
				var saw := fmod(phase / TAU, 1.0) * 2.0 - 1.0
				lp2 = lerpf(lp2, white, 0.08)
				var raw := saw * 0.4 + sin(phase * 0.5) * 0.3 + lp2 * 0.6 * (0.7 + 0.3 * sin(phase * 2.0))
				lp = lerpf(lp, raw, 0.2)
				s = lp * minf(1.0, t / 0.1) * minf(1.0, (duration - t) / 0.2)
			"crash":
				lp = lerpf(lp, white, 0.5)
				s = lp * exp(-t * 5.0) * 0.8
				for p in [[220.0, 0.25], [507.0, 0.2], [1033.0, 0.15], [1789.0, 0.1], [2741.0, 0.08]]:
					s += sin(TAU * p[0] * t) * p[1] * exp(-t * 7.0)
				if t > 0.1 and _rnd01() > 0.9993:
					tinkle_f = 3000.0 + 3000.0 * _rnd01()
					tinkle_t = t
				if tinkle_t >= 0.0:
					s += sin(TAU * tinkle_f * (t - tinkle_t)) * exp(-(t - tinkle_t) * 25.0) * 0.2
			"tire_screech":
				phase += TAU * (1900.0 + 300.0 * sin(TAU * 5.0 * t) + 120.0 * white) / rate
				s = (sin(phase) * 0.5 + sin(phase * 1.5) * 0.2 + white * 0.25) * (0.75 + 0.25 * sin(TAU * 31.0 * t))
				s *= minf(1.0, t / 0.05) * minf(1.0, (duration - t) / 0.2)
			"applause":
				if _rnd01() < 60.0 / rate:
					clap = maxf(clap, 0.4 + 0.6 * _rnd01())
				clap *= 0.982
				lp = lerpf(lp, white, 0.6)
				lp2 = lerpf(lp2, lp, 0.08)
				s = ((lp - lp2) * clap * 1.4 + white * 0.08) * minf(1.0, t / 0.3) * minf(1.0, (duration - t) / 0.5)
			"radio_static":
				lp = lerpf(lp, white, 0.45)
				lp2 = lerpf(lp2, lp, 0.1)
				s = (lp - lp2) * 0.9 * (0.7 + 0.3 * sin(TAU * 13.0 * t))
				if _rnd01() > 0.992:
					s += white * 0.8
				phase += TAU * (1200.0 + 900.0 * sin(TAU * 1.1 * t)) / rate
				s += sin(phase) * 0.12
			"heartbeat":
				for b in [[0.0, 58.0, 1.0], [0.24, 50.0, 0.7]]:
					var dt: float = t - b[0]
					if dt >= 0.0:
						s += (sin(TAU * b[1] * dt) + sin(TAU * b[1] * 2.0 * dt) * 0.25) * exp(-dt * 22.0) * (1.0 - exp(-dt * 300.0)) * b[2]
			"success":
				var notes := [523.25, 659.25, 783.99, 1046.5]
				for k in notes.size():
					var dt: float = t - k * 0.09
					if dt >= 0.0:
						var f3: float = notes[k]
						s += (sin(TAU * f3 * dt) * 0.5 + sin(TAU * f3 * 2.0 * dt) * 0.18 + sin(TAU * f3 * 3.0 * dt) * 0.06) * exp(-dt * 5.0)
		out[i] = s
	# Rampas de 3 ms para evitar chasquidos y normalización a un pico común.
	var ramp := int(rate * 0.003)
	var peak := 0.0
	for i in count:
		if i < ramp:
			out[i] *= float(i) / ramp
		elif i > count - ramp:
			out[i] *= float(count - i) / ramp
		peak = maxf(peak, absf(out[i]))
	if peak > 0.0:
		var gain := 0.8 / peak
		for i in count:
			out[i] *= gain
	return out


func _make_night(cue: String, _duration: float) -> AudioStreamWAV:
	var samples := night_samples(cue)
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		var pcm := clampi(int(samples[i] * 32767.0), -32768, 32767) & 0xffff
		bytes[i * 2] = pcm & 0xff
		bytes[i * 2 + 1] = (pcm >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.data = bytes
	return stream