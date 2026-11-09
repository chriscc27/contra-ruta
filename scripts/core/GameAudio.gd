extends Node
## SFX originales sintetizados en memoria; sin archivos ni licencias externas.

var enabled := true
var streams: Dictionary = {}

func play(cue: String) -> void:
	if not enabled:
		return
	if not streams.has(cue):
		streams[cue] = _make(cue)
	var player := AudioStreamPlayer.new()
	player.stream = streams[cue]
	player.volume_db = -19.0 if cue == "blip" else -12.0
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
	var bytes := PackedByteArray()
	for n in int(22050 * duration):
		var t := float(n) / 22050.0
		var envelope := pow(1.0 - t / duration, 2)
		if cue == "knock":
			envelope = exp(-fmod(t, 0.21) * 50.0)
		var sample := sin(TAU * frequency * t) * envelope * 0.6
		if cue == "alarm":
			var cycle := fmod(t, 0.32)
			var beep_on := (cycle < 0.1) or (cycle >= 0.14 and cycle < 0.24)
			var env_alarm := 0.35 if beep_on else 0.0
			sample = (sin(TAU * frequency * t) * 0.7 + sin(TAU * frequency * 1.5 * t) * 0.3) * env_alarm
		if cue == "bus":
			sample = (sin(TAU * (frequency + t * 22.0) * t) + sin(TAU * 91 * t) * 0.3) * envelope * 0.4
		var pcm := clampi(int(sample * 32767.0), -32768, 32767) & 0xffff
		bytes.append(pcm & 0xff)
		bytes.append((pcm >> 8) & 0xff)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.data = bytes
	return stream
