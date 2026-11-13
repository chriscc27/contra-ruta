class_name UmbrellaCanopy
extends Node2D
## Canopia aérea suspendida y sistema de 72 luces LED para Calle Linares de Noche.
##
## Estructura:
## - z_index = 12: renderiza por encima de la cabeza del jugador, fachadas y NPCs.
## - Sombrillas multicolores con pompones y cables de acero a lo largo de 2400 px.
## - Paneles de aguayo andino suspendido.
## - 72 nodos PointLight2D con pulso orgánico sinusoidal individual.

const CANOPY_CLUSTER_TEX := "res://assets/sprites/props/linares/sombrillas_canopy.png"
const AGUAYO_CANOPY_TEX := "res://assets/sprites/props/linares/aguayo_canopy.png"
const LIGHT_TEX_64 := "res://assets/sprites/lights/light_radial_64.png"
const LIGHT_TEX_128 := "res://assets/sprites/lights/light_radial_128.png"

const UMBRELLA_COLORS: Array[Color] = [
	Color(1.0, 0.88, 0.32, 1.0),  # Amarillo Sol
	Color(0.96, 0.22, 0.25, 1.0),  # Rojo Granate
	Color(0.18, 0.88, 0.45, 1.0),  # Verde Esmeralda
	Color(0.25, 0.50, 0.98, 1.0),  # Azul Andino
	Color(0.75, 0.28, 0.95, 1.0),  # Violeta Neón
	Color(1.0, 0.70, 0.20, 1.0)   # Ámbar Cálido
]

var lights: Array[PointLight2D] = []
var light_base_energies: Array[float] = []
var _time := 0.0


func _ready() -> void:
	z_index = 12 # Capa aérea superior
	_build_canopy_sprites()
	_setup_ambient_lights()


func _build_canopy_sprites() -> void:
	var cluster_res := load(CANOPY_CLUSTER_TEX) if ResourceLoader.exists(CANOPY_CLUSTER_TEX) else null
	var aguayo_res := load(AGUAYO_CANOPY_TEX) if ResourceLoader.exists(AGUAYO_CANOPY_TEX) else null
	
	# Colocar clusters continuos a lo largo de los 2400 px
	var x := 60.0
	var cluster_idx := 0
	while x < 2340.0:
		var spr := Sprite2D.new()
		# Alternar tramos de sombrillas y paños de aguayo
		if cluster_idx % 4 == 2 and aguayo_res:
			spr.texture = aguayo_res
			spr.position = Vector2(x + 80, 130.0 + sin(x * 0.02) * 6.0)
			x += 160.0
		else:
			if cluster_res:
				spr.texture = cluster_res
			spr.position = Vector2(x + 96, 126.0 + sin(x * 0.015) * 8.0)
			x += 185.0
		
		add_child(spr)
		cluster_idx += 1


func _setup_ambient_lights() -> void:
	var light_res := load(LIGHT_TEX_128) if ResourceLoader.exists(LIGHT_TEX_128) else null
	if not light_res:
		return
	
	# 1. Distribuir 72 luces LED a lo largo de la calle (cada ~32 px)
	# Escala aumentada a 1.45 para bañar las fachadas superiores y descender suavemente
	for i in 72:
		var lx := 50.0 + i * 32.0
		var ly := 136.0 + sin(lx * 0.02) * 10.0 + (i % 3) * 6.0
		
		var light := PointLight2D.new()
		light.name = "UmbrellaLED_%d" % i
		light.texture = light_res
		light.texture_scale = 1.45
		var col_idx := i % UMBRELLA_COLORS.size()
		light.color = UMBRELLA_COLORS[col_idx]
		
		var base_e := randf_range(0.95, 1.25)
		light.energy = base_e
		light.position = Vector2(lx, ly)
		
		add_child(light)
		lights.append(light)
		light_base_energies.append(base_e)
	
	# 2. Reflejos cromáticos de sombrillas sobre los adoquines húmedos (piscinas de color en la calzada)
	for cx in range(120, 2350, 260):
		var ground_canopy_light := PointLight2D.new()
		ground_canopy_light.name = "ReflejoSombrillaSuelo_%d" % cx
		ground_canopy_light.texture = light_res
		ground_canopy_light.texture_scale = 1.65
		ground_canopy_light.color = UMBRELLA_COLORS[(cx / 260) % UMBRELLA_COLORS.size()]
		ground_canopy_light.energy = 0.45
		ground_canopy_light.position = Vector2(cx, 250)
		add_child(ground_canopy_light)


func _process(delta: float) -> void:
	_time += delta
	# Animación orgánica: pulso suave simulando brisa y vaivén de las luces LED
	for i in lights.size():
		var l := lights[i]
		var base := light_base_energies[i]
		l.energy = base + sin(_time * 2.5 + l.position.x * 0.04) * 0.18
