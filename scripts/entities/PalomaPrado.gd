class_name PalomaPrado
extends Node2D
## Paloma urbana de El Prado: camina, picotea y vuela si alguien se le acerca.

const FRAME_W := 12
const FRAME_H := 16

enum State { IDLE, PECK, WALK, FLY }

@export var scare_radius := 42.0

var state := State.IDLE
var player_ref: Node2D
var _sprite: Sprite2D
var _state_timer := 0.0
var _anim_timer := 0.0
var _anim_frame := 0
var _target_pos := Vector2.ZERO
var _fly_origin := Vector2.ZERO
var _fly_progress := 0.0
var _fly_duration := 0.9
var _facing := 1.0


func _ready() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = load("res://assets/sprites/characters/paloma_prado.png")
	_sprite.hframes = 4
	_sprite.vframes = 1
	_sprite.frame = 0
	_sprite.offset = Vector2(0, -6)
	add_child(_sprite)
	_state_timer = randf_range(0.4, 2.0)
	_facing = 1.0 if randf() < 0.5 else -1.0
	_sprite.scale.x = _facing


func _process(delta: float) -> void:
	# Detección de proximidad del jugador para levantar el vuelo
	if state != State.FLY and is_instance_valid(player_ref):
		var dist_sq := global_position.distance_squared_to(player_ref.global_position)
		if dist_sq < scare_radius * scare_radius:
			_take_flight()
			return

	match state:
		State.IDLE:
			_sprite.frame = 0
			_state_timer -= delta
			if _state_timer <= 0.0:
				if randf() < 0.6:
					state = State.PECK
					_state_timer = randf_range(0.8, 1.8)
				else:
					state = State.WALK
					_facing = 1.0 if randf() < 0.5 else -1.0
					_sprite.scale.x = _facing
					_target_pos = position + Vector2(_facing * randf_range(10.0, 24.0), randf_range(-6.0, 6.0))
					_state_timer = randf_range(0.8, 1.4)

		State.PECK:
			_anim_timer += delta
			if _anim_timer > 0.16:
				_anim_timer = 0.0
				_sprite.frame = 1 if _sprite.frame == 0 else 0
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.IDLE
				_sprite.frame = 0
				_state_timer = randf_range(1.0, 2.5)

		State.WALK:
			position = position.move_toward(_target_pos, 16.0 * delta)
			_anim_timer += delta
			if _anim_timer > 0.18:
				_anim_timer = 0.0
				_anim_frame = (_anim_frame + 1) % 2
				_sprite.frame = _anim_frame
			_state_timer -= delta
			if _state_timer <= 0.0 or position.distance_squared_to(_target_pos) < 2.0:
				state = State.IDLE
				_sprite.frame = 0
				_state_timer = randf_range(0.8, 2.0)

		State.FLY:
			_fly_progress += delta / _fly_duration
			if _fly_progress >= 1.0:
				position = _target_pos
				_sprite.position = Vector2.ZERO
				state = State.IDLE
				_sprite.frame = 0
				_state_timer = randf_range(1.5, 3.0)
			else:
				# Movimiento horizontal con arco parabólico vertical
				position = _fly_origin.lerp(_target_pos, _fly_progress)
				var arc := sin(_fly_progress * PI) * 22.0
				_sprite.position.y = -arc
				_anim_timer += delta
				if _anim_timer > 0.10:
					_anim_timer = 0.0
					_anim_frame = 2 if _anim_frame == 3 else 3
					_sprite.frame = _anim_frame


func _take_flight() -> void:
	state = State.FLY
	_fly_origin = position
	_fly_progress = 0.0
	_fly_duration = randf_range(0.8, 1.2)
	# Huir en dirección contraria al jugador
	var away := (global_position - player_ref.global_position).normalized()
	if away == Vector2.ZERO:
		away = Vector2(randf_range(-1.0, 1.0), randf_range(-0.5, 0.5)).normalized()
	_facing = 1.0 if away.x >= 0.0 else -1.0
	_sprite.scale.x = _facing
	_target_pos = position + away * randf_range(36.0, 80.0)
	# Mantenerse dentro de La Alameda
	_target_pos.y = clampf(_target_pos.y, 440.0, 630.0)
	_target_pos.x = clampf(_target_pos.x, 20.0, 3180.0)
