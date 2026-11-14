@tool
class_name Prop
extends StaticBody2D
## Objeto reutilizable en vista 3/4 frontal (estilo Pokémon Rojo Fuego).
##
## - El ORIGEN del nodo es el centro del borde inferior de la base (donde el objeto toca el suelo).
##   Así el y-sort decide bien quién se dibuja delante.
## - La COLISIÓN es solo la base (footprint_tiles), no el dibujo completo: el jugador puede pasar
##   por detrás del techo de un quiosco o de la copa de un árbol.
## - El sprite se dibuja a TAMAÑO NATIVO (sin escalar) y se apoya sobre el origen.
## - En el editor, al moverlo se alinea a la cuadrícula de 32 px (snap_to_grid).
##
## Para crear un objeto nuevo: duplica una escena de scenes/props/, cambia la textura y la base.
## Ver docs/DESARROLLO.md, sección 3.6.

const TILE := 32

@export var texture: Texture2D:
	set(value):
		texture = value
		_refresh()
## Tamaño de la base en tiles: ancho x profundidad (lo que ocupa en el suelo).
@export var footprint_tiles := Vector2i(1, 1):
	set(value):
		footprint_tiles = Vector2i(maxi(value.x, 1), maxi(value.y, 1))
		_refresh()
## Recorte de la colisión en px por cada lado, para que el jugador roce sin trabarse.
@export var collision_margin := 2
## Si es distinto de cero, la colisión es solo este rectángulo pegado a la base (ancho x alto en px).
## Sirve para postes, basureros o árboles: el jugador puede pasar por detrás y el y-sort lo tapa.
@export var collision_size := Vector2.ZERO:
	set(value):
		collision_size = value
		_refresh()
## false para decoración que se puede atravesar (flores, charcos, sombras).
@export var solid := true:
	set(value):
		solid = value
		_refresh()
## Solo en el editor: alinea la posición a la cuadrícula al moverlo.
@export var snap_to_grid := true
## Fotogramas horizontales de la hoja (para animación de props).
@export var hframes := 1:
	set(v):
		hframes = maxi(1, v)
		_refresh()
## Si es true, el prop realiza respiración / animación de vida.
## Si hframes > 1, cicla fotogramas manteniendo la estructura rígida.
@export var breathing := false:
	set(v):
		breathing = v
		set_process(breathing)

var _sprite: Sprite2D
var _shape: CollisionShape2D
var _breath_time := 0.0


func _ready() -> void:
	_ensure_children()
	_refresh()
	_breath_time = randf_range(0.0, TAU)
	set_process(breathing)
	if Engine.is_editor_hint():
		set_notify_transform(true)


func _process(delta: float) -> void:
	if not breathing or _sprite == null or texture == null:
		return
	_breath_time += delta
	if hframes > 1:
		_sprite.scale = Vector2.ONE
		_sprite.frame = int(_breath_time * 1.8) % hframes
	else:
		_sprite.scale = Vector2.ONE


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint() and snap_to_grid:
		var snapped_pos := snapped_position(position)
		if snapped_pos != position:
			position = snapped_pos


## Posición alineada: el borde izquierdo de la base cae en una línea de la cuadrícula
## y el borde inferior también.
func snapped_position(pos: Vector2) -> Vector2:
	var half_w := footprint_tiles.x * TILE * 0.5
	return Vector2(roundf((pos.x - half_w) / TILE) * TILE + half_w, roundf(pos.y / TILE) * TILE)


## Coloca el objeto a partir de la celda superior izquierda de su base (en tiles).
func place_at_tile(cell: Vector2i) -> void:
	position = Vector2(
		cell.x * TILE + footprint_tiles.x * TILE * 0.5,
		(cell.y + footprint_tiles.y) * TILE)


func _ensure_children() -> void:
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.centered = false
		add_child(_sprite, false, Node.INTERNAL_MODE_FRONT)
	if _shape == null:
		_shape = CollisionShape2D.new()
		_shape.shape = RectangleShape2D.new()
		add_child(_shape, false, Node.INTERNAL_MODE_FRONT)


func _refresh() -> void:
	if not is_inside_tree():
		return
	_ensure_children()
	_sprite.texture = texture
	_sprite.hframes = hframes
	if texture:
		var frame_w := texture.get_width() / float(hframes)
		var frame_h := texture.get_height()
		# Apoya el dibujo sobre el origen, centrado en la base.
		_sprite.position = Vector2(-floorf(frame_w * 0.5), -frame_h)
	var base := Vector2(footprint_tiles * TILE)
	var rect := _shape.shape as RectangleShape2D
	if collision_size != Vector2.ZERO:
		rect.size = collision_size
		_shape.position = Vector2(0, -collision_size.y * 0.5)
	else:
		rect.size = base - Vector2.ONE * collision_margin * 2
		_shape.position = Vector2(0, -base.y * 0.5)
	_shape.disabled = not solid
