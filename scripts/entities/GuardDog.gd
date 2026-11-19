class_name GuardDog
extends Node2D
## Perro guardián de Pura Pura (Sábado). NO es el perrito callejero (NPCDog).
##
## Ciclo: echado durmiendo → AVISO (levanta la cabeza, «…» y anillo punteado: ~1.4 s) →
## OLFATEANDO (anillos de olfato/escucha de radio 85 px durante ~3.5 s) → vuelve a echarse.
## - Si Samuel se MUEVE dentro del radio mientras olfatea → ladra (el nivel suma sospecha y
##   emite ruido que atrae guardias). Si se queda completamente quieto, se vuelve a echar.
## - Ruido / señuelo: camina hasta el punto, olfatea allí hasta que se apaga y regresa.
## - Carne: corre al bocado y queda COMIENDO para siempre (neutralizado, pacíficamente).
##
## Hoja perro_guardian_32x32.png (4×5 de 32×32): 0 caminar · 1 correr · 2 parado/sentado/
## cabeza ladeada/olfatear · 3 echándose/durmiendo/cabeza en patas/desperezarse · 4 comiendo.

signal barked
signal state_changed(state: int)

enum State { SLEEPING, WARNING, SNIFFING, BARKING, INVESTIGATING, GOING_TO_MEAT, EATING, RETURNING }

const SHEET := "res://assets/sprites/characters/perro_guardian_32x32.png"
const FALLBACK_SHEET := "res://assets/sprites/characters/perro_32x32.png"
const SNIFF_RADIUS := 85.0
const PROXIMITY_RADIUS := 36.0
const COLUMNS := 4

var level: Node
var home := Vector2.ZERO
## Segundos echado entre olfateos (mín, máx), aviso previo y duración del olfateo.
var sleep_range := Vector2(4.5, 7.0)
var warn_time := 1.4
var sniff_time := 3.5
var walk_speed := 55.0
var run_speed := 105.0
var state: State = State.SLEEPING
var path: PackedVector2Array = PackedVector2Array()
var path_index := 0
var food: Node2D
var sprite: Sprite2D
var rings: DogRings
var bubble: SpeechBubble
var _timer := 0.0
var _anim := 0.0
var _rows := 5
var _bark_cooldown := 0.0
var _bubble_time := 0.0
var _chew_timer := 0.0
var _bite_cooldown := 0.0


func _ready() -> void:
	if home == Vector2.ZERO:
		home = position
	sprite = Sprite2D.new()
	var tex := NightFX.load_texture(SHEET)
	if tex == null:
		tex = load(FALLBACK_SHEET)
		# Respaldo: el perrito de la calle, más oscuro y con aspecto de guardián.
		sprite.modulate = Color(0.48, 0.44, 0.46)
	sprite.texture = tex
	_rows = int(tex.get_height() / 32.0)
	sprite.hframes = COLUMNS
	sprite.vframes = _rows
	sprite.position = Vector2(0, -15)
	add_child(sprite)
	rings = DogRings.new()
	rings.material = NightFX.unshaded()
	rings.show_behind_parent = true
	add_child(rings)
	bubble = SpeechBubble.new()
	bubble.position = Vector2(0, -30)
	bubble.font_size = 16
	bubble.material = NightFX.unshaded()
	bubble.z_index = 20
	bubble.hide()
	add_child(bubble)
	var glow := NightFX.make_point_light(24.0, Color("c8d4ff"), 0.35)
	glow.position = Vector2(0, -10)
	add_child(glow)
	_enter(State.SLEEPING)


# --- API ----------------------------------------------------------------------

## true mientras puede notar movimiento (olfateando o recién ladró).
func is_sniffing() -> bool:
	return state == State.SNIFFING or state == State.BARKING


func is_neutralized() -> bool:
	return state == State.EATING or state == State.GOING_TO_MEAT


## El nivel lo llama cada frame: si te mueves dentro del radio mientras olfatea,
## o si invades su radio de proximidad inmediata, o si corres cerca, ladra y se abalanza.
func check_player(player_pos: Vector2, moved: bool) -> bool:
	if is_neutralized() or _bark_cooldown > 0.0:
		return false
	var dist := position.distance_to(player_pos)
	if dist > SNIFF_RADIUS:
		return false
	# 1) Proximidad crítica (menos de 36 px): te huele/siente aunque esté dormido
	if dist <= PROXIMITY_RADIUS and moved:
		bark(player_pos)
		return true
	# 2) Carrera cerca: pisadas ruidosas despiertan al perro de inmediato
	if level != null and level.get("player") != null and bool(level.player.get("sprinting")) and dist <= SNIFF_RADIUS:
		bark(player_pos)
		return true
	# 3) Moverse mientras olfatea o ladra
	if is_sniffing() and moved:
		bark(player_pos)
		return true
	return false


func bark(toward := Vector2.ZERO) -> void:
	_bark_cooldown = 1.5
	if toward != Vector2.ZERO:
		sprite.flip_h = toward.x < position.x
	_enter(State.BARKING)
	say("¡GUAU! ¡GUAU!", 1.2)
	barked.emit()


## Oye un ruido o un señuelo: va a olfatear allí hasta que se apague.
func hear(point: Vector2, seconds := 3.0) -> void:
	if is_neutralized() or state == State.BARKING:
		return
	_timer = maxf(2.0, seconds)
	_set_path_to(point)
	_enter(State.INVESTIGATING, false)


## Le lanzaron carne: corre al bocado y se queda comiendo (para siempre).
func offer_meat(bait: Node2D) -> void:
	if state == State.EATING:
		return
	food = bait
	_set_path_to(bait.position)
	_enter(State.GOING_TO_MEAT)


func say(text: String, seconds := 1.6) -> void:
	bubble.text = text
	bubble.show()
	_bubble_time = seconds


# --- Bucle --------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	_anim += delta
	_bark_cooldown = maxf(0.0, _bark_cooldown - delta)
	if _bubble_time > 0.0:
		_bubble_time -= delta
		if _bubble_time <= 0.0:
			bubble.hide()
	match state:
		State.SLEEPING:
			_timer -= delta
			if _timer <= 0.0:
				_enter(State.WARNING)
		State.WARNING:
			_timer -= delta
			if _timer <= 0.0:
				_enter(State.SNIFFING)
		State.SNIFFING:
			_timer -= delta
			if _timer <= 0.0:
				if position.distance_to(home) > 6.0:
					_set_path_to(home)
					_enter(State.RETURNING)
				else:
					_enter(State.SLEEPING)
		State.BARKING:
			_timer -= delta
			_bite_cooldown = maxf(0.0, _bite_cooldown - delta)
			if level != null and is_instance_valid(level.player):
				var target_pos: Vector2 = level.player.position
				var to_player := target_pos - position
				var dist := to_player.length()
				if absf(to_player.x) > 1.0:
					sprite.flip_h = to_player.x < 0.0
				if dist > 26.0:
					var step := walk_speed * 1.35 * delta
					position += to_player.normalized() * minf(step, dist - 26.0)
				elif _bite_cooldown <= 0.0:
					_bite_cooldown = 1.2
					say("¡GRRR! ¡TARASCÓN!", 1.0)
					if level.audio:
						level.audio.play("bark", 0.15, 1.0)
					GameManager.add_suspicion(12.0)
					if level.hud:
						level.hud.toast("¡El perro guardián se te abalanza!", UIKit.RED)
			if _timer <= 0.0:
				_enter(State.SNIFFING)
		State.INVESTIGATING:
			if _follow(delta, walk_speed):
				# Llegó al ruido: olfatea allí lo que le quede.
				var left := _timer
				_enter(State.SNIFFING)
				_timer = left
		State.GOING_TO_MEAT:
			if _follow(delta, run_speed):
				_enter(State.EATING)
		State.EATING:
			_chew_timer -= delta
			if _chew_timer <= 0.0:
				_chew_timer = 2.4
				if level != null and level.player != null and level.player.position.distance_to(position) < 220.0:
					level.audio.play("chew", 0.1, -4.0)
		State.RETURNING:
			if _follow(delta, walk_speed):
				_enter(State.SLEEPING)
	_update_frame()
	rings.state = state
	rings.phase = _anim
	rings.warn_progress = 1.0 - clampf(_timer / warn_time, 0.0, 1.0) if state == State.WARNING else 0.0
	rings.queue_redraw()


func _enter(new_state: State, reset_timer := true) -> void:
	state = new_state
	_anim = 0.0
	if reset_timer:
		match new_state:
			State.SLEEPING:
				_timer = randf_range(sleep_range.x, sleep_range.y)
			State.WARNING:
				_timer = warn_time
				say("...", warn_time)
			State.SNIFFING:
				_timer = sniff_time
			State.BARKING:
				_timer = 1.2
	if new_state == State.EATING:
		if is_instance_valid(food):
			food.position = position + Vector2(10 if not sprite.flip_h else -10, 1)
		_chew_timer = 0.0
		say("ñam", 1.4)
	state_changed.emit(new_state)


func _set_path_to(point: Vector2) -> void:
	if level != null and level.has_method("find_path"):
		path = level.find_path(position, point)
	else:
		path = PackedVector2Array([point])
	if path.is_empty():
		path = PackedVector2Array([point])
	path_index = 0


func _follow(delta: float, speed: float) -> bool:
	var step := speed * delta
	while step > 0.0 and path_index < path.size():
		var to := path[path_index] - position
		var dist := to.length()
		if dist <= step:
			position = path[path_index]
			step -= dist
			path_index += 1
		else:
			position += to / dist * step
			step = 0.0
			if absf(to.x) > 1.0:
				sprite.flip_h = to.x < 0.0
	return path_index >= path.size()


func _update_frame() -> void:
	var row := 3
	var col := 1
	match state:
		State.SLEEPING:
			row = 3
			col = 1 if int(_anim * 1.2) % 2 == 0 else 2
		State.WARNING:
			row = 3
			col = 3
		State.SNIFFING:
			row = 2
			col = 3 if int(_anim * 2.5) % 2 == 0 else 2
		State.BARKING:
			row = 2
			col = 0 if int(_anim * 8.0) % 2 == 0 else 2
		State.INVESTIGATING, State.RETURNING:
			row = 0
			col = int(_anim * 7.0) % COLUMNS
		State.GOING_TO_MEAT:
			row = 1
			col = int(_anim * 11.0) % COLUMNS
		State.EATING:
			if _rows >= 5:
				row = 4
				col = int(_anim * 5.0) % COLUMNS
			else:
				row = 2
				col = 3 if int(_anim * 4.0) % 2 == 0 else 0
	sprite.frame = row * COLUMNS + col


## Anillos de olfato/escucha: punteado tenue durante el aviso, pulsos naranjas al olfatear,
## rojos al ladrar. Ignoran la oscuridad para que se lean siempre.
class DogRings extends Node2D:
	var state := 0
	var phase := 0.0
	var warn_progress := 0.0

	func _draw() -> void:
		var r := GuardDog.SNIFF_RADIUS
		match state:
			GuardDog.State.WARNING:
				_ellipse(r * (0.35 + 0.65 * warn_progress), Color(1.0, 0.86, 0.45, 0.25 + 0.4 * warn_progress), true)
				_ellipse(r, Color(1.0, 0.86, 0.45, 0.22), true)
			GuardDog.State.SNIFFING:
				_fill(r, Color(1.0, 0.62, 0.25, 0.10))
				for k in 3:
					var t := fmod(phase * 0.9 + k / 3.0, 1.0)
					_ellipse(r * t, Color(1.0, 0.62, 0.25, 0.65 * (1.0 - t)), false)
				_ellipse(r, Color(1.0, 0.62, 0.25, 0.7), false)
			GuardDog.State.BARKING:
				_fill(r, Color(0.95, 0.25, 0.2, 0.16))
				for k in 2:
					var t := fmod(phase * 2.2 + k / 2.0, 1.0)
					_ellipse(r * t, Color(0.95, 0.3, 0.25, 0.8 * (1.0 - t)), false)
				_ellipse(r, Color(0.95, 0.3, 0.25, 0.8), false)

	func _fill(r: float, c: Color) -> void:
		var pts := PackedVector2Array()
		for i in 40:
			var a := TAU * i / 40.0
			pts.append(Vector2(cos(a) * r, sin(a) * r))
		draw_colored_polygon(pts, c)

	func _ellipse(r: float, c: Color, dashed: bool) -> void:
		var steps := 48
		for i in steps:
			if dashed and i % 2 == 1:
				continue
			var a0 := TAU * i / steps
			var a1 := TAU * (i + 1) / steps
			draw_line(Vector2(cos(a0) * r, sin(a0) * r), Vector2(cos(a1) * r, sin(a1) * r), c, 1.0)
