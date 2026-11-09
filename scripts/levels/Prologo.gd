extends Node2D
## Cuarto a resolución nativa: personajes y utilería narrativa sobre el fondo ortográfico.

var samuel: Player
var valdivia: CharacterNPC
var badge: Node2D
var envelope: ColorRect

func _ready() -> void:
	var background := Sprite2D.new()
	background.texture = load("res://assets/sprites/cutscenes/cuarto_samuel_ortografico.png")
	background.centered = false
	add_child(background)
	var actors := Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	samuel = load("res://scenes/entities/Player.tscn").instantiate()
	samuel.position = Vector2(280, 210)
	samuel.can_move = false
	actors.add_child(samuel)
	samuel.face(Vector2.RIGHT)
	valdivia = load("res://scripts/entities/CharacterNPC.gd").new()
	valdivia.texture_path = "res://assets/sprites/characters/valdivia_idle.png"
	valdivia.position = Vector2(530, 168)
	valdivia.display_name = "Fiscal Valdivia"
	actors.add_child(valdivia)
	valdivia.hide()
	badge = Node2D.new()
	badge.position = Vector2(393, 115)
	badge.draw.connect(_draw_badge)
	add_child(badge)
	badge.hide()

func enter_valdivia() -> void:
	valdivia.show()
	var tween := create_tween()
	tween.tween_property(valdivia, "position", Vector2(370, 206), 1.2).set_trans(Tween.TRANS_SINE)

func reveal_badge() -> void:
	badge.show()
	badge.queue_redraw()

func _draw_badge() -> void:
	badge.draw_rect(Rect2(-10, -14, 23, 30), Color("49372c"))
	badge.draw_rect(Rect2(-8, -12, 19, 26), Color("233039"))
	badge.draw_colored_polygon(PackedVector2Array([Vector2(-5,-5), Vector2(7,-5), Vector2(7,3), Vector2(1,9), Vector2(-5,3)]), Color("c9a560"))
