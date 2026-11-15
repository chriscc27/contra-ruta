class_name NightFX
extends RefCounted
## Utilidades visuales de la noche del Sábado (Pura Pura).
##
## - Texturas de luz generadas en código (gradiente radial y cono), sin assets externos.
##   Tienen bandas suaves para que el halo se lea "pixel art" y no un degradado de foto.
## - Material sin sombreado (ignora luces y CanvasModulate): conos, iconos «?»/«!», anillos.
## - Carga de sprites con respaldo: si el PNG existe pero aún no se importó (otro artista lo
##   está pintando), se lee directo del disco; si no existe, devuelve null y el que llama
##   dibuja un respaldo visible.

## Capa de física de los muros y props que tapan la vista (además de la capa 1).
const OCCLUDER_LAYER := 16

static var _cache: Dictionary = {}


## Material que no se oscurece de noche (para lo que el jugador DEBE leer).
static func unshaded() -> CanvasItemMaterial:
	if not _cache.has("_unshaded"):
		var m := CanvasItemMaterial.new()
		m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		_cache["_unshaded"] = m
	return _cache["_unshaded"]


## Igual que unshaded() pero aditivo (brillos, haces de luz pintados).
static func additive() -> CanvasItemMaterial:
	if not _cache.has("_additive"):
		var m := CanvasItemMaterial.new()
		m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_cache["_additive"] = m
	return _cache["_additive"]


## true si hay un PNG en esa ruta (importado o no).
static func has_texture(path: String) -> bool:
	return load_texture(path) != null


## Textura del proyecto o null. Acepta PNGs recién pintados sin importar.
static func load_texture(path: String) -> Texture2D:
	if _cache.has(path):
		return _cache[path]
	var tex: Texture2D = null
	if FileAccess.file_exists(path + ".import") and ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	if tex == null and FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	if tex != null:
		_cache[path] = tex
	return tex


## Gradiente radial blanco → transparente (para PointLight2D y halos).
static func radial_texture(size := 128) -> Texture2D:
	var key := "_radial_%d" % size
	if _cache.has(key):
		return _cache[key]
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var half := size / 2.0
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5 - half, y + 0.5 - half).length() / half
			var v := _band(clampf(1.0 - d, 0.0, 1.0), 7)
			v = pow(v, 1.6)
			img.set_pixel(x, y, Color(1, 1, 1, v))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Haz cónico que apunta a +X desde el centro de la textura (girar con rotation).
## half_angle en radianes. Bordes suaves en ángulo y caída con la distancia.
static func cone_texture(half_angle: float, size := 256) -> Texture2D:
	var key := "_cone_%d_%d" % [int(half_angle * 1000.0), size]
	if _cache.has(key):
		return _cache[key]
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var half := size / 2.0
	for y in size:
		for x in size:
			var p := Vector2(x + 0.5 - half, y + 0.5 - half)
			var d := p.length() / half
			if d >= 1.0 or p.x <= 0.0:
				img.set_pixel(x, y, Color(1, 1, 1, 0))
				continue
			var ang := absf(p.angle())
			var edge := clampf((half_angle - ang) / (half_angle * 0.45), 0.0, 1.0)
			var fall := clampf(1.0 - d, 0.0, 1.0)
			# Brillo concentrado con arranque limpio en el origen (sin mancha parásita en la base del poste)
			var start_fall := clampf(d * 12.0, 0.0, 1.0)
			var v := edge * (0.35 + 0.65 * pow(fall, 0.7)) * start_fall
			img.set_pixel(x, y, Color(1, 1, 1, _band(v, 6)))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _band(v: float, steps: int) -> float:
	# Cuantiza en escalones con un poquito de suavizado entre bandas.
	var s := v * steps
	var base := floorf(s)
	var frac := s - base
	return clampf((base + smoothstep(0.75, 1.0, frac)) / steps, 0.0, 1.0)


## PointLight2D listo para usar con textura radial.
static func make_point_light(radius: float, color: Color, energy: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = radial_texture()
	l.texture_scale = radius * 2.0 / 128.0
	l.color = color
	l.energy = energy
	return l


## PointLight2D cónico (linternas, reflectores). Girar con rotation = dir.angle().
static func make_cone_light(reach: float, half_angle: float, color: Color, energy: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = cone_texture(half_angle)
	l.texture_scale = reach * 2.0 / 256.0
	l.color = color
	l.energy = energy
	return l


## Icono de ítem 16×16 de respaldo (si assets/sprites/items/<id>.png aún no existe).
static func fallback_icon(id: String) -> Texture2D:
	var key := "_icon_" + id
	if _cache.has(key):
		return _cache[key]
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var ink := Color("1c1a20")
	match id:
		"linterna":
			_fill(img, Rect2i(2, 6, 9, 5), Color("3a3f48"))
			_fill(img, Rect2i(11, 4, 3, 9), Color("c9ccd2"))
			_fill(img, Rect2i(14, 5, 1, 7), Color("ffe9a0"))
			_fill(img, Rect2i(5, 7, 2, 1), Color("d8a33a"))
		"alicate":
			_fill(img, Rect2i(2, 9, 6, 2), Color("c8443a"))
			_fill(img, Rect2i(2, 12, 6, 2), Color("c8443a"))
			_fill(img, Rect2i(8, 10, 2, 3), Color("8e959e"))
			_fill(img, Rect2i(10, 7, 4, 2), Color("b5bcc4"))
			_fill(img, Rect2i(10, 12, 4, 2), Color("b5bcc4"))
		"senuelo":
			_fill(img, Rect2i(4, 5, 8, 8), Color("c8443a"))
			_fill(img, Rect2i(5, 6, 6, 6), Color("f2ead8"))
			_fill(img, Rect2i(7, 7, 1, 3), ink)
			_fill(img, Rect2i(8, 9, 2, 1), ink)
			_fill(img, Rect2i(3, 3, 3, 2), Color("d9b04a"))
			_fill(img, Rect2i(10, 3, 3, 2), Color("d9b04a"))
			_fill(img, Rect2i(5, 13, 1, 2), ink)
			_fill(img, Rect2i(10, 13, 1, 2), ink)
		"carne":
			_fill(img, Rect2i(3, 5, 10, 7), Color("b4434a"))
			_fill(img, Rect2i(4, 6, 8, 3), Color("d9737a"))
			_fill(img, Rect2i(11, 9, 3, 2), Color("efe3cc"))
			_fill(img, Rect2i(13, 8, 2, 4), Color("efe3cc"))
		"llave_maestra":
			_fill(img, Rect2i(2, 5, 6, 6), Color("d9b04a"))
			_fill(img, Rect2i(4, 7, 2, 2), Color(0, 0, 0, 0))
			_fill(img, Rect2i(8, 7, 7, 2), Color("d9b04a"))
			_fill(img, Rect2i(12, 9, 1, 2), Color("d9b04a"))
			_fill(img, Rect2i(14, 9, 1, 3), Color("d9b04a"))
		"ganzuas":
			_fill(img, Rect2i(2, 4, 12, 9), Color("5a3b2a"))
			_fill(img, Rect2i(4, 6, 8, 1), Color("c9ccd2"))
			_fill(img, Rect2i(4, 8, 7, 1), Color("c9ccd2"))
			_fill(img, Rect2i(4, 10, 9, 1), Color("c9ccd2"))
		"carpeta_roja":
			_fill(img, Rect2i(2, 3, 12, 11), Color("a8322c"))
			_fill(img, Rect2i(2, 3, 5, 2), Color("c8443a"))
			_fill(img, Rect2i(4, 7, 8, 1), Color("f0d9a0"))
			_fill(img, Rect2i(4, 9, 6, 1), Color("f0d9a0"))
		"caja_escrituras":
			_fill(img, Rect2i(2, 5, 12, 9), Color("6f777f"))
			_fill(img, Rect2i(2, 5, 12, 2), Color("9aa3ab"))
			_fill(img, Rect2i(7, 8, 2, 2), Color("d9b04a"))
			_fill(img, Rect2i(4, 3, 8, 2), Color("efe3cc"))
		"nota_clave":
			_fill(img, Rect2i(3, 2, 10, 12), Color("efe3cc"))
			_fill(img, Rect2i(5, 5, 6, 1), Color("3a2e26"))
			_fill(img, Rect2i(5, 8, 6, 1), Color("3a2e26"))
			_fill(img, Rect2i(5, 11, 4, 1), Color("b4483a"))
		"termo", "cafe", "coffee_charges":
			# Termo plateado / rojo de café caliente
			_fill(img, Rect2i(5, 5, 6, 9), Color("9aa3ab"))
			_fill(img, Rect2i(6, 6, 4, 7), Color("b4434a"))
			_fill(img, Rect2i(6, 2, 4, 3), Color("3a3f48"))
			_fill(img, Rect2i(4, 7, 1, 5), Color("3a3f48"))
			_fill(img, Rect2i(7, 3, 2, 1), Color("efe3cc"))
		_:
			_fill(img, Rect2i(3, 3, 10, 10), Color("dfba78"))
			_fill(img, Rect2i(5, 5, 6, 6), Color("8a6a3a"))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _fill(img: Image, r: Rect2i, c: Color) -> void:
	img.fill_rect(r, c)


## Icono de ítem: el PNG del contrato o el respaldo dibujado.
static func item_icon(id: String) -> Texture2D:
	var tex := load_texture("res://assets/sprites/items/%s.png" % id)
	return tex if tex != null else fallback_icon(id)
