class_name SecurityCamera
extends Searchlight
## Cámara de seguridad con montura de pared y lente rotatorio (Sábado · Despacho de Valdivia).
## Barre la habitación con un cono de vigilancia. Si detecta a Samuel (sin cobertura),
## el cono se torna rojo de alerta, el LED parpadea rápido y la sospecha sube.
## Si se corta la caja de fusibles del sector, la cámara se apaga por completo.

var camera_sprite: Sprite2D
var _sprite_offset := Vector2(0, -6)


func _ready() -> void:
	reach = 160.0
	half_angle = 0.28
	period = 4.8
	sweep = 0.65
	super._ready()
	if light:
		light.color = Color("80dfd0")
	# Cargar sprite de la cámara de seguridad si está disponible
	var tex := NightFX.load_texture("res://assets/sprites/props/purapura/camara_seguridad.png")
	if tex:
		camera_sprite = Sprite2D.new()
		camera_sprite.texture = tex
		camera_sprite.position = _sprite_offset
		camera_sprite.z_index = 8
		add_child(camera_sprite)


func _update() -> void:
	super._update()
	if camera_sprite:
		camera_sprite.rotation = _angle - PI / 2.0
	if light:
		light.color = Color("80dfd0") if not alerted else Color("ff4035")


func _draw() -> void:
	# Soporte y carcasa de la cámara
	var base_col := Color(0.22, 0.25, 0.30, 1.0)
	draw_circle(_sprite_offset, 4.0, base_col)
	# Brazo direccionable apuntando en la dirección del haz
	var dir := beam_direction()
	draw_line(_sprite_offset, _sprite_offset + dir * 7.0, Color(0.40, 0.45, 0.52, 1.0), 2.0)

	# LED indicador de grabación
	if powered:
		var fast_blink := alerted
		var t_rate := 18.0 if fast_blink else 3.0
		var led_on := fmod(_t * t_rate, 2.0) < 1.0
		var led_col := Color(1.0, 0.15, 0.12, 1.0) if led_on else Color(0.35, 0.05, 0.04, 0.7)
		draw_circle(_sprite_offset + dir * 6.0 + dir.orthogonal() * 2.0, 1.5, led_col)
	else:
		# Cámara sin energía: LED apagado
		draw_circle(_sprite_offset + dir * 6.0, 1.2, Color(0.18, 0.18, 0.20, 0.8))
		return

	# Cono de vigilancia con oclusión de rayos
	var steps := 18
	var space := get_world_2d().direct_space_state
	var pts := PackedVector2Array([_sprite_offset])
	for i in steps + 1:
		var a := _angle - half_angle + half_angle * 2.0 * i / steps
		var d := Vector2.from_angle(a)
		var r := reach
		var q := PhysicsRayQueryParameters2D.create(global_position + _sprite_offset, global_position + _sprite_offset + d * reach, NightFX.OCCLUDER_LAYER)
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			r = (hit["position"] - (global_position + _sprite_offset)).length()
		pts.append(_sprite_offset + d * r)

	# Tonalidad de vigilancia: cian tenue normal, rojo vivo en alerta
	var c := Color(0.35, 0.85, 0.75) if not alerted else Color(1.0, 0.28, 0.22)
	draw_colored_polygon(pts, Color(c.r, c.g, c.b, 0.11 if not alerted else 0.26))
	draw_polyline(pts, Color(c.r, c.g, c.b, 0.55 if not alerted else 0.85), 1.2)
	# Rayas sutiles de escáner en el arco exterior
	for i in range(1, pts.size(), 3):
		draw_line(pts[i], pts[i] - dir * 10.0, Color(c.r, c.g, c.b, 0.3), 1.0)
