class_name VehicleMinibus2
extends TrafficVehicle
## Minibús paceño clásico Toyota Hiace color beige / crema tradicional.

func _init() -> void:
	cruising_speed = 68.0
	horn_sound_text = "¡PIIP-PIIP!"
	horn_lines = [
		"¡VILLA FÁTIMA! ¡CEMENTERIO! ¡Suba, suba!",
		"¡PIIP! ¡No te duermas en la calzada!",
		"¡A la esquina no más bajo, maestro!",
		"¡Directo por la autopista!"
	]
