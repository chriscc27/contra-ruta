class_name CharacterNPC
extends CharacterBody2D
## Personaje de 32×48: origen en los pies y colisión solo en la base.

enum Facing { DOWN, UP, SIDE }

const COLUMNS := 4
const ROW_WALK := { Facing.DOWN: 0, Facing.UP: 1, Facing.SIDE: 2 }
const ROW_IDLE := { Facing.DOWN: 4, Facing.UP: 5, Facing.SIDE: 6 }

@export var character_id := ""
@export var display_name := ""
@export_file("*.png") var texture_path := ""
var gold_tooth := false
var sprite: Sprite2D
var indicator: Label

var is_animated := false
var facing: Facing = Facing.SIDE
var is_moving := false
var anim_time := 0.0
var walk_fps := 8.0
var idle_fps := 3.0
var row_override := -1
var override_fps := 6.0

func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	sprite = Sprite2D.new()
	if texture_path != "":
		sprite.texture = load(texture_path)
		if sprite.texture:
			var tex_size := sprite.texture.get_size()
			if tex_size.x == 128 and tex_size.y == 384:
				is_animated = true
				sprite.hframes = COLUMNS
				sprite.vframes = 8
				sprite.frame = ROW_IDLE[facing] * COLUMNS
	sprite.position = Vector2(0, -24)
	add_child(sprite)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 8)
	collision.shape = shape
	collision.position = Vector2(0, -4)
	add_child(collision)
	var shadow_tex := load("res://assets/sprites/lights/shadow_character_22x9.png") as Texture2D
	if shadow_tex:
		var shadow := Sprite2D.new()
		shadow.name = "SombraPies"
		shadow.texture = shadow_tex
		shadow.position = Vector2(0, -1)
		shadow.z_index = -1
		add_child(shadow)
	indicator = Label.new()
	indicator.text = "E"
	indicator.position = Vector2(-8, -65)
	indicator.size = Vector2(16, 16)
	indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	indicator.add_theme_font_size_override("font_size", 16)
	indicator.add_theme_color_override("font_color", Color("ffe0a0"))
	indicator.add_theme_color_override("font_outline_color", Color("182029"))
	indicator.add_theme_constant_override("outline_size", 4)
	indicator.hide()
	add_child(indicator)
	queue_redraw()

func _process(delta: float) -> void:
	if is_animated and is_instance_valid(sprite):
		anim_time += delta
		_apply_frame()

func set_facing(f: Facing, flip_h: bool = false) -> void:
	facing = f
	if sprite:
		sprite.flip_h = flip_h
	_apply_frame()

func set_moving(moving: bool) -> void:
	if is_moving != moving:
		anim_time = 0.0
		is_moving = moving
	_apply_frame()

func _apply_frame() -> void:
	if is_animated and is_instance_valid(sprite):
		var row: int
		var fps: float
		if row_override >= 0:
			row = row_override
			fps = override_fps
		else:
			row = ROW_WALK[facing] if is_moving else ROW_IDLE[facing]
			fps = walk_fps if is_moving else idle_fps
		var col := int(anim_time * fps) % COLUMNS
		sprite.frame = row * COLUMNS + col

func _draw() -> void:
	draw_rect(Rect2(-7, -3, 14, 3), Color(0.1, 0.09, 0.08, 0.28))
	if gold_tooth:
		draw_rect(Rect2(0, -34, 2, 1), Color("f0c566"))
