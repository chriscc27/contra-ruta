class_name NoiseDecoy
extends Node2D
## Objeto lanzado por Samuel con Q (Sábado): señuelo sonoro (despertador mecánico) o carne.
## Vuela en un arco corto hasta `target`. Al caer:
## - DECOY: suena RING_SECONDS s; el nivel emite ruido que atrae guardias y perro.
## - MEAT: avisa al perro elegido, que corre a comérsela.

signal landed(at: Vector2)

enum Kind { DECOY, MEAT }

const FLIGHT_TIME := 0.45
const RING_SECONDS := 8.0
const ARC_HEIGHT := 26.0

var kind: Kind = Kind.DECOY
var level: Node
var start := Vector2.ZERO
var target := Vector2.ZERO
var ringing := false
var ring_left := 0.0
var sprite: Sprite2D
var _t := 0.0
var _flying := true
var _ring_sound := 0.0


func _ready() -> void:
	start = position
	sprite = Sprite2D.new()
	sprite.texture = NightFX.item_icon("senuelo" if kind == Kind.DECOY else "carne")
	sprite.position = Vector2(0, -6)
	sprite.material = NightFX.unshaded()
	add_child(sprite)
	material = NightFX.unshaded()


func _process(delta: float) -> void:
	if _flying:
		_t += delta
		var k := clampf(_t / FLIGHT_TIME, 0.0, 1.0)
		position = start.lerp(target, k)
		sprite.position.y = -6.0 - sin(k * PI) * ARC_HEIGHT
		sprite.rotation = k * TAU * (1.0 if target.x >= start.x else -1.0)
		if k >= 1.0:
			_land()
		queue_redraw()
		return
	if ringing:
		ring_left -= delta
		_ring_sound -= delta
		sprite.position.x = sin(ring_left * 70.0) * 1.0
		if _ring_sound <= 0.0 and level != null:
			_ring_sound = 1.0
			level.audio.play("decoy_ring", 0.03, -2.0)
		if ring_left <= 0.0:
			ringing = false
			sprite.position.x = 0.0
			sprite.modulate = Color(0.7, 0.7, 0.75, 0.7)
		queue_redraw()


func _land() -> void:
	_flying = false
	position = target
	sprite.rotation = 0.0
	sprite.position = Vector2(0, -6)
	if kind == Kind.DECOY:
		ringing = true
		ring_left = RING_SECONDS
		_ring_sound = 0.0
	landed.emit(position)


func _draw() -> void:
	if _flying:
		# Sombra en el piso durante el vuelo.
		draw_rect(Rect2(-3, -1, 6, 2), Color(0, 0, 0, 0.35))
		return
	if ringing:
		for k in 2:
			var t := fmod((RING_SECONDS - ring_left) * 1.6 + k * 0.5, 1.0)
			var r := 6.0 + t * 22.0
			var c := Color(1.0, 0.86, 0.45, 0.7 * (1.0 - t))
			for i in 24:
				if i % 3 == 2:
					continue
				var a0 := TAU * i / 24.0
				var a1 := TAU * (i + 1) / 24.0
				draw_line(Vector2(cos(a0) * r, sin(a0) * r * 0.6 - 6), Vector2(cos(a1) * r, sin(a1) * r * 0.6 - 6), c, 1.0)
