extends Node
## SFX originales sintetizados en memoria; sin archivos ni licencias externas.

var enabled := true
var streams: Dictionary = {}

func play(cue: String, pitch_jitter: float = 0.0, volume_offset_db: float = 0.0) -> void:
	if not enabled:
		return
	if not streams.has(cue):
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
			base_db = -18.0
		"ceramic", "wood_tap", "notebook", "door_locked":
			base_db = -14.0
	player.volume_db = base_db + volume_offset_db
	if pitch_jitter > 0.0:
		player.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _make(cue: String) -> AudioStreamWAV:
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
		var pcm := clampi(int(sample * 32767.0), -32768, 32767) & 0xffff
		bytes.append(pcm & 0xff)
		bytes.append((pcm >> 8) & 0xff)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.data = bytes
	return stream
