class_name FugaEngineLoop
extends AudioStreamPlayer
## Motor de la 131 en bucle (sintetizado, sin archivos): ronroneo grave con armónicos
## que sube de tono con la velocidad. Se silencia si el GameAudio del juego está apagado.

const RATE := 22050
const LENGTH := 0.5

## GameAudio del tramo (respeta su "enabled").
var audio: Node
## 0 = ralentí · 1 = a fondo.
var throttle := 0.0
var _shown_throttle := 0.0


func _ready() -> void:
	stream = _build()
	volume_db = -80.0
	play()


func _process(delta: float) -> void:
	_shown_throttle = move_toward(_shown_throttle, throttle, delta * 1.6)
	pitch_scale = 0.75 + _shown_throttle * 0.95
	var muted: bool = (audio != null and audio.get("enabled") == false) or GameManager.audio_muted
	var base_target := -21.0 + _shown_throttle * 4.0
	var target_db := -80.0 if muted or stream_paused else GameManager.get_sfx_db(base_target)
	volume_db = move_toward(volume_db, target_db, delta * 120.0)


## Bucle sin costura: todas las frecuencias completan ciclos enteros en LENGTH.
func _build() -> AudioStreamWAV:
	var bytes := PackedByteArray()
	var n := int(RATE * LENGTH)
	var noise_state := 4242
	var lp := 0.0
	for i in n:
		var t := float(i) / RATE
		noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
		var white := float(noise_state % 2000) / 1000.0 - 1.0
		lp = lerpf(lp, white, 0.05)
		# Pistones: 56 Hz con pulsos de explosión a 28 Hz (enteros en 0.5 s).
		var firing := 0.55 + 0.45 * maxf(0.0, sin(TAU * 28.0 * t))
		var s := sin(TAU * 56.0 * t) * 0.42 + sin(TAU * 112.0 * t) * 0.2 + sin(TAU * 168.0 * t) * 0.08
		s = s * firing + lp * 0.35
		var pcm := clampi(int(s * 0.7 * 32767.0), -32768, 32767) & 0xffff
		bytes.append(pcm & 0xff)
		bytes.append((pcm >> 8) & 0xff)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = bytes
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = n
	return wav
