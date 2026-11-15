class_name ObjectiveGuide
extends Control
## Flecha guía universal en los bordes de la pantalla para orientar al jugador
## hacia el objetivo activo cuando está fuera de vista o a distancia.

var alpha := 0.0
var pulse := 0.0
var guide_pos := Vector2.ZERO
var guide_angle := 0.0
var label: Label
var label_bg: Panel

var target_node: Node2D = null
var target_position := Vector2.ZERO
var target_text := ""
var is_active := false
var player_ref: Node2D = null
var dialogue_ref: Control = null
var day_level_ref: Node = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 0
	visible = false

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.08, 0.12, 0.94)
	style.border_color = Color("a58a60")
	style.set_border_width_all(1)
	style.set_corner_radius_all(0)

	label_bg = Panel.new()
	label_bg.add_theme_stylebox_override("panel", style)
	label_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label_bg)

	label = Label.new()
	label.text = ""
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color("ffd685"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)


func set_target(target: Variant, text: String = "") -> void:
	if target is Node2D:
		target_node = target
		target_position = Vector2.ZERO
		is_active = is_instance_valid(target)
	elif target is Vector2:
		target_node = null
		target_position = target
		is_active = true
	else:
		clear_target()
		return

	if not text.is_empty():
		target_text = text
		if is_instance_valid(label):
			label.text = text


func clear_target() -> void:
	target_node = null
	target_position = Vector2.ZERO
	target_text = ""
	is_active = false


func get_target_pos() -> Vector2:
	if is_instance_valid(target_node):
		return target_node.global_position
	return target_position


func _process(delta: float) -> void:
	pulse += delta

	# Buscar referencias automáticas si no fueron inyectadas
	if dialogue_ref == null and get_parent() != null:
		for child in get_parent().get_children():
			if child is DialogueBox or (child.get_script() != null and child.get_script().resource_path.ends_with("DialogueBox.gd")):
				dialogue_ref = child
				break
	if day_level_ref == null:
		var p := get_parent()
		while p != null:
			if p.has_method("is_busy"):
				day_level_ref = p
				break
			p = p.get_parent()

	# Si hay un diálogo abierto, menú de selección, libreta o cinemática, ocultar INMEDIATAMENTE
	var is_suppressed := false
	if is_instance_valid(dialogue_ref):
		if dialogue_ref.get("active") == true or dialogue_ref.visible:
			is_suppressed = true
	if not is_suppressed and is_instance_valid(day_level_ref):
		if day_level_ref.has_method("is_busy") and day_level_ref.is_busy():
			is_suppressed = true

	if is_suppressed or not is_active:
		alpha = 0.0
		modulate.a = 0.0
		visible = false
		queue_redraw()
		return

	var cam := get_viewport().get_camera_2d()
	if cam == null:
		alpha = move_toward(alpha, 0.0, delta * 5.0)
		modulate.a = alpha
		visible = alpha > 0.002
		queue_redraw()
		return

	var t_pos := get_target_pos()
	if t_pos == Vector2.ZERO:
		alpha = move_toward(alpha, 0.0, delta * 5.0)
		modulate.a = alpha
		visible = alpha > 0.002
		queue_redraw()
		return

	if label and not target_text.is_empty() and label.text != target_text:
		label.text = target_text

	var cam_center := cam.get_screen_center_position()
	var screen_target := (t_pos - cam_center) + Vector2(320.0, 180.0)

	var p_pos := player_ref.global_position if is_instance_valid(player_ref) else Vector2.ZERO
	var on_screen := (screen_target.x >= 45.0 and screen_target.x <= 595.0 and screen_target.y >= 65.0 and screen_target.y <= 315.0) or (p_pos != Vector2.ZERO and p_pos.distance_to(t_pos) < 160.0)

	if on_screen:
		alpha = move_toward(alpha, 0.0, delta * 4.0)
	else:
		alpha = move_toward(alpha, 1.0, delta * 2.5)

	modulate.a = alpha
	visible = alpha > 0.002
	if not visible:
		queue_redraw()
		return

	var center := Vector2(320.0, 180.0)
	var dir := (screen_target - center).normalized()
	if dir.length_squared() < 0.001:
		dir = Vector2.LEFT

	var dx: float = 274.0 / absf(dir.x) if absf(dir.x) > 0.001 else 9999.0
	var dy: float = 120.0 / absf(dir.y) if absf(dir.y) > 0.001 else 9999.0
	var dist: float = minf(dx, dy)

	var bounce := sin(pulse * 4.0) * 2.0
	guide_pos = center + dir * (dist + bounce)
	guide_angle = dir.angle()

	var text_w: float = maxf(80.0, label.get_minimum_size().x + 16.0)
	var l_size := Vector2(text_w, 20.0)
	var l_pos := guide_pos + Vector2(-l_size.x * 0.5, 14.0)
	if guide_pos.y > 270.0:
		l_pos.y = guide_pos.y - l_size.y - 14.0
	l_pos.x = clampf(l_pos.x, 10.0, 640.0 - l_size.x - 10.0)
	label_bg.position = l_pos
	label_bg.size = l_size
	label.position = l_pos
	label.size = l_size
	queue_redraw()


func _draw() -> void:
	if alpha <= 0.002 or not visible:
		return
	draw_set_transform(guide_pos, guide_angle, Vector2.ONE)

	var col_arrow := Color(0.98, 0.84, 0.46, 0.95)
	var col_border := Color(0.10, 0.08, 0.05, 0.98)
	var col_shadow := Color(0.0, 0.0, 0.0, 0.40)

	var shadow_poly: PackedVector2Array = [
		Vector2(11, 2), Vector2(-7, -7), Vector2(-3, 2), Vector2(-7, 9)
	]
	draw_colored_polygon(shadow_poly, col_shadow)

	var border_poly: PackedVector2Array = [
		Vector2(11, 0), Vector2(-7, -8), Vector2(-3, 0), Vector2(-7, 8)
	]
	draw_colored_polygon(border_poly, col_border)

	var arrow_poly: PackedVector2Array = [
		Vector2(9, 0), Vector2(-5, -6), Vector2(-2, 0), Vector2(-5, 6)
	]
	draw_colored_polygon(arrow_poly, col_arrow)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
