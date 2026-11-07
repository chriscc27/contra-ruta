extends Node2D
## Gesto 67: Samuel mira a cámara y "pesa" con las manos (palmas arriba, alternadas),
## con un globo de cómic encima. Player.gd lo controla con set_progress(0..1).
##
## Hoja samuel_villca_67.png (4 frames de 32x48):
##   0 = entrada/salida, 1 = mano izquierda arriba, 2 = centro, 3 = mano derecha arriba.

const DURATION := 1.4
## [frame, segundos]. Suma total = DURATION.
const TIMELINE := [
	[0, 0.10],
	[1, 0.12], [2, 0.08], [3, 0.12], [2, 0.08],
	[1, 0.12], [2, 0.08], [3, 0.12], [2, 0.08],
	[1, 0.12], [2, 0.08], [3, 0.12], [2, 0.08],
	[0, 0.10],
]
const POP_IN := 0.14
const POP_OUT := 0.10

@onready var body: Sprite2D = $Cuerpo
@onready var bubble: Node2D = $Globo


func set_progress(progress: float) -> void:
	var t := clampf(progress, 0.0, 1.0) * DURATION
	body.frame = _frame_at(t)
	bubble.scale = Vector2.ONE * _bubble_scale(t)


func _frame_at(t: float) -> int:
	var acc := 0.0
	for step in TIMELINE:
		acc += step[1]
		if t < acc:
			return step[0]
	return TIMELINE[-1][0]


func _bubble_scale(t: float) -> float:
	if t < POP_IN:
		# Aparece con rebote: 0 -> 1.2 -> 1.
		var k := t / POP_IN
		return 1.2 * sin(k * PI * 0.5) if k < 0.7 else lerpf(1.2, 1.0, (k - 0.7) / 0.3)
	if t > DURATION - POP_OUT:
		return clampf((DURATION - t) / POP_OUT, 0.0, 1.0)
	return 1.0
